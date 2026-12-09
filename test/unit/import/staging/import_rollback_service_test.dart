import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/import_batch.dart';
import 'package:ac_techs/features/import/staging/import_commit_service.dart';
import 'package:ac_techs/features/import/staging/import_rollback_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Set<String> existing;
  late List<String> deleteCalls;
  late Map<String, int> claimReleases;
  late List<String> marked;

  setUp(() {
    existing = {'j1', 'j2', 'j3', 'j4', 'j5'};
    deleteCalls = [];
    claimReleases = {};
    marked = [];
  });

  ImportRollbackService service({int chunkSize = 2, Set<String>? failOn}) {
    return ImportRollbackService(
      chunkSize: chunkSize,
      deleteJob: (id) async {
        deleteCalls.add(id);
        if (failOn?.contains(id) ?? false) throw StateError('delete failed');
        // Mirrors JobRepository.deleteJobPermanently: missing job = no-op.
        if (existing.remove(id)) {
          claimReleases.update(id, (n) => n + 1, ifAbsent: () => 1);
        }
      },
      markRolledBack: (id) async => marked.add(id),
    );
  }

  ImportBatch batch({List<String>? ids, bool rolledBack = false}) =>
      ImportBatch(
        id: 'b1',
        jobIds: ids ?? ['j1', 'j2', 'j3', 'j4', 'j5'],
        importedCount: 5,
        rolledBack: rolledBack,
      );

  test(
    'deletes exactly the batch jobs once each, chunked, then marks it',
    () async {
      existing.add('other');
      final progress = <ImportRollbackProgress>[];
      final result = await service().rollback(
        batch(ids: ['j1', 'j2', 'j3', 'j4', 'j5', 'j3']),
        onProgress: progress.add,
      );
      expect(deleteCalls, ['j1', 'j2', 'j3', 'j4', 'j5']);
      expect(claimReleases.values, everyElement(1));
      expect(existing, {'other'});
      expect(marked, ['b1']);
      expect(result.markedRolledBack, isTrue);
      expect(result.processed, 5);
      expect(progress.map((p) => p.chunkIndex), [1, 2, 3]);
      expect(progress.last.chunkCount, 3);
    },
  );

  test('tolerates jobs that are already deleted', () async {
    existing.removeAll({'j2', 'j4'});
    final result = await service().rollback(batch());
    expect(result.markedRolledBack, isTrue);
    expect(result.processed, 5);
    expect(claimReleases.keys.toSet(), {'j1', 'j3', 'j5'});
  });

  test('refuses a batch that was already rolled back', () async {
    await expectLater(
      service().rollback(batch(rolledBack: true)),
      throwsA(isA<ImportAlreadyRolledBack>()),
    );
    expect(deleteCalls, isEmpty);
    expect(marked, isEmpty);
  });

  test('a batch without an id cannot be rolled back', () async {
    await expectLater(
      service().rollback(const ImportBatch(jobIds: ['j1'])),
      throwsA(
        isA<ImportException>().having(
          (e) => e.code,
          'code',
          ImportException.rollbackFailed().code,
        ),
      ),
    );
    expect(deleteCalls, isEmpty);
  });

  test(
    'a delete failure is wrapped and a rerun releases no claim twice',
    () async {
      await expectLater(
        service(failOn: {'j4'}).rollback(batch()),
        throwsA(
          isA<ImportRollbackInterrupted>()
              .having(
                (e) => e.code,
                'code',
                ImportException.rollbackFailed().code,
              )
              .having((e) => e.cause, 'cause', isA<StateError>())
              .having((e) => e.deleted, 'deleted', 3),
        ),
      );
      expect(marked, isEmpty);

      final result = await service().rollback(batch());
      expect(result.markedRolledBack, isTrue);
      expect(claimReleases.values, everyElement(1));
      expect(existing, isEmpty);
      expect(marked, ['b1']);
    },
  );

  test('cancel leaves the batch open so it can be resumed', () async {
    final token = ImportCancelToken();
    final result = await service().rollback(
      batch(),
      cancelToken: token,
      onProgress: (_) => token.cancel(),
    );
    expect(result.markedRolledBack, isFalse);
    expect(result.processed, 2);
    expect(marked, isEmpty);
  });
}
