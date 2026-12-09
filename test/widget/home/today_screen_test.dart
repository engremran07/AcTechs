import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/features/home/presentation/today_screen.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_widgets.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';

import '../../helpers/pump_app.dart';

void main() {
  final openJob = JobModel(
    id: 'j1',
    invoiceNumber: 'INV-1',
    clientName: 'Acme Corp',
    companyName: 'Cool Air Co',
    technicianId: 't1',
    technicianName: 'Ali Khan',
    technicianPhone: '+923001234567',
    acUnits: const [AcUnit(type: 'split', quantity: 2)],
    date: DateTime(2026, 12, 8, 9),
  );
  final completedJob = JobModel(
    id: 'j2',
    invoiceNumber: 'INV-2',
    clientName: 'Blue Mart',
    companyName: 'Blue Air',
    technicianId: 't2',
    technicianName: 'Sara Ahmed',
    status: JobStatus.completed,
    paymentStatus: JobPaymentStatus.paid,
    paidAt: DateTime(2026, 12, 8, 12),
    date: DateTime(2026, 12, 8, 10),
  );

  List<Override> overrides({
    List<JobModel> jobs = const [],
    Object? jobsError,
    _FakeJobRepository? repository,
  }) {
    return [
      todayJobsProvider.overrideWith(
        (ref) => jobsError != null
            ? Stream<List<JobModel>>.error(jobsError)
            : Stream.value(jobs),
      ),
      todayProvider.overrideWith((ref) => DateTime(2026, 12, 8)),
      jobRepositoryProvider.overrideWithValue(
        repository ?? _FakeJobRepository(),
      ),
    ];
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets('renders jobs from all companies and jobs-only summary', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const TodayScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(jobs: [openJob, completedJob]),
    );
    await settle(tester);

    // Jobs with technician name/contact and badges.
    expect(find.text('INV-1'), findsOneWidget);
    expect(find.text('Acme Corp'), findsOneWidget);
    expect(find.text('Ali Khan'), findsOneWidget);
    expect(find.text('INV-2'), findsOneWidget);
    expect(find.text('Sara Ahmed'), findsOneWidget);
    expect(find.text('Unpaid'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget);

    expect(find.text('Cool Air Co'), findsOneWidget);
    expect(find.text('Blue Air'), findsOneWidget);
    expect(find.text('Installation'), findsNWidgets(2));
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Daily invoices'), findsNothing);
    expect(find.text('Money In'), findsNothing);
  });

  testWidgets('shows the empty state when no jobs exist today', (tester) async {
    await pumpApp(
      tester,
      const TodayScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(),
    );
    await settle(tester);

    expect(find.text('No jobs submitted today'), findsOneWidget);
    // No pending invoices -> card hidden.
    expect(find.text('Daily invoices'), findsNothing);
  });

  testWidgets('shows a localized error card with retry on stream failure', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const TodayScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(jobsError: JobException.loadFailed()),
    );
    await settle(tester);

    expect(
      find.text("Couldn't load your jobs. Please try again."),
      findsOneWidget,
    );
    expect(find.text('Try Again'), findsOneWidget);
  });

  testWidgets('tapping a job opens its detail route', (tester) async {
    await pumpApp(
      tester,
      const TodayScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(jobs: [openJob]),
    );
    await settle(tester);

    await tester.ensureVisible(find.text('INV-1'));
    await tester.tap(find.text('INV-1'));
    await settle(tester);

    expect(find.text('route:/jobs/j1'), findsOneWidget);
  });

  testWidgets('quick action navigates to daily ingestion', (tester) async {
    await pumpApp(
      tester,
      const TodayScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(),
    );
    await settle(tester);

    await tester.ensureVisible(find.text('Ingest Jobs'));
    await tester.tap(find.text('Ingest Jobs'));
    await settle(tester);

    expect(find.text('route:/invoices'), findsOneWidget);
  });

  testWidgets('mirrors to RTL with localized text for Urdu', (tester) async {
    await pumpApp(
      tester,
      const TodayScreen(),
      locale: const Locale('ur'),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(),
    );
    await settle(tester);

    expect(find.text('آج کے کام'), findsOneWidget);
    expect(find.text('آج کوئی کام جمع نہیں ہوا'), findsOneWidget);
    final context = tester.element(find.byType(TodayScreen));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('Today filters lifecycle locally and excludes archived jobs', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const TodayScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(
        jobs: [
          openJob,
          completedJob,
          openJob.copyWith(
            id: 'archived',
            invoiceNumber: 'ARCHIVED',
            isDeleted: true,
          ),
        ],
      ),
    );
    await settle(tester);
    expect(find.text('ARCHIVED'), findsNothing);
    await tester.tap(find.byType(DropdownButton<JobStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    expect(find.text('INV-2'), findsOneWidget);
    expect(find.text('INV-1'), findsNothing);
    await tester.tap(find.byType(DropdownButton<JobStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelled').last);
    await tester.pumpAndSettle();
    expect(find.text('No jobs found'), findsOneWidget);
  });

  testWidgets('maintenance shows company and type, completes without units', (
    tester,
  ) async {
    final repository = _FakeJobRepository();
    final job = openJob.copyWith(
      jobType: JobType.maintenance,
      acUnits: [],
      clientName: '',
    );
    await pumpApp(
      tester,
      const TodayScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(jobs: [job], repository: repository),
    );
    await settle(tester);
    expect(find.text('Cool Air Co'), findsOneWidget);
    expect(find.text('Maintenance'), findsOneWidget);
    expect(find.text('0 units'), findsNothing);
    await tester.tap(find.text('Update status'));
    await tester.pumpAndSettle();
    expect(find.text('Partial'), findsNothing);
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    expect(repository.calls.single.status, JobStatus.completed);
    expect(repository.calls.single.units, isNull);
    expect(find.text('route:/jobs/j1'), findsNothing);
  });

  testWidgets(
    'postponed maintenance asks for a reason, cancellation confirms',
    (tester) async {
      final repository = _FakeJobRepository();
      await pumpApp(
        tester,
        const TodayScreen(),
        surfaceSize: const Size(600, 1600),
        overrides: overrides(
          jobs: [openJob.copyWith(jobType: JobType.maintenance, acUnits: [])],
          repository: repository,
        ),
      );
      await settle(tester);
      await tester.tap(find.text('Update status'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Postponed').last);
      await tester.pumpAndSettle();
      expect(repository.calls, isEmpty);
      await tester.enterText(find.byType(TextField), 'Customer unavailable');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repository.calls.single.status, JobStatus.postponed);
      expect(repository.calls.single.reason, 'Customer unavailable');
      await tester.tap(find.text('Update status'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelled').last);
      await tester.pumpAndSettle();
      expect(repository.calls, hasLength(1));
      await tester.tap(find.widgetWithText(FilledButton, 'Cancel job'));
      await tester.pumpAndSettle();
      expect(repository.calls.last.status, JobStatus.cancelled);
    },
  );

  testWidgets('partial installation validates units before updating', (
    tester,
  ) async {
    final repository = _FakeJobRepository();
    await pumpApp(
      tester,
      const TodayScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(jobs: [openJob], repository: repository),
    );
    await settle(tester);
    await tester.tap(find.text('Update status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Partial').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '3');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.calls, isEmpty);
    await tester.enterText(find.byType(TextFormField).first, '1');
    await tester.enterText(find.byType(TextFormField).last, 'Return tomorrow');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.calls.single.status, JobStatus.partial);
    expect(repository.calls.single.units, 1);
    expect(repository.calls.single.reason, 'Return tomorrow');
  });

  testWidgets('maintenance details do not offer unit or shared-work editing', (
    tester,
  ) async {
    final job = openJob.copyWith(jobType: JobType.maintenance, acUnits: []);
    await pumpApp(
      tester,
      Scaffold(
        body: Column(
          children: [
            JobDetailsTechnicianCard(job: job),
            JobDetailsWorkCard(job: job),
          ],
        ),
      ),
      overrides: overrides(),
      surfaceSize: const Size(600, 1600),
    );
    await settle(tester);
    expect(find.text('Split between technicians'), findsNothing);
    expect(find.text('AC Units'), findsNothing);
    expect(find.text('Maintenance'), findsOneWidget);
  });
}

class _FakeJobRepository extends JobRepository {
  _FakeJobRepository()
    : super(OwnerPaths(FakeFirebaseFirestore(), 'test-owner'));

  final calls = <({String id, JobStatus status, int? units, String? reason})>[];

  @override
  Future<void> setStatus(
    String jobId,
    JobStatus status, {
    int? unitsPending,
    String? pendingReason,
  }) async {
    calls.add((
      id: jobId,
      status: status,
      units: unitsPending,
      reason: pendingReason,
    ));
  }
}
