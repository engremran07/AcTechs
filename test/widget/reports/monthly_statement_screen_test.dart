import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/reports/presentation/monthly_statement_screen.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

// Behaviour tests for the solo-model monthly statement. Intended home:
// test/widget/reports/monthly_statement_screen_test.dart (this session could
// not create new directories).
final _month = DateTime(2026, 5);

JobModel _job({
  required String id,
  required String invoice,
  required int day,
  JobStatus status = JobStatus.completed,
  JobPaymentStatus payment = JobPaymentStatus.unpaid,
}) {
  return JobModel(
    id: id,
    invoiceNumber: invoice,
    clientName: 'Client $id',
    companyName: 'Acme Coolers',
    date: DateTime(2026, 5, day),
    technicianName: 'Ali Raza',
    technicianPhone: '+923001234567',
    status: status,
    paymentStatus: payment,
    acUnits: const [AcUnit(type: AppConstants.unitTypeSplitAc, quantity: 2)],
    charges: const InvoiceCharges(
      acBracket: true,
      bracketCount: 1,
      bracketAmount: 50,
    ),
  );
}

List<Override> _overrides(
  Future<List<JobModel>> Function(JobQuery query) jobs,
) {
  return [
    jobRangeProvider.overrideWith((ref, query) => jobs(query)),
    techniciansProvider.overrideWith(
      (ref) => Stream.value(const <TechnicianProfile>[]),
    ),
    companiesProvider.overrideWith(
      (ref) => Stream.value(const <CompanyModel>[]),
    ),
  ];
}

void main() {
  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(MonthlyStatementScreen)))!;

  Widget buildScreen() =>
      MonthlyStatementScreen(args: MonthlyStatementArgs(month: _month));

  testWidgets('groups the month jobs by day with totals and exports', (
    tester,
  ) async {
    final jobs = [
      _job(id: 'j1', invoice: 'INV-1', day: 12),
      _job(id: 'j2', invoice: 'INV-2', day: 12, payment: JobPaymentStatus.paid),
      _job(id: 'j3', invoice: 'INV-3', day: 3, status: JobStatus.open),
    ];
    await pumpApp(
      tester,
      buildScreen(),
      overrides: _overrides((_) async => jobs),
      surfaceSize: const Size(600, 2200),
    );
    await tester.pumpAndSettle();
    final l10n = l10nOf(tester);

    expect(find.text(l10n.monthlyStatement), findsOneWidget);
    expect(find.text(l10n.totalJobs), findsOneWidget);
    expect(
      find.text(AppFormatters.date(DateTime(2026, 5, 12))),
      findsOneWidget,
    );
    expect(find.text(AppFormatters.date(DateTime(2026, 5, 3))), findsOneWidget);
    expect(find.text(l10n.reportsJobsCount(2)), findsOneWidget);
    expect(find.text(l10n.reportsJobsCount(1)), findsOneWidget);
    expect(find.text('INV-1'), findsOneWidget);
    expect(find.text('INV-3'), findsOneWidget);
    expect(find.text('Ali Raza'), findsNWidgets(3));
    expect(find.text(l10n.exportToPdf), findsOneWidget);
    expect(find.text(l10n.exportToExcel), findsOneWidget);
  });

  testWidgets('shows the empty state for a month without jobs', (tester) async {
    await pumpApp(
      tester,
      buildScreen(),
      overrides: _overrides((_) async => const <JobModel>[]),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10nOf(tester).noJobsForMonth), findsOneWidget);
    expect(find.text(l10nOf(tester).exportToPdf), findsNothing);
  });

  testWidgets('shows an error card with retry when loading fails', (
    tester,
  ) async {
    await pumpApp(
      tester,
      buildScreen(),
      overrides: _overrides((_) async => throw JobException.loadFailed()),
    );
    await tester.pumpAndSettle();
    final l10n = l10nOf(tester);

    expect(find.text(JobException.loadFailed().message('en')), findsOneWidget);
    expect(find.text(l10n.tryAgain), findsOneWidget);
  });

  testWidgets('tapping a job card pushes the job details route', (
    tester,
  ) async {
    await pumpApp(
      tester,
      buildScreen(),
      overrides: _overrides(
        (_) async => [_job(id: 'j1', invoice: 'INV-1', day: 12)],
      ),
      surfaceSize: const Size(600, 2200),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('INV-1'));
    await tester.tap(find.text('INV-1'));
    await tester.pumpAndSettle();

    expect(find.text('route:/jobs/j1'), findsOneWidget);
  });
}
