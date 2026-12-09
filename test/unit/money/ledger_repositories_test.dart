import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/money/data/ac_install_repository.dart';
import 'package:ac_techs/features/money/data/earning_repository.dart';
import 'package:ac_techs/features/money/data/expense_repository.dart';

/// Uniform view over the three ledger repositories so the shared
/// `OwnerLedgerCollection` behavior is verified once per repository.
class _Subject<T> {
  const _Subject({
    required this.name,
    required this.collection,
    required this.watchDay,
    required this.fetchMonth,
    required this.add,
    required this.update,
    required this.archive,
    required this.restore,
    required this.delete,
    required this.entry,
    required this.withNote,
    required this.withoutDate,
    required this.noteOf,
    required this.idOf,
    required this.exception,
  });

  final String name;
  final CollectionReference<Map<String, dynamic>> Function(OwnerPaths)
  collection;
  final Stream<List<T>> Function(OwnerPaths, DateTime) watchDay;
  final Future<List<T>> Function(OwnerPaths, DateTime, {int limit}) fetchMonth;
  final Future<String> Function(OwnerPaths, T) add;
  final Future<void> Function(OwnerPaths, T) update;
  final Future<void> Function(OwnerPaths, String) archive;
  final Future<void> Function(OwnerPaths, String) restore;
  final Future<void> Function(OwnerPaths, String) delete;
  final T Function(DateTime date, String note) entry;
  final T Function(T, String) withNote;
  final T Function(T) withoutDate;
  final String Function(T) noteOf;
  final String Function(T) idOf;
  final Matcher exception;
}

final _expenseSubject = _Subject<ExpenseModel>(
  name: 'ExpenseRepository',
  collection: (p) => p.expenses,
  watchDay: (p, d) => ExpenseRepository(p).watchDay(d),
  fetchMonth: (p, m, {int limit = 500}) =>
      ExpenseRepository(p).fetchMonth(m, limit: limit),
  add: (p, e) => ExpenseRepository(p).add(e),
  update: (p, e) => ExpenseRepository(p).update(e),
  archive: (p, id) => ExpenseRepository(p).archive(id),
  restore: (p, id) => ExpenseRepository(p).restore(id),
  delete: (p, id) => ExpenseRepository(p).deletePermanently(id),
  entry: (date, note) => ExpenseModel(
    category: 'Petrol',
    amount: 50,
    note: note,
    date: date,
    technicianId: 'tech-1',
    technicianName: 'Ali',
  ),
  withNote: (e, note) => e.copyWith(note: note),
  withoutDate: (e) => e.copyWith(date: null),
  noteOf: (e) => e.note,
  idOf: (e) => e.id,
  exception: isA<ExpenseException>(),
);

final _earningSubject = _Subject<EarningModel>(
  name: 'EarningRepository',
  collection: (p) => p.earnings,
  watchDay: (p, d) => EarningRepository(p).watchDay(d),
  fetchMonth: (p, m, {int limit = 500}) =>
      EarningRepository(p).fetchMonth(m, limit: limit),
  add: (p, e) => EarningRepository(p).add(e),
  update: (p, e) => EarningRepository(p).update(e),
  archive: (p, id) => EarningRepository(p).archive(id),
  restore: (p, id) => EarningRepository(p).restore(id),
  delete: (p, id) => EarningRepository(p).deletePermanently(id),
  entry: (date, note) => EarningModel(
    category: 'Scrap Sale',
    amount: 250,
    note: note,
    date: date,
    technicianId: 'tech-1',
    technicianName: 'Ali',
  ),
  withNote: (e, note) => e.copyWith(note: note),
  withoutDate: (e) => e.copyWith(date: null),
  noteOf: (e) => e.note,
  idOf: (e) => e.id,
  exception: isA<EarningException>(),
);

