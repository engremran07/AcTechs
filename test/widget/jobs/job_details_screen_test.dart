import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_screen.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/payments/data/payment_repository.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';

import '../../helpers/pump_app.dart';

void main() {
  final baseJob = JobModel(
    id: 'j1',
    invoiceNumber: 'INV-1',
    clientName: 'Client One',
    clientContact: '0501234567',
    companyName: 'Acme AC',
    date: DateTime(2026, 1, 5),
    technicianId: 't1',
    technicianName: 'Tech One',
    technicianPhone: '+966512345678',
    acUnits: const [AcUnit(type: 'Split AC', quantity: 2)],
    assignmentLog: [
      TechnicianAssignmentEntry(
        at: DateTime(2026, 1, 2),
        toTechnicianId: 't1',
        toTechnicianName: 'Tech One',
      ),
    ],
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 6),
  );

  const techTwo = TechnicianProfile(
    id: 't2',
    name: 'Tech Two',
    phones: [
      TechnicianPhone(e164: '+966501112233', country: 'SA', isPrimary: true),
    ],
  );

  final sharedJob = baseJob.copyWith(
    charges: const InvoiceCharges(
      acBracket: true,
      bracketCount: 1,
      bracketAmount: 50,
    ),
    technicianShares: const [
      TechnicianShare(
        technicianId: 't1',
        technicianName: 'Tech One',
        units: [AcUnit(type: 'Split AC', quantity: 1)],
        bracketCount: 1,
      ),
      TechnicianShare(
        technicianId: 't2',
        technicianName: 'Tech Two',
        units: [AcUnit(type: 'Split AC', quantity: 1)],
      ),
    ],
  );

  List<Override> overridesFor({
    JobModel? job,
    Object? error,
    _FakeJobRepository? jobs,
    _FakePaymentRepository? payments,
  }) {
    return [
      jobDetailProvider.overrideWith(
        (ref, id) => error != null
            ? Stream<JobModel?>.error(error)
            : Stream<JobModel?>.value(job),
      ),
      jobRepositoryProvider.overrideWithValue(jobs ?? _FakeJobRepository()),
      paymentRepositoryProvider.overrideWithValue(
        payments ?? _FakePaymentRepository(),
      ),
      techniciansProvider.overrideWith(
        (ref) => Stream.value(const <TechnicianProfile>[techTwo]),
      ),
    ];
  }

  const tallSurface = Size(900, 2400);

  Finder whatsAppIcon() => find.byWidgetPredicate(
    (widget) =>
        widget is FaIcon &&
        widget.icon?.codePoint == FontAwesomeIcons.whatsapp.codePoint,
  );

  testWidgets('renders job fields with technician WhatsApp button', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(job: baseJob),
      surfaceSize: tallSurface,
    );
    await tester.pumpAndSettle();

    expect(find.text('Client One'), findsOneWidget);
    expect(find.text('INV-1'), findsWidgets); // App bar title + info row.
    expect(find.text('Acme AC'), findsOneWidget);
    expect(find.text('Tech One'), findsWidgets); // Contact row + history.
    expect(find.text('Open'), findsWidgets); // Status badge + timeline.
    expect(find.text('Assignment history'), findsOneWidget);
    expect(whatsAppIcon(), findsOneWidget);
    expect(find.byIcon(Icons.sms), findsNothing);
    expect(find.byIcon(Icons.sms_outlined), findsNothing);
  });

  testWidgets('status change writes through the job repository', (
    tester,
  ) async {
    final jobs = _FakeJobRepository();
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(job: baseJob, jobs: jobs),
      surfaceSize: tallSurface,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Update status'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(jobs.statusCalls, hasLength(1));
    expect(jobs.statusCalls.single.jobId, 'j1');
    expect(jobs.statusCalls.single.status, JobStatus.completed);
  });

  testWidgets('reassignment flow picks a technician and calls the repository', (
    tester,
  ) async {
    final jobs = _FakeJobRepository();
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(job: baseJob, jobs: jobs),
      surfaceSize: tallSurface,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reassign technician'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tech Two').last);
    await tester.pumpAndSettle();

    expect(jobs.reassignCalls, hasLength(1));
    expect(jobs.reassignCalls.single.jobId, 'j1');
    expect(jobs.reassignCalls.single.toId, 't2');
  });

  testWidgets('payment action does not bypass Company Payments', (
    tester,
  ) async {
    final payments = _FakePaymentRepository();
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(job: baseJob, payments: payments),
      surfaceSize: tallSurface,
    );
    await tester.pumpAndSettle();

    expect(find.text('Mark as Paid'), findsNothing);
    expect(find.text('Company Payments'), findsOneWidget);
    expect(payments.paidCalls, isEmpty);
  });

  testWidgets('edit action pushes the edit route', (tester) async {
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(job: baseJob),
      surfaceSize: tallSurface,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.text('route:/jobs/j1/edit'), findsOneWidget);
  });

  testWidgets('shows the empty state when the job no longer exists', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(job: null),
    );
    await tester.pumpAndSettle();

    expect(find.text('Job not found'), findsOneWidget);
  });

  testWidgets('shows a localized error card on load failure', (tester) async {
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(error: JobException.loadFailed()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorCard), findsOneWidget);
  });

  testWidgets('renders the shared allotment on the technician card', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(job: sharedJob),
      surfaceSize: tallSurface,
    );
    await tester.pumpAndSettle();

    expect(find.text('Technician shares'), findsOneWidget);
    expect(find.text('Tech Two'), findsOneWidget);
    expect(find.text('Split AC × 1 · Bracket × 1'), findsOneWidget);
    expect(find.text('Split AC × 1'), findsOneWidget);
    expect(find.text('Edit allotment'), findsOneWidget);
  });

  testWidgets('share sheet saves a full allotment via the repository', (
    tester,
  ) async {
    final jobs = _FakeJobRepository();
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(job: baseJob, jobs: jobs),
      surfaceSize: tallSurface,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Split between technicians'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Technician'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tech Two').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('share-0-inc-Split AC')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('share-0-inc-Split AC')));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(jobs.shareCalls, hasLength(1));
    expect(jobs.shareCalls.single.jobId, 'j1');
    final share = jobs.shareCalls.single.shares.single;
    expect(share.technicianId, 't2');
    expect(share.units.single.type, 'Split AC');
    expect(share.units.single.quantity, 2);
  });

  testWidgets('share sheet blocks save and shows a hint on mismatch', (
    tester,
  ) async {
    final jobs = _FakeJobRepository();
    await pumpApp(
      tester,
      const JobDetailsScreen(jobId: 'j1'),
      overrides: overridesFor(job: baseJob, jobs: jobs),
      surfaceSize: tallSurface,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Split between technicians'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Technician'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tech Two').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('share-0-inc-Split AC')));
    await tester.pump();

    expect(find.text('Allot every unit before saving.'), findsOneWidget);
    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(save.onPressed, isNull);
    expect(jobs.shareCalls, isEmpty);
  });
}

