import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore db;
  late OwnerPaths paths;
  late JobQueryRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    paths = OwnerPaths(db, 'owner-1');
    repo = JobQueryRepository(paths);
  });

  Future<void> seed(
    String id, {
    required DateTime date,
    String invoice = '',
    String technicianId = '',
    String technicianName = '',
    String companyId = '',
    String companyName = '',
    JobStatus status = JobStatus.open,
    JobPaymentStatus payment = JobPaymentStatus.unpaid,
    String clientName = 'Client',
    String clientContact = '',
    bool isDeleted = false,
  }) {
    final job = JobModel(
      invoiceNumber: invoice.isEmpty ? id : invoice,
      clientName: clientName,
      clientContact: clientContact,
      date: date,
      technicianId: technicianId,
      technicianName: technicianName,
      companyId: companyId,
      companyName: companyName,
      status: status,
      paymentStatus: payment,
      isDeleted: isDeleted,
    );
    return paths.jobs.doc(id).set(job.toFirestore());
  }

  DateTime day(int d, [int hour = 10]) => DateTime(2026, 12, d, hour);
  List<String> ids(Iterable<JobModel> jobs) => jobs.map((j) => j.id).toList();

  group('JobQuery', () {
    test('value equality, hashCode and copyWith (including clearing)', () {
      final a = JobQuery(technicianId: 't', from: day(1), search: 'x');
      final b = JobQuery(technicianId: 't', from: day(1), search: 'x');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.copyWith(search: 'y'), isNot(a));
      expect(a.copyWith(technicianId: null).technicianId, isNull);
      expect(a.copyWith(search: 'y').technicianId, 't');
      expect(a.copyWith(includeArchived: true).includeArchived, isTrue);
    });

    test(
      'server equality priority is technician > company > payment > status',
      () {
        const all = JobQuery(
          technicianId: 't',
          companyId: 'c',
          payment: JobPaymentStatus.paid,
          status: JobStatus.completed,
        );
        expect(all.serverEquality?.key, 'technicianId');
        expect(
          all.copyWith(technicianId: null).serverEquality?.key,
          'companyId',
        );
        expect(
          all.copyWith(technicianId: null, companyId: null).serverEquality?.key,
          'paymentStatus',
        );
        expect(
          all
              .copyWith(technicianId: null, companyId: null, payment: null)
              .serverEquality
              ?.key,
          'status',
        );
        expect(const JobQuery().serverEquality, isNull);
      },
    );
  });

  group('fetchRange', () {
    test('date range is from-inclusive, to-exclusive, newest first', () async {
      await seed('before', date: day(7, 23));
      await seed('start', date: day(8, 0));
      await seed('mid', date: day(9));
      await seed('end', date: day(10, 0));
      final jobs = await repo.fetchRange(
        JobQuery(from: day(8, 0), to: day(10, 0)),
      );
      expect(ids(jobs), ['mid', 'start']);
    });

    test('technician + company + payment + status are all enforced', () async {
      await seed('1', date: day(1), technicianId: 't1', companyId: 'c1');
      await seed(
        '2',
        date: day(2),
        technicianId: 't1',
        companyId: 'c2',
        payment: JobPaymentStatus.paid,
        status: JobStatus.completed,
      );
      await seed(
        '3',
        date: day(3),
        technicianId: 't1',
        companyId: 'c1',
        payment: JobPaymentStatus.paid,
        status: JobStatus.completed,
      );
      await seed(
        '4',
        date: day(4),
        technicianId: 't2',
        companyId: 'c1',
        payment: JobPaymentStatus.paid,
        status: JobStatus.completed,
      );
      Future<List<String>> run(JobQuery q) async =>
          ids(await repo.fetchRange(q));

      expect(await run(const JobQuery(technicianId: 't1')), ['3', '2', '1']);
      expect(await run(const JobQuery(companyId: 'c1')), ['4', '3', '1']);
      expect(await run(const JobQuery(payment: JobPaymentStatus.paid)), [
        '4',
        '3',
        '2',
      ]);
      expect(await run(const JobQuery(status: JobStatus.completed)), [
        '4',
        '3',
        '2',
      ]);
      expect(
        await run(
          const JobQuery(
            technicianId: 't1',
            companyId: 'c1',
            payment: JobPaymentStatus.paid,
            status: JobStatus.completed,
          ),
        ),
        ['3'],
      );
      expect(
        await run(
          const JobQuery(
            companyId: 'c1',
            status: JobStatus.completed,
            payment: JobPaymentStatus.paid,
          ),
        ),
        ['4', '3'],
      );
      expect(
        await run(
          const JobQuery(
            payment: JobPaymentStatus.unpaid,
            status: JobStatus.open,
          ),
        ),
        ['1'],
      );
    });

    test('archived jobs are excluded unless includeArchived', () async {
      await seed('live', date: day(1));
      await seed('gone', date: day(2), isDeleted: true);
      expect(ids(await repo.fetchRange(const JobQuery())), ['live']);
      expect(
        ids(await repo.fetchRange(const JobQuery(includeArchived: true))),
        ['gone', 'live'],
      );
    });

    test(
      'search matches Urdu/Arabic digits, names, company and note',
      () async {
        await seed(
          'a',
          date: day(1),
          invoice: '4521',
          clientName: 'Bilal',
          clientContact: '+966 55 123 4567',
          technicianName: 'Ahsan',
          companyName: 'Zain',
        );
        await seed('b', date: day(2), invoice: '9999', clientName: 'Omar');
        Future<List<String>> run(String s) async =>
            ids(await repo.fetchRange(JobQuery(search: s)));

        expect(await run('٤٥٢١'), ['a']);
        expect(await run('۴۵۲۱'), ['a']);
        expect(await run('٩٦٦٥٥١٢٣'), ['a']);
        expect(await run('ahsan'), ['a']);
        expect(await run('zain'), ['a']);
        expect(await run('omar'), ['b']);
      },
    );

    test('reads at most limit documents and reports truncation', () async {
      for (var d = 1; d <= 5; d++) {
        await seed('j$d', date: day(d));
      }
      final page = await repo.fetchRangePage(const JobQuery(), limit: 3);
      expect(ids(page.jobs), ['j5', 'j4', 'j3']);
      expect(page.hasMore, isTrue);
      final all = await repo.fetchRangePage(const JobQuery(), limit: 10);
      expect(all.jobs, hasLength(5));
      expect(all.hasMore, isFalse);
    });
  });

  group('fetchPage', () {
    test('pages with an opaque cursor until exhausted', () async {
      for (var d = 1; d <= 7; d++) {
        await seed('j$d', date: day(d));
      }
      final p1 = await repo.fetchPage(const JobQuery(), pageSize: 3);
      expect(ids(p1.jobs), ['j7', 'j6', 'j5']);
      expect(p1.hasMore, isTrue);
      final p2 = await repo.fetchPage(
        const JobQuery(),
        pageSize: 3,
        cursor: p1.cursor,
      );
      expect(ids(p2.jobs), ['j4', 'j3', 'j2']);
      expect(p2.hasMore, isTrue);
      final p3 = await repo.fetchPage(
        const JobQuery(),
        pageSize: 3,
        cursor: p2.cursor,
      );
      expect(ids(p3.jobs), ['j1']);
      expect(p3.hasMore, isFalse);
    });

    test('client filter refills the page from later batches', () async {
      // Newest 6 are paid; the 4 oldest are unpaid and match the filter.
      for (var d = 1; d <= 10; d++) {
        await seed(
          'j$d',
          date: day(d),
          technicianId: 't1',
          payment: d > 4 ? JobPaymentStatus.paid : JobPaymentStatus.unpaid,
        );
      }
      final page = await repo.fetchPage(
        const JobQuery(technicianId: 't1', payment: JobPaymentStatus.unpaid),
        pageSize: 3,
      );
      expect(ids(page.jobs), ['j4', 'j3', 'j2']);
      expect(page.hasMore, isTrue);
      final next = await repo.fetchPage(
        const JobQuery(technicianId: 't1', payment: JobPaymentStatus.unpaid),
        pageSize: 3,
        cursor: page.cursor,
      );
      expect(ids(next.jobs), ['j1']);
      expect(next.hasMore, isFalse);
    });

    test(
      'scan rounds are bounded; short page keeps hasMore and cursor',
      () async {
        for (var d = 1; d <= 10; d++) {
          await seed(
            'j$d',
            date: day(d),
            status: d == 1 ? JobStatus.completed : JobStatus.open,
            technicianId: 't1',
          );
        }
        final bounded = JobQueryRepository(paths, maxScanRounds: 2);
        const q = JobQuery(technicianId: 't1', status: JobStatus.completed);
        final first = await bounded.fetchPage(q, pageSize: 3);
        expect(first.jobs, isEmpty);
        expect(first.hasMore, isTrue);
        expect(first.cursor, isNotNull);

        var page = first;
        var pages = 1;
        while (page.jobs.isEmpty && page.hasMore) {
          page = await bounded.fetchPage(q, pageSize: 3, cursor: page.cursor);
          pages++;
        }
        expect(ids(page.jobs), ['j1']);
        expect(pages, 2);
      },
    );

    test(
      'page is not padded past a full page: cursor follows last returned',
      () async {
        for (var d = 1; d <= 6; d++) {
          await seed('j$d', date: day(d));
        }
        final page = await repo.fetchPage(const JobQuery(), pageSize: 2);
        final next = await repo.fetchPage(
          const JobQuery(),
          pageSize: 2,
          cursor: page.cursor,
        );
        expect(ids(page.jobs) + ids(next.jobs), ['j6', 'j5', 'j4', 'j3']);
      },
    );

    test(
      'date range + server equality + client filter page together',
      () async {
        // Range keeps j2..j11; c1 = odd days; open = day not divisible by 3.
        for (var d = 1; d <= 12; d++) {
          await seed(
            'j$d',
            date: day(d),
            companyId: d.isOdd ? 'c1' : 'c2',
            status: d % 3 == 0 ? JobStatus.completed : JobStatus.open,
          );
        }
        final q = JobQuery(
          from: day(2, 0),
          to: day(12, 0),
          companyId: 'c1',
          status: JobStatus.open,
        );
        final first = await repo.fetchPage(q, pageSize: 2);
        expect(ids(first.jobs), ['j11', 'j7']);
        expect(first.hasMore, isTrue);
        final second = await repo.fetchPage(
          q,
          pageSize: 2,
          cursor: first.cursor,
        );
        expect(ids(second.jobs), ['j5']);
        expect(second.hasMore, isFalse);
      },
    );

    test('rejects a foreign cursor', () {
      expect(
        () => repo.fetchPage(const JobQuery(), cursor: 'nope'),
        throwsArgumentError,
      );
    });
  });

  group('findByInvoice', () {
    test(
      'uses frozen normalization, optional company, skips archived',
      () async {
        await seed('a', date: day(1), invoice: '5001', companyId: 'c1');
        await seed('b', date: day(2), invoice: '5001', companyId: 'c2');
        await seed('c', date: day(3), invoice: 'INV-5001', companyId: 'c1');
        await seed(
          'd',
          date: day(4),
          invoice: '5001',
          companyId: 'c1',
          isDeleted: true,
        );
        await seed('e', date: day(5), invoice: '5002', companyId: 'c1');

        final all = await repo.findByInvoice(' inv-5001 ');
        expect(ids(all)..sort(), ['a', 'b', 'c']);
        final scoped = await repo.findByInvoice('5001', companyId: 'c1');
        expect(ids(scoped)..sort(), ['a', 'c']);
        expect(await repo.findByInvoice('   '), isEmpty);
        expect(await repo.findByInvoice('INV-'), isEmpty);
      },
    );
  });

  group('watchDay', () {
    test('streams only that day, newest first, without archived', () async {
      await seed('early', date: day(8, 8));
      await seed('late', date: day(8, 18));
      await seed('archived', date: day(8, 12), isDeleted: true);
      await seed('yesterday', date: day(7, 23));
      await seed('tomorrow', date: day(9, 0));

      final stream = repo.watchDay(DateTime(2026, 12, 8, 15));
      expect(ids(await stream.first), ['late', 'early']);

      final updates = repo.watchDay(DateTime(2026, 12, 8));
      final emissions = <List<String>>[];
      final sub = updates.listen((jobs) => emissions.add(ids(jobs)));
      await pumpEventQueue();
      await seed('noon', date: day(8, 12));
      await pumpEventQueue();
      await sub.cancel();
      expect(emissions.last, ['late', 'noon', 'early']);
    });
  });

  group('providers', () {
    test('signed-out reads are empty and never touch Firestore', () async {
      final container = ProviderContainer(
        overrides: [ownerUidProvider.overrideWithValue(null)],
      );
      addTearDown(container.dispose);
      // Riverpod 3 pauses unlistened autoDispose providers; hold listeners.
      final subs = [
        container.listen(todayJobsProvider, (_, _) {}),
        container.listen(dayJobsProvider(day(8)), (_, _) {}),
        container.listen(jobRangeProvider(const JobQuery()), (_, _) {}),
        container.listen(jobDetailProvider('x'), (_, _) {}),
      ];
      for (final sub in subs) {
        addTearDown(sub.close);
      }
      expect(await container.read(todayJobsProvider.future), isEmpty);
      expect(await container.read(dayJobsProvider(day(8)).future), isEmpty);
      expect(
        await container.read(jobRangeProvider(const JobQuery()).future),
        isEmpty,
      );
      expect(await container.read(jobDetailProvider('x').future), isNull);
    });

    test('signed-in range provider reads the owner subtree', () async {
      await seed('a', date: day(1));
      final container = ProviderContainer(
        overrides: [
          ownerUidProvider.overrideWithValue('owner-1'),
          ownerPathsProvider.overrideWithValue(paths),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(
        jobRangeProvider(const JobQuery()),
        (_, _) {},
      );
      addTearDown(sub.close);
      final jobs = await container.read(
        jobRangeProvider(const JobQuery()).future,
      );
      expect(ids(jobs), ['a']);
    });

    test(
      'todayProvider rolls over at local midnight and cancels its timer',
      () async {
        var now = DateTime(2026, 12, 8, 23, 59, 59);
        final container = ProviderContainer(
          overrides: [jobClockProvider.overrideWithValue(() => now)],
        );
        expect(container.read(todayProvider), DateTime(2026, 12, 8));
        expect(container.read(selectedDayProvider), DateTime(2026, 12, 8));

        var rolled = 0;
        container.listen(todayProvider, (_, _) => rolled++);
        now = DateTime(2026, 12, 9, 0, 0, 1);
        await Future<void>.delayed(const Duration(milliseconds: 2300));
        expect(rolled, 1);
        expect(container.read(todayProvider), DateTime(2026, 12, 9));
        container.dispose();
      },
    );
  });
}
