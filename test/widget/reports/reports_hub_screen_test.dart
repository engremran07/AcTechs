import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/features/reports/presentation/reports_hub_screen.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

// Behaviour tests for the solo-model reports hub. Intended home:
// test/widget/reports/reports_hub_screen_test.dart (this session could not
// create new directories); content supersedes the deleted pre-pivot test.
void main() {
  final overrides = <Override>[
    techniciansProvider.overrideWith(
      (ref) => Stream.value(const <TechnicianProfile>[]),
    ),
    companiesProvider.overrideWith(
      (ref) => Stream.value(const <CompanyModel>[]),
    ),
  ];

  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(ReportsHubScreen)))!;

  testWidgets('renders the report index cards', (tester) async {
    await pumpApp(tester, const ReportsHubScreen(), overrides: overrides);
    await tester.pumpAndSettle();

    final l10n = l10nOf(tester);
    expect(find.text(l10n.reports), findsOneWidget);
    expect(find.text(l10n.reportsSubtitle), findsOneWidget);
    expect(find.text(l10n.monthlyStatement), findsOneWidget);
    expect(find.text(l10n.monthlySummary), findsOneWidget);
    expect(find.text(l10n.reportsPaymentsTitle), findsOneWidget);
  });

  testWidgets('payments card pushes the payments route', (tester) async {
    await pumpApp(tester, const ReportsHubScreen(), overrides: overrides);
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10nOf(tester).reportsPaymentsTitle));
    await tester.pumpAndSettle();

    expect(find.text('route:/payments'), findsOneWidget);
  });

  testWidgets('monthly summary card pushes the summary route', (tester) async {
    await pumpApp(tester, const ReportsHubScreen(), overrides: overrides);
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10nOf(tester).monthlySummary));
    await tester.pumpAndSettle();

    expect(find.text('route:/summary'), findsOneWidget);
  });

  testWidgets(
    'statement card opens the scope sheet and pushes the statement route',
    (tester) async {
      await pumpApp(tester, const ReportsHubScreen(), overrides: overrides);
      await tester.pumpAndSettle();
      final l10n = l10nOf(tester);

      await tester.tap(find.text(l10n.monthlyStatement));
      await tester.pumpAndSettle();

      expect(find.text(l10n.reportsScopeHint), findsOneWidget);
      expect(find.text(l10n.selectMonth), findsOneWidget);

      await tester.tap(find.text(l10n.viewMonthlyStatement));
      await tester.pumpAndSettle();

      expect(find.text('route:/statement'), findsOneWidget);
    },
  );
}
