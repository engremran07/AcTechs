import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/company_model.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/features/jobs/presentation/jobs_screen.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';

import '../../helpers/pump_app.dart';

void main() {
  final day = DateTime(2026, 12, 8);
  final nextDay = DateTime(2026, 12, 9);

  const tech1 = TechnicianProfile(
    id: 't1',
    name: 'Ahmed Khan',
    phones: [
      TechnicianPhone(e164: '+923001234567', country: 'PK', isPrimary: true),
    ],
  );
  const tech2 = TechnicianProfile(id: 't2', name: 'Bilal Raza');
  const company = CompanyModel(id: 'c1', name: 'Cool Air Co');

  final jobPaid = JobModel(
    id: 'j1',
    invoiceNumber: 'INV-100',
    clientName: 'Client One',
    date: day,
    companyId: 'c1',
    companyName: 'Cool Air Co',
    technicianId: 't1',
    technicianName: 'Ahmed Khan',
    technicianPhone: '+923001234567',
    status: JobStatus.completed,
    paymentStatus: JobPaymentStatus.paid,
    paidAt: day,
    acUnits: const [AcUnit(type: 'split', quantity: 2)],
    charges: const InvoiceCharges(
      acBracket: true,
      bracketCount: 1,
      bracketAmount: 150,
    ),
  );
  final jobUnpaid = JobModel(
    id: 'j2',
    invoiceNumber: 'INV-200',
    clientName: 'Client Two',
    date: day,
    technicianId: 't2',
    technicianName: 'Bilal Raza',
  );
  final jobNextDay = JobModel(
    id: 'j3',
    invoiceNumber: 'INV-300',
    clientName: 'Client Three',
    date: nextDay,
    technicianId: 't1',
    technicianName: 'Ahmed Khan',
  );

  List<Override> buildOverrides({
    List<JobModel>? jobs,
    _FakeJobQueries? repository,
  }) {
    return [
      jobQueryRepositoryProvider.overrideWithValue(
        repository ?? _FakeJobQueries(jobs ?? [jobPaid, jobUnpaid]),
      ),
      techniciansProvider.overrideWith(
        (ref) => Stream.value(const [tech1, tech2]),
      ),
      companiesProvider.overrideWith((ref) => Stream.value(const [company])),
    ];
  }

  testWidgets(
    'renders history across dates with company, type and technician',
    (tester) async {
      final repository = _FakeJobQueries([jobPaid, jobUnpaid, jobNextDay]);
      await pumpApp(
        tester,
        const JobsScreen(),
        overrides: buildOverrides(repository: repository),
        surfaceSize: const Size(900, 1400),
      );
      await tester.pumpAndSettle();

      expect(find.text('All Jobs'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      expect(find.text('INV-300'), findsOneWidget);
      expect(find.textContaining('08/12/2026'), findsWidgets);
      expect(find.textContaining('Installation'), findsWidgets);
      expect(repository.requests.single.query.from, isNull);
      expect(repository.requests.single.query.to, isNull);
      expect(repository.requests.single.size, 30);
      expect(find.text('INV-100'), findsOneWidget);
      expect(find.text('Client One'), findsOneWidget);
      expect(find.text('Cool Air Co'), findsOneWidget);
      expect(find.text('CAC'), findsWidgets);
      expect(find.text('Ahmed Khan'), findsNWidgets(2));
      expect(find.text('2 units'), findsOneWidget);
      expect(find.text('SAR 150'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Paid'), findsWidgets);
      expect(find.text('INV-200'), findsOneWidget);
      expect(find.text('Bilal Raza'), findsOneWidget);
    },
  );

  testWidgets('search filters history', (tester) async {
    await pumpApp(tester, const JobsScreen(), overrides: buildOverrides());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'client two');
    await tester.pumpAndSettle();

    expect(find.text('INV-200'), findsOneWidget);
    expect(find.text('INV-100'), findsNothing);
  });

  testWidgets('payment chip filters the list', (tester) async {
    await pumpApp(tester, const JobsScreen(), overrides: buildOverrides());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Unpaid'));
    await tester.pumpAndSettle();

    expect(find.text('INV-200'), findsOneWidget);
    expect(find.text('INV-100'), findsNothing);
  });

  testWidgets('initialTechnicianId narrows the list and labels the chip', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const JobsScreen(initialTechnicianId: 't2'),
      overrides: buildOverrides(),
    );
    await tester.pumpAndSettle();

    expect(find.text('INV-200'), findsOneWidget);
    expect(find.text('INV-100'), findsNothing);
    expect(find.widgetWithText(FilterChip, 'Bilal Raza'), findsOneWidget);
  });

  testWidgets('company and payment deep-link filters remain combined', (
    tester,
  ) async {
    final repository = _FakeJobQueries([jobPaid, jobUnpaid, jobNextDay]);
    await pumpApp(
      tester,
      const JobsScreen(initialCompanyId: 'c1', initialPayment: 'paid'),
      overrides: buildOverrides(repository: repository),
    );
    await tester.pumpAndSettle();
    expect(find.text('INV-100'), findsOneWidget);
    expect(find.text('INV-200'), findsNothing);
    expect(repository.requests.single.query.companyId, 'c1');
    expect(repository.requests.single.query.payment, JobPaymentStatus.paid);
  });

  testWidgets('empty history shows the empty state without clear filters', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(jobs: []),
    );
    await tester.pumpAndSettle();

    expect(find.text('No jobs found'), findsOneWidget);
    expect(find.text('Clear Filters'), findsNothing);
  });

  testWidgets('clear filters restores history', (tester) async {
    await pumpApp(
      tester,
      const JobsScreen(initialPayment: 'paid'),
      overrides: buildOverrides(jobs: [jobUnpaid]),
    );
    await tester.pumpAndSettle();

    expect(find.text('No jobs found'), findsOneWidget);
    await tester.tap(find.text('Clear Filters'));
    await tester.pumpAndSettle();

    expect(find.text('INV-200'), findsOneWidget);
  });

  testWidgets('status filter re-queries all dates with a fresh cursor', (
    tester,
  ) async {
    final repository = _FakeJobQueries([jobPaid, jobUnpaid, jobNextDay]);
    await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButton<JobStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();

    expect(find.text('INV-100'), findsOneWidget);
    expect(find.text('INV-200'), findsNothing);
    expect(find.text('INV-300'), findsNothing);
    expect(repository.requests.last.query.status, JobStatus.completed);
    expect(repository.requests.last.cursor, isNull);
  });

  testWidgets('tapping a job card pushes its details route', (tester) async {
    final repository = _FakeJobQueries([jobPaid, jobUnpaid]);
    final router = await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('INV-100'));
    await tester.pumpAndSettle();

    expect(find.text('route:/jobs/j1'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(repository.requests, hasLength(2));
  });

  testWidgets('load more uses the opaque cursor and retains older jobs', (
    tester,
  ) async {
    final repository = _FakeJobQueries([])
      ..fetch = (query, cursor, size) async => cursor == null
          ? JobPage(jobs: [jobNextDay], cursor: 'next', hasMore: true)
          : JobPage(jobs: [jobPaid], cursor: 'last');
    await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(repository: repository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Load more jobs'));
    await tester.pumpAndSettle();

    expect(repository.requests.last.cursor, 'next');
    expect(find.text('INV-300'), findsOneWidget);
    expect(find.text('INV-100'), findsOneWidget);
    expect(find.text('Load more jobs'), findsNothing);
  });

  testWidgets('empty filtered page still offers continuation', (tester) async {
    final repository = _FakeJobQueries([])
      ..fetch = (query, cursor, size) async => cursor == null
          ? const JobPage(cursor: 'skipped', hasMore: true)
          : JobPage(jobs: [jobPaid]);
    await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(repository: repository),
    );
    await tester.pumpAndSettle();
    expect(find.text('No jobs found'), findsOneWidget);
    await tester.tap(find.text('Load more jobs'));
    await tester.pumpAndSettle();
    expect(find.text('INV-100'), findsOneWidget);
    expect(repository.requests.last.cursor, 'skipped');
  });

  testWidgets('initial load failure is explicit and retry recovers', (
    tester,
  ) async {
    var attempts = 0;
    final repository = _FakeJobQueries([])
      ..fetch = (query, cursor, size) async {
        if (++attempts == 1) throw StateError('private backend failure');
        return JobPage(jobs: [jobPaid]);
      };
    await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(repository: repository),
    );
    await tester.pumpAndSettle();
    expect(
      find.text("Couldn't load your jobs. Please try again."),
      findsOneWidget,
    );
    expect(find.textContaining('private backend'), findsNothing);
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('INV-100'), findsOneWidget);
  });

  testWidgets('load-more failure retains jobs and retries the same cursor', (
    tester,
  ) async {
    var attempts = 0;
    final repository = _FakeJobQueries([])
      ..fetch = (query, cursor, size) async {
        if (cursor == null) {
          return JobPage(jobs: [jobNextDay], cursor: 'next', hasMore: true);
        }
        if (++attempts == 1) throw JobException.loadFailed();
        return JobPage(jobs: [jobPaid]);
      };
    await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(repository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load more jobs'));
    await tester.pumpAndSettle();
    expect(find.text('INV-300'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();
    expect(find.text('INV-100'), findsOneWidget);
    expect(repository.requests.skip(1).map((request) => request.cursor), [
      'next',
      'next',
    ]);
  });

  testWidgets('stale concurrent filter results never mix with the new list', (
    tester,
  ) async {
    final stale = Completer<JobPage>();
    final repository = _FakeJobQueries([])
      ..fetch = (query, cursor, size) => query.payment == null
          ? stale.future
          : Future.value(JobPage(jobs: [jobUnpaid]));
    await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(repository: repository),
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'Unpaid'));
    await tester.pumpAndSettle();
    expect(find.text('INV-200'), findsOneWidget);
    stale.complete(JobPage(jobs: [jobPaid], cursor: 'stale', hasMore: true));
    await tester.pumpAndSettle();
    expect(find.text('INV-100'), findsNothing);
    expect(find.text('INV-200'), findsOneWidget);
    expect(find.text('Load more jobs'), findsNothing);
  });

  testWidgets('filter changes discard an in-flight history continuation', (
    tester,
  ) async {
    final stalePage = Completer<JobPage>();
    final repository = _FakeJobQueries([])
      ..fetch = (query, cursor, size) {
        if (query.payment != null) {
          return Future.value(JobPage(jobs: [jobUnpaid]));
        }
        if (cursor != null) return stalePage.future;
        return Future.value(
          JobPage(jobs: [jobNextDay], cursor: 'next', hasMore: true),
        );
      };
    await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(repository: repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load more jobs'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Unpaid'));
    await tester.pumpAndSettle();
    stalePage.complete(
      JobPage(jobs: [jobPaid], cursor: 'stale', hasMore: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('INV-200'), findsOneWidget);
    expect(find.text('INV-100'), findsNothing);
    expect(find.text('INV-300'), findsNothing);
    expect(find.text('Load more jobs'), findsNothing);
  });

  testWidgets('archived jobs remain excluded from history', (tester) async {
    await pumpApp(
      tester,
      const JobsScreen(),
      overrides: buildOverrides(
        jobs: [jobPaid, jobUnpaid.copyWith(isDeleted: true)],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('INV-100'), findsOneWidget);
    expect(find.text('INV-200'), findsNothing);
  });
}

typedef _PageRequest = ({JobQuery query, Object? cursor, int size});

class _FakeJobQueries extends JobQueryRepository {
  _FakeJobQueries(this.jobs)
    : super(OwnerPaths(FakeFirebaseFirestore(), 'test-owner'));

  final List<JobModel> jobs;
  final requests = <_PageRequest>[];
  Future<JobPage> Function(JobQuery, Object?, int)? fetch;

  @override
  Future<JobPage> fetchPage(JobQuery q, {Object? cursor, int pageSize = 30}) {
    requests.add((query: q, cursor: cursor, size: pageSize));
    return fetch?.call(q, cursor, pageSize) ??
        Future.value(JobPage(jobs: jobs.where(q.matches).toList()));
  }
}
