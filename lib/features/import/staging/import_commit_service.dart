import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/import_batch.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/features/import/staging/import_staging_service.dart';
import 'package:ac_techs/features/import/staging/technician_matcher.dart';

/// Writes one job through the claim-reserving transaction
/// (`JobRepository.createJob`); returns the new job id.
typedef CreateJobFn =
    Future<String> Function(JobModel job, {bool recordIntake});

/// Creates a roster profile (`TechnicianRepository.save`); returns it with id.
typedef SaveTechnicianFn =
    Future<TechnicianProfile> Function(TechnicianProfile profile);

/// Creates (empty id) or updates an `import_batches` document; returns the
/// stored batch carrying its id.
typedef SaveImportBatchFn = Future<ImportBatch> Function(ImportBatch batch);

/// Cooperative cancellation, checked between commit chunks.
class ImportCancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

class ImportProgress {
  const ImportProgress({
    required this.processed,
    required this.total,
    required this.imported,
    required this.skipped,
    required this.chunkIndex,
    required this.chunkCount,
  });

  /// Importable rows handled so far (written or skipped).
  final int processed;
  final int total;
  final int imported;

  /// Rows skipped at commit because the invoice already existed.
  final int skipped;

  /// 1-based chunk being written (0 before the first).
  final int chunkIndex;
  final int chunkCount;

  double get fraction => total == 0 ? 1 : processed / total;
}

/// Everything a UI needs after (or between) commit runs. Pass it back as
/// `resumeFrom` to continue a cancelled or capped import.
class ImportCommitResult {
  const ImportCommitResult({
    required this.batch,
    required this.totalRows,
    required this.processedRows,
    required this.skippedRowNumbers,
    required this.resolvedTechnicians,
    this.cancelled = false,
    this.capReached = false,
  });

  /// The saved batch (id set once at least one job was written).
  final ImportBatch batch;

  /// Importable rows in the staged import.
  final int totalRows;

  /// Importable rows already handled (written or skipped).
  final int processedRows;

  /// Spreadsheet row numbers skipped at commit (invoice already existed).
  final List<int> skippedRowNumbers;

  /// Roster profiles created or chosen, keyed by `TechnicianResolution.key`;
  /// reused on resume so nobody is created twice.
  final Map<String, TechnicianProfile> resolvedTechnicians;
  final bool cancelled;

  /// Stopped because the batch reached `maxImportBatchJobIds`; the rest needs
  /// a new import.
  final bool capReached;

  int get remainingRows => totalRows - processedRows;
  bool get isComplete => remainingRows == 0;
}

/// A commit that stopped on an error. It is an [ImportException] carrying the
/// `commitFailed` message; [partial] describes what was already written (and
/// recorded in a batch when possible) so it can be resumed or rolled back.
class ImportCommitInterrupted extends ImportException {
  ImportCommitInterrupted({
    required this.cause,
    required this.partial,
    this.batchSaveError,
  }) : super(
         ImportException.commitFailed().code,
         ImportException.commitFailed().messageEn,
         ImportException.commitFailed().messageUr,
         ImportException.commitFailed().messageAr,
       );

  final Object cause;
  final ImportCommitResult partial;

  /// Set when recording the partial batch also failed.
  final Object? batchSaveError;

  @override
  String toString() => 'ImportCommitInterrupted($cause)';
}

/// Commits a reviewed [StagedImport]: confirmed technicians first, then jobs
/// chunk by chunk through the claim-safe `createJob`, recording an
/// `ImportBatch` (checkpointed after every chunk) so the import can be rolled
/// back exactly.
class ImportCommitService {
  ImportCommitService({
    required this.createJob,
    required this.saveTechnician,
    required this.saveBatch,
    this.chunkSize = AppConstants.maxImportCommitChunk,
    this.maxJobIds = AppConstants.maxImportBatchJobIds,
    DateTime Function()? clock,
  }) : assert(chunkSize > 0 && chunkSize <= AppConstants.maxImportCommitChunk),
       _clock = clock ?? DateTime.now;

  final CreateJobFn createJob;
  final SaveTechnicianFn saveTechnician;
  final SaveImportBatchFn saveBatch;
  final int chunkSize;
  final int maxJobIds;
  final DateTime Function() _clock;

  Future<ImportBatch> commit({
    required StagedImport staged,
    required List<TechnicianResolution> resolutions,
    required String fileName,
    String presetId = '',
    String fileSha = '',
    bool recordIntake = true,
    void Function(ImportProgress progress)? onProgress,
    ImportCancelToken? cancelToken,
    ImportCommitResult? resumeFrom,
  }) async {
    final result = await commitDetailed(
      staged: staged,
      resolutions: resolutions,
      fileName: fileName,
      presetId: presetId,
      fileSha: fileSha,
      recordIntake: recordIntake,
      onProgress: onProgress,
      cancelToken: cancelToken,
      resumeFrom: resumeFrom,
    );
    return result.batch;
  }