final _acInstallSubject = _Subject<AcInstallModel>(
  name: 'AcInstallRepository',
  collection: (p) => p.acInstalls,
  watchDay: (p, d) => AcInstallRepository(p).watchDay(d),
  fetchMonth: (p, m, {int limit = 500}) =>
      AcInstallRepository(p).fetchMonth(m, limit: limit),
  add: (p, e) => AcInstallRepository(p).add(e),
  update: (p, e) => AcInstallRepository(p).update(e),
  archive: (p, id) => AcInstallRepository(p).archive(id),
  restore: (p, id) => AcInstallRepository(p).restore(id),
  delete: (p, id) => AcInstallRepository(p).deletePermanently(id),
  entry: (date, note) => AcInstallModel(
    splitTotal: 3,
    splitShare: 2,
    note: note,
    date: date,
    technicianId: 'tech-1',
    technicianName: 'Ali',
  ),
  withNote: (e, note) => e.copyWith(note: note),
  withoutDate: (e) => e.copyWith(date: null),
  noteOf: (e) => e.note,
  idOf: (e) => e.id,
  exception: isA<AcInstallException>(),
);

void main() {
  _ledgerTests(_expenseSubject);
  _ledgerTests(_earningSubject);
  _ledgerTests(_acInstallSubject);
}

