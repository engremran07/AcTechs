import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/import_batch.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/features/import/staging/import_commit_service.dart';
import 'package:ac_techs/features/import/staging/import_staging_service.dart';
import 'package:ac_techs/features/import/staging/technician_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

import 'staging_fixtures.dart';

class FakeBackend {
  final Map<String, JobModel> jobs = {};
  final Set<String> claims = {};
  final List<TechnicianProfile> savedTechnicians = [];
  final Map<String, ImportBatch> batches = {};
  int batchSaves = 0;
  int _next = 0;
  int? failCreateAtCall;
  int createCalls = 0;
  final List<bool> recordIntakeCalls = <bool>[];
  bool failBatchSave = false;
  void Function(int callNumber)? onCreate;

  Future<String> createJob(JobModel job, {bool recordIntake = true}) async {
    createCalls++;
    recordIntakeCalls.add(recordIntake);
    onCreate?.call(createCalls);
    if (failCreateAtCall == createCalls) {
      throw StateError('boom');
    }
    final claim = '${job.companyId}-${job.invoiceNumber.toLowerCase()}';
    if (!claims.add(claim)) throw JobException.duplicateInvoice();
    final id = 'job${_next++}';
    jobs[id] = job.copyWith(id: id);
    return id;
  }

  Future<TechnicianProfile> saveTechnician(TechnicianProfile p) async {
    final saved = p.copyWith(id: 'newTech${savedTechnicians.length}');
    savedTechnicians.add(saved);
    return saved;
  }

  Future<ImportBatch> saveBatch(ImportBatch b) async {
    if (failBatchSave) throw StateError('batch write failed');
    batchSaves++;
    final saved = b.id.isEmpty ? b.copyWith(id: 'batch1') : b;
    batches[saved.id] = saved;
    return saved;
  }

  ImportCommitService service({int chunkSize = 2, int maxJobIds = 2000}) =>
      ImportCommitService(
        createJob: createJob,
        saveTechnician: saveTechnician,
        saveBatch: saveBatch,
        chunkSize: chunkSize,
        maxJobIds: maxJobIds,
        clock: () => DateTime(2026, 6, 1),
      );
}

StagedImport stageFor(List<dynamic> rows) {
  return ImportStagingService().stage(
    companyId: 'c1',
    companyName: 'Acme',
    rows: List.of(rows.cast()),
    roster: [techProfile('t1', 'Muhammad Ali', phone: '+923001234567')],
    existingInvoiceKeys: const <String>{},
    fileName: 'f.xlsx',
  );
}