  /// Like [commit] but returns the full [ImportCommitResult]. Throws
  /// [ImportCommitInterrupted] (an [ImportException]) on any failure other
  /// than a duplicate invoice, which is skipped.
  Future<ImportCommitResult> commitDetailed({
    required StagedImport staged,
    required List<TechnicianResolution> resolutions,
    required String fileName,
    String presetId = '',
    String fileSha = '',
    bool recordIntake = true,
    void Function(ImportProgress progress)? onProgress,
    ImportCancelToken? cancelToken,
    ImportCommitResult? resumeFrom,
  }) async {
    final rows = staged.importableRows;
    final total = rows.length;
    final notImportable = staged.rows.length - total;

    var batch =
        resumeFrom?.batch ??
        ImportBatch(
          companyId: staged.companyId,
          companyName: staged.companyName,
          fileName: fileName,
          fileSha: fileSha,
          presetId: presetId,
          createdAt: _clock(),
        );
    final jobIds = <String>[...batch.jobIds];
    final skippedRows = <int>[...?resumeFrom?.skippedRowNumbers];
    final technicians = <String, TechnicianProfile>{
      ...?resumeFrom?.resolvedTechnicians,
    };
    var processed = resumeFrom?.processedRows ?? 0;
    var dirty = false;
    var cancelled = false;
    var capReached = false;

    ImportCommitResult snapshot() {
      batch = batch.copyWith(
        rowCount: staged.rows.length,
        importedCount: jobIds.length,
        skippedCount: notImportable + skippedRows.length,
        jobIds: List<String>.unmodifiable(jobIds),
      );
      return ImportCommitResult(
        batch: batch,
        totalRows: total,
        processedRows: processed,
        skippedRowNumbers: List<int>.unmodifiable(skippedRows),
        resolvedTechnicians: Map<String, TechnicianProfile>.unmodifiable(
          technicians,
        ),
        cancelled: cancelled,
        capReached: capReached,
      );
    }

    Future<void> persist() async {
      snapshot();
      if (jobIds.isEmpty) return;
      batch = await saveBatch(batch);
      dirty = false;
    }

    Future<Never> fail(Object error, StackTrace stack) async {
      Object? saveError;
      if (dirty) {
        try {
          await persist();
        } catch (e) {
          saveError = e;
        }
      }
      Error.throwWithStackTrace(
        ImportCommitInterrupted(
          cause: error,
          partial: snapshot(),
          batchSaveError: saveError,
        ),
        stack,
      );
    }

    // 1. Roster profiles: only confirmed new ones are created.
    for (final resolution in resolutions) {
      if (technicians.containsKey(resolution.key)) continue;
      try {
        switch (resolution.action) {
          case TechnicianResolutionAction.useExisting:
            final existing = resolution.existing;
            if (existing != null) technicians[resolution.key] = existing;
          case TechnicianResolutionAction.createNew:
            if (!resolution.willCreate) break;
            final phone = resolution.phone.trim();
            technicians[resolution.key] = await saveTechnician(
              TechnicianProfile(
                name: resolution.name.trim(),
                phones: phone.isEmpty
                    ? const <TechnicianPhone>[]
                    : [TechnicianPhone(e164: phone, isPrimary: true)],
              ),
            );
          case TechnicianResolutionAction.unassigned:
            break;
        }
      } catch (error, stack) {
        await fail(error, stack);
      }
    }

    // 2. Jobs, chunk by chunk.
    final chunkCount = ((total - processed) / chunkSize).ceil();
    var chunkIndex = 0;
    void report() => onProgress?.call(
      ImportProgress(
        processed: processed,
        total: total,
        imported: jobIds.length,
        skipped: skippedRows.length,
        chunkIndex: chunkIndex,
        chunkCount: chunkCount,
      ),
    );
    report();

    outer:
    while (processed < total) {
      if (cancelToken?.isCancelled ?? false) {
        cancelled = true;
        break;
      }
      chunkIndex++;
      final end = (processed + chunkSize).clamp(0, total).toInt();
      while (processed < end) {
        if (jobIds.length >= maxJobIds) {
          capReached = true;
          break outer;
        }
        final row = rows[processed];
        try {
          final id = await createJob(
            _withTechnician(row, resolutions, technicians),
            recordIntake: recordIntake,
          );
          jobIds.add(id);
          dirty = true;
        } on JobException catch (error, stack) {
          if (error.code == JobException.duplicateInvoice().code) {
            skippedRows.add(row.rowNumber);
            dirty = true;
          } else {
            await fail(error, stack);
          }
        } catch (error, stack) {
          await fail(error, stack);
        }
        processed++;
        report();
      }
      try {
        if (dirty) await persist();
      } catch (error, stack) {
        await fail(error, stack);
      }
    }

    try {
      if (dirty) await persist();
    } catch (error, stack) {
      await fail(error, stack);
    }
    return snapshot();
  }

  JobModel _withTechnician(
    StagedRow row,
    List<TechnicianResolution> resolutions,
    Map<String, TechnicianProfile> technicians,
  ) {
    final job = row.job!;
    final match = row.technician;
    if (match == null || !match.needsResolution) return job;
    TechnicianResolution? resolution;
    for (final r in resolutions) {
      if (r.covers(match.key)) {
        resolution = r;
        break;
      }
    }
    final profile = resolution == null ? null : technicians[resolution.key];
    if (profile != null) {
      return job.copyWith(
        technicianId: profile.id,
        technicianName: profile.name.trim(),
        technicianPhone: profile.primaryPhone,
      );
    }
    return job.copyWith(
      technicianId: '',
      technicianName: '',
      technicianPhone: '',
      importMeta: <String, dynamic>{
        ...job.importMeta,
        if (match.rawName.isNotEmpty) 'technicianNameRaw': match.rawName,
      },
    );
  }
}
