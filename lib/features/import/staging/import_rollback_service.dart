import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/import_batch.dart';
import 'package:ac_techs/features/import/staging/import_commit_service.dart';

/// Permanently deletes one job and releases its invoice claim
/// (`JobRepository.deleteJobPermanently`; a missing job is a no-op).
typedef DeleteJobFn = Future<void> Function(String jobId);

/// Flags the batch as rolled back (`ImportBatchRepository.markRolledBack`).
typedef MarkRolledBackFn = Future<void> Function(String batchId);

class ImportRollbackProgress {
  const ImportRollbackProgress({
    required this.processed,
    required this.total,
    required this.chunkIndex,
    required this.chunkCount,
  });

  final int processed;
  final int total;
  final int chunkIndex;
  final int chunkCount;

  double get fraction => total == 0 ? 1 : processed / total;
}

class ImportRollbackResult {
  const ImportRollbackResult({
    required this.total,
    required this.processed,
    required this.markedRolledBack,
  });

  /// Distinct jobs in the batch.
  final int total;

  /// Jobs handled so far (deleted, or already gone).
  final int processed;

  /// False when cancelled part-way; calling `rollback` again resumes safely.
  final bool markedRolledBack;
}

/// Thrown instead of deleting anything when the batch was already rolled back.
class ImportAlreadyRolledBack extends ImportException {
  ImportAlreadyRolledBack()
    : super(
        'import_already_rolled_back',
        'This import was already rolled back.',
        'یہ امپورٹ پہلے ہی واپس کی جا چکی ہے۔',
        'تم التراجع عن هذا الاستيراد بالفعل.',
      );
}

/// A rollback that stopped on an error. It is an [ImportException] carrying
/// the `rollbackFailed` message; running `rollback` again continues because
/// deleting an already-deleted job is a no-op.
class ImportRollbackInterrupted extends ImportException {
  ImportRollbackInterrupted({required this.cause, required this.deleted})
    : super(
        ImportException.rollbackFailed().code,
        ImportException.rollbackFailed().messageEn,
        ImportException.rollbackFailed().messageUr,
        ImportException.rollbackFailed().messageAr,
      );

  final Object cause;

  /// Jobs processed before the failure.
  final int deleted;

  @override
  String toString() => 'ImportRollbackInterrupted($cause)';
}

/// Deletes exactly the jobs an [ImportBatch] created, each once (so each
/// invoice claim is released once), in chunks, then marks the batch rolled
/// back.
class ImportRollbackService {
  ImportRollbackService({
    required this.deleteJob,
    required this.markRolledBack,
    this.chunkSize = AppConstants.maxImportCommitChunk,
  }) : assert(chunkSize > 0);

  final DeleteJobFn deleteJob;
  final MarkRolledBackFn markRolledBack;
  final int chunkSize;

  /// Throws [ImportAlreadyRolledBack] when [batch] was rolled back, and an
  /// [ImportException] (`rollbackFailed`) when the batch has no id or a
  /// delete fails. A job that no longer exists counts as already deleted.
  Future<ImportRollbackResult> rollback(
    ImportBatch batch, {
    void Function(ImportRollbackProgress progress)? onProgress,
    ImportCancelToken? cancelToken,
  }) async {
    if (batch.rolledBack) throw ImportAlreadyRolledBack();
    if (batch.id.isEmpty) throw ImportException.rollbackFailed();

    final ids = batch.jobIds.where((id) => id.isNotEmpty).toSet().toList();
    final chunkCount = (ids.length / chunkSize).ceil();
    var processed = 0;
    for (var start = 0; start < ids.length; start += chunkSize) {
      if (cancelToken?.isCancelled ?? false) {
        return ImportRollbackResult(
          total: ids.length,
          processed: processed,
          markedRolledBack: false,
        );
      }
      final chunk = ids.sublist(
        start,
        (start + chunkSize).clamp(0, ids.length).toInt(),
      );
      for (final id in chunk) {
        try {
          await deleteJob(id);
        } on JobException catch (error) {
          if (error.code != JobException.notFound().code) {
            throw ImportRollbackInterrupted(cause: error, deleted: processed);
          }
        } catch (error, stack) {
          Error.throwWithStackTrace(
            ImportRollbackInterrupted(cause: error, deleted: processed),
            stack,
          );
        }
        processed++;
      }
      onProgress?.call(
        ImportRollbackProgress(
          processed: processed,
          total: ids.length,
          chunkIndex: start ~/ chunkSize + 1,
          chunkCount: chunkCount,
        ),
      );
    }

    try {
      await markRolledBack(batch.id);
    } catch (error, stack) {
      Error.throwWithStackTrace(
        ImportRollbackInterrupted(cause: error, deleted: processed),
        stack,
      );
    }
    return ImportRollbackResult(
      total: ids.length,
      processed: processed,
      markedRolledBack: true,
    );
  }
}