void _ledgerTests<T>(_Subject<T> s) {
  group(s.name, () {
    late FakeFirebaseFirestore firestore;
    late OwnerPaths paths;
    final day = DateTime(2026, 3, 15);

    setUp(() {
      firestore = FakeFirebaseFirestore();
      paths = OwnerPaths(firestore, 'owner-1');
    });

    Future<Map<String, dynamic>> raw(String id) async =>
        (await s.collection(paths).doc(id).get()).data()!;

    Future<List<String>> dayNotes(DateTime d) async =>
        (await s.watchDay(paths, d).first).map(s.noteOf).toList();

    test(
      'add writes under the owner subtree with timestamps and attribution',
      () async {
        final id = await s.add(
          paths,
          s.entry(day.add(const Duration(hours: 9)), 'a'),
        );

        final data = await raw(id);
        expect(
          firestore.doc('users/owner-1/${s.collection(paths).id}/$id'),
          isNotNull,
        );
        expect(data['isDeleted'], isFalse);
        expect(data['deletedAt'], isNull);
        expect(data['createdAt'], isNotNull);
        expect(data['updatedAt'], isNotNull);
        expect(data['technicianId'], 'tech-1');
        expect(data['technicianName'], 'Ali');
        expect(
          data.keys.where(
            (k) => const {
              'status',
              'approvedBy',
              'reviewedAt',
              'adminNote',
              'techId',
              'techName',
            }.contains(k),
          ),
          isEmpty,
        );
      },
    );

    test('add without a date defaults to now', () async {
      await s.add(paths, s.withoutDate(s.entry(day, 'now')));
      expect(await dayNotes(DateTime.now()), ['now']);
    });

    test('update changes fields, keeps createdAt, bumps updatedAt', () async {
      final id = await s.add(
        paths,
        s.entry(day.add(const Duration(hours: 9)), 'before'),
      );
      final before = await raw(id);
      final fetched = (await s.watchDay(paths, day).first).single;

      await s.update(paths, s.withNote(fetched, 'after'));

      final after = await raw(id);
      expect(after['note'], 'after');
      expect(after['createdAt'], before['createdAt']);
      expect(after['isDeleted'], isFalse);
      expect(
        (after['updatedAt'] as Timestamp).compareTo(
          before['updatedAt'] as Timestamp,
        ),
        greaterThanOrEqualTo(0),
      );
    });

    test(
      'update with a stale model cannot resurrect an archived entry',
      () async {
        final id = await s.add(
          paths,
          s.entry(day.add(const Duration(hours: 9)), 'n'),
        );
        final stale = (await s.watchDay(paths, day).first).single;
        await s.archive(paths, id);

        await s.update(paths, s.withNote(stale, 'edited'));

        final data = await raw(id);
        expect(data['isDeleted'], isTrue);
        expect(data['note'], 'edited');
      },
    );

    test('update of a missing entry throws the domain exception', () async {
      final ghost = s.withNote(s.entry(day, 'g'), 'g');
      await expectLater(s.update(paths, ghost), throwsA(s.exception));
    });

    test(
      'archive flags the doc, hides it, and restore brings it back',
      () async {
        final id = await s.add(
          paths,
          s.entry(day.add(const Duration(hours: 9)), 'keep'),
        );

        await s.archive(paths, id);
        final archived = await raw(id);
        expect(archived['isDeleted'], isTrue);
        expect(archived['deletedAt'], isNotNull);
        expect(archived['updatedAt'], isNotNull);
        expect(await dayNotes(day), isEmpty);
        expect(await s.fetchMonth(paths, day), isEmpty);

        await s.restore(paths, id);
        final restored = await raw(id);
        expect(restored['isDeleted'], isFalse);
        expect(restored['deletedAt'], isNull);
        expect(await dayNotes(day), ['keep']);
        expect(await s.fetchMonth(paths, day), hasLength(1));
      },
    );

    test('archive of a missing entry throws the domain exception', () async {
      await expectLater(s.archive(paths, 'missing'), throwsA(s.exception));
      await expectLater(s.restore(paths, 'missing'), throwsA(s.exception));
    });

    test('deletePermanently removes the document', () async {
      final id = await s.add(
        paths,
        s.entry(day.add(const Duration(hours: 9)), 'gone'),
      );
      await s.delete(paths, id);
      expect((await s.collection(paths).doc(id).get()).exists, isFalse);
    });

    test('watchDay returns only that day, newest first', () async {
      await s.add(paths, s.entry(DateTime(2026, 3, 14, 23, 59), 'prev'));
      await s.add(paths, s.entry(DateTime(2026, 3, 15, 0, 0), 'start'));
      await s.add(paths, s.entry(DateTime(2026, 3, 15, 18, 30), 'evening'));
      await s.add(paths, s.entry(DateTime(2026, 3, 15, 23, 59, 59), 'end'));
      await s.add(paths, s.entry(DateTime(2026, 3, 16, 0, 0), 'next'));

      expect(await dayNotes(day), ['end', 'evening', 'start']);
    });

    test('watchDay is capped at 200 entries', () async {
      final col = s.collection(paths);
      final batch = firestore.batch();
      for (var i = 0; i < 205; i++) {
        batch.set(col.doc('seed-$i'), {
          'date': Timestamp.fromDate(day.add(Duration(minutes: i))),
          'isDeleted': false,
        });
      }
      await batch.commit();

      expect(await s.watchDay(paths, day).first, hasLength(200));
    });

    test('watchDay emits live updates', () async {
      final emissions = <int>[];
      final sub = s.watchDay(paths, day).listen((l) => emissions.add(l.length));
      await Future<void>.delayed(Duration.zero);
      await s.add(paths, s.entry(day.add(const Duration(hours: 9)), 'live'));
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(emissions.first, 0);
      expect(emissions.last, 1);
    });

    test('fetchMonth covers month boundaries, order, and limit', () async {
      await s.add(paths, s.entry(DateTime(2026, 2, 28, 23, 59), 'feb'));
      await s.add(paths, s.entry(DateTime(2026, 3, 1), 'first'));
      await s.add(paths, s.entry(DateTime(2026, 3, 20, 12), 'mid'));
      await s.add(paths, s.entry(DateTime(2026, 3, 31, 23, 59), 'last'));
      await s.add(paths, s.entry(DateTime(2026, 4, 1), 'apr'));

      final month = await s.fetchMonth(paths, DateTime(2026, 3, 9));
      expect(month.map(s.noteOf), ['last', 'mid', 'first']);

      final limited = await s.fetchMonth(paths, DateTime(2026, 3), limit: 2);
      expect(limited.map(s.noteOf), ['last', 'mid']);
    });

    test('never returns another owner\'s entries', () async {
      final other = OwnerPaths(firestore, 'owner-2');
      await s.add(other, s.entry(day.add(const Duration(hours: 9)), 'theirs'));

      expect(await dayNotes(day), isEmpty);
      expect(await s.fetchMonth(paths, day), isEmpty);
    });
  });
}