void main() {
  test(
    'writes jobs chunk by chunk, reports progress, records the batch',
    () async {
      final backend = FakeBackend();
      final staged = stageFor([
        for (var i = 0; i < 5; i++) parsedRow(i + 2, 'I$i'),
        parsedRow(9, 'bad', units: 0),
      ]);
      final progress = <ImportProgress>[];
      final batch = await backend.service().commit(
        staged: staged,
        resolutions: staged.resolutions,
        fileName: 'f.xlsx',
        presetId: 'p1',
        onProgress: progress.add,
      );
      expect(batch.id, 'batch1');
      expect(batch.jobIds, backend.jobs.keys.toList());
      expect(batch.importedCount, 5);
      expect(batch.rowCount, 6);
      expect(batch.skippedCount, 1);
      expect(batch.presetId, 'p1');
      expect(batch.companyId, 'c1');
      expect(backend.batchSaves, 3); // one checkpoint per chunk of 2
      expect(progress.first.processed, 0);
      expect(progress.last.processed, 5);
      expect(progress.last.chunkCount, 3);
      expect(progress.last.fraction, 1);
    },
  );

  test('historical commits skip daily-invoice intake recording', () async {
    final backend = FakeBackend();
    final staged = stageFor([parsedRow(2, 'I0'), parsedRow(3, 'I1')]);

    await backend.service().commit(
      staged: staged,
      resolutions: staged.resolutions,
      fileName: 'f.xlsx',
      recordIntake: false,
    );

    expect(backend.recordIntakeCalls, [false, false]);
  });

  test('a duplicate invoice at commit is skipped, not fatal', () async {
    final backend = FakeBackend()..claims.add('c1-i1');
    final staged = stageFor([
      parsedRow(2, 'I0'),
      parsedRow(3, 'I1'),
      parsedRow(4, 'I2'),
    ]);
    final result = await backend.service().commitDetailed(
      staged: staged,
      resolutions: const [],
      fileName: 'f.xlsx',
    );
    expect(result.batch.importedCount, 2);
    expect(result.batch.skippedCount, 1);
    expect(result.skippedRowNumbers, [3]);
    expect(result.isComplete, isTrue);
  });

  test(
    'cancel stops between chunks; resume finishes without repeats',
    () async {
      final backend = FakeBackend();
      final token = ImportCancelToken();
      backend.onCreate = (call) {
        if (call == 2) token.cancel();
      };
      final staged = stageFor([
        for (var i = 0; i < 5; i++) parsedRow(i + 2, 'I$i'),
      ]);
      final first = await backend.service().commitDetailed(
        staged: staged,
        resolutions: const [],
        fileName: 'f.xlsx',
        cancelToken: token,
      );
      expect(first.cancelled, isTrue);
      expect(first.processedRows, 2); // the running chunk finished
      expect(first.batch.jobIds, hasLength(2));
      expect(backend.batches['batch1']!.importedCount, 2);

      final second = await backend.service().commitDetailed(
        staged: staged,
        resolutions: const [],
        fileName: 'f.xlsx',
        resumeFrom: first,
      );
      expect(second.isComplete, isTrue);
      expect(second.batch.id, 'batch1');
      expect(second.batch.jobIds, hasLength(5));
      expect(second.batch.jobIds.toSet(), hasLength(5));
      expect(backend.createCalls, 5);
      expect(backend.batches['batch1']!.importedCount, 5);
    },
  );

  test('stops at the batch job-id cap and reports the remainder', () async {
    final backend = FakeBackend();
    final staged = stageFor([
      for (var i = 0; i < 5; i++) parsedRow(i + 2, 'I$i'),
    ]);
    final result = await backend
        .service(maxJobIds: 3)
        .commitDetailed(
          staged: staged,
          resolutions: const [],
          fileName: 'f.xlsx',
        );
    expect(result.capReached, isTrue);
    expect(result.batch.jobIds, hasLength(3));
    expect(result.remainingRows, 2);
    expect(backend.createCalls, 3);
    expect(backend.batches['batch1']!.importedCount, 3);
  });

  test(
    'errors are wrapped as ImportException and the partial batch is saved',
    () async {
      final backend = FakeBackend()..failCreateAtCall = 3;
      final staged = stageFor([
        for (var i = 0; i < 4; i++) parsedRow(i + 2, 'I$i'),
      ]);
      await expectLater(
        backend.service().commit(
          staged: staged,
          resolutions: const [],
          fileName: 'f.xlsx',
        ),
        throwsA(
          isA<ImportCommitInterrupted>()
              .having(
                (e) => e.code,
                'code',
                ImportException.commitFailed().code,
              )
              .having((e) => e.cause, 'cause', isA<StateError>())
              .having((e) => e.partial.batch.jobIds.length, 'written', 2)
              .having((e) => e.partial.processedRows, 'processed', 2)
              .having((e) => e.batchSaveError, 'saveError', isNull),
        ),
      );
      expect(backend.batches['batch1']!.jobIds, hasLength(2));
    },
  );

  test('a failing batch save is surfaced, not swallowed', () async {
    final backend = FakeBackend()..failBatchSave = true;
    final staged = stageFor([parsedRow(2, 'I0')]);
    await expectLater(
      backend.service().commit(
        staged: staged,
        resolutions: const [],
        fileName: 'f.xlsx',
      ),
      throwsA(
        isA<ImportCommitInterrupted>()
            .having((e) => e.cause, 'cause', isA<StateError>())
            .having((e) => e.batchSaveError, 'saveError', isA<StateError>())
            .having((e) => e.partial.batch.jobIds, 'jobs', hasLength(1)),
      ),
    );
  });

  test(
    'creates only confirmed new technicians and applies them to rows',
    () async {
      final backend = FakeBackend();
      final staged = stageFor([
        parsedRow(2, 'I0', techName: 'Bilal', techPhone: '0345 1112223'),
        parsedRow(3, 'I1', techName: 'bilal', techPhone: '03451112223'),
        parsedRow(4, 'I2', techName: 'Nadeem'),
        parsedRow(5, 'I3', techName: 'Muhammad Ali'),
      ]);
      expect(staged.resolutions, hasLength(2));
      final resolutions = [
        for (final r in staged.resolutions)
          r.sourceName == 'Bilal' ? r.copyWith(confirmed: true) : r,
      ];
      final batch = await backend.service().commit(
        staged: staged,
        resolutions: resolutions,
        fileName: 'f.xlsx',
      );
      expect(backend.savedTechnicians, hasLength(1));
      expect(backend.savedTechnicians.single.name, 'Bilal');
      final jobs = batch.jobIds.map((id) => backend.jobs[id]!).toList();
      expect(jobs[0].technicianId, 'newTech0');
      expect(jobs[1].technicianId, 'newTech0');
      // Unconfirmed new technician: imported unassigned, raw name kept in meta.
      expect(jobs[2].technicianId, isEmpty);
      expect(jobs[2].technicianName, isEmpty);
      expect(jobs[2].importMeta['technicianNameRaw'], 'Nadeem');
      // Roster match is untouched.
      expect(jobs[3].technicianId, 't1');
    },
  );

  test('confirmed new technician can be created without a phone', () async {
    final backend = FakeBackend();
    final staged = stageFor([parsedRow(2, 'I0', techName: 'New Technician')]);

    final batch = await backend.service().commit(
      staged: staged,
      resolutions: [staged.resolutions.single.copyWith(confirmed: true)],
      fileName: 'f.xlsx',
    );

    expect(backend.savedTechnicians, hasLength(1));
    expect(backend.savedTechnicians.single.name, 'New Technician');
    expect(backend.savedTechnicians.single.phones, isEmpty);
    final job = backend.jobs[batch.jobIds.single]!;
    expect(job.technicianId, 'newTech0');
    expect(job.technicianPhone, isEmpty);
  });

  test(
    'an ambiguous technician resolved to an existing profile is applied',
    () async {
      final backend = FakeBackend();
      final matcherStaged = ImportStagingService().stage(
        companyId: 'c1',
        companyName: 'Acme',
        rows: [parsedRow(2, 'I0', techName: 'Ali')],
        roster: [techProfile('a', 'Ali Khan'), techProfile('b', 'Ali Raza')],
        existingInvoiceKeys: const <String>{},
        fileName: 'f.xlsx',
      );
      final resolution = matcherStaged.resolutions.single;
      final chosen = resolution.candidates.last;
      final batch = await backend.service().commit(
        staged: matcherStaged,
        resolutions: [
          resolution.copyWith(
            action: TechnicianResolutionAction.useExisting,
            existing: chosen,
          ),
        ],
        fileName: 'f.xlsx',
      );
      expect(backend.jobs[batch.jobIds.single]!.technicianId, chosen.id);
      expect(backend.savedTechnicians, isEmpty);
    },
  );

  test('nothing imported means no batch is written', () async {
    final backend = FakeBackend()..claims.add('c1-i0');
    final staged = stageFor([parsedRow(2, 'I0')]);
    final batch = await backend.service().commit(
      staged: staged,
      resolutions: const [],
      fileName: 'f.xlsx',
    );
    expect(batch.id, isEmpty);
    expect(batch.importedCount, 0);
    expect(backend.batchSaves, 0);
  });
}