class _FakeJobRepository extends JobRepository {
  _FakeJobRepository() : super(OwnerPaths(FakeFirebaseFirestore(), 'owner'));

  final List<({String jobId, JobStatus status, int? unitsPending})>
  statusCalls = [];
  final List<({String jobId, String? toId})> reassignCalls = [];
  final List<({String jobId, List<TechnicianShare> shares})> shareCalls = [];

  @override
  Future<void> setStatus(
    String jobId,
    JobStatus status, {
    int? unitsPending,
    String? pendingReason,
  }) async {
    statusCalls.add((jobId: jobId, status: status, unitsPending: unitsPending));
  }

  @override
  Future<void> reassignTechnician({
    required String jobId,
    TechnicianProfile? to,
  }) async {
    reassignCalls.add((jobId: jobId, toId: to?.id));
  }

  @override
  Future<void> updateShares(String jobId, List<TechnicianShare> shares) async {
    shareCalls.add((jobId: jobId, shares: shares));
  }
}

class _FakePaymentRepository extends PaymentRepository {
  _FakePaymentRepository()
    : super(OwnerPaths(FakeFirebaseFirestore(), 'owner'));

  final List<({List<String> ids, bool paid})> paidCalls = [];

  @override
  Future<int> setJobsPaid(List<String> jobIds, {required bool paid}) async {
    paidCalls.add((ids: jobIds, paid: paid));
    return jobIds.length;
  }
}
