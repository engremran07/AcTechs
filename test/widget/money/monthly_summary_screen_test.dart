import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/money/presentation/monthly_summary_screen.dart';
import 'package:ac_techs/features/money/providers/ledger_providers.dart';
import 'package:ac_techs/l10n/app_localizations_en.dart';

import '../../helpers/pump_app.dart';

void main() {
  final en = AppLocalizationsEn();
  final today = DateTime(2026, 5, 10);

  final earning = EarningModel(
    id: 'e1',
    category: 'Sold Scrap',
    amount: 100,
    date: DateTime(2026, 5, 4),
  );
  final workExpense = ExpenseModel(
    id: 'x1',
    category: 'Petrol',
    amount: 25,
    date: DateTime(2026, 5, 5),
  );
  final homeExpense = ExpenseModel(
    id: 'x2',
    category: 'Meat',
    amount: 10,
    expenseType: 'home',
    date: DateTime(2026, 5, 6),
  );
  final install = AcInstallModel(
    id: 'i1',
    splitTotal: 4,
    splitShare: 2,
    date: DateTime(2026, 5, 7),
  );

  List<Override> overrides({
    List<EarningModel> earnings = const [],
    List<ExpenseModel> expenses = const [],
    List<AcInstallModel> installs = const [],
    Object? earningsError,
  }) {
    return [
      ledgerTodayProvider.overrideWith((ref) => today),
      monthEarningsProvider.overrideWith(
        (ref, month) => earningsError != null
            ? Future<List<EarningModel>>.error(earningsError)
            : Future.value(earnings),
      ),
      monthExpensesProvider.overrideWith(
        (ref, month) => Future.value(expenses),
      ),
      monthInstallsProvider.overrideWith(
        (ref, month) => Future.value(installs),
      ),
    ];
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets('renders month totals, breakdowns and installs by type', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const MonthlySummaryScreen(),
      surfaceSize: const Size(700, 2000),
      overrides: overrides(
        earnings: [earning],
        expenses: [workExpense, homeExpense],
        installs: [install],
      ),
    );
    await settle(tester);

    expect(
      find.text(AppFormatters.monthLabel(en, DateTime(2026, 5))),
      findsOneWidget,
    );
    expect(find.text(en.earningsIn), findsOneWidget);
    expect(find.text(en.expensesOut), findsOneWidget);
    expect(find.text(en.netProfit), findsWidgets);
    // Western-digit totals: in 100, out 35 (25 work + 10 home), net 65.
    expect(find.text('SAR 100'), findsWidgets);
    expect(find.text('SAR 35'), findsWidgets);
    expect(find.text('SAR 65'), findsOneWidget);
    expect(find.text(en.earningsBreakdown), findsOneWidget);
    expect(find.text(en.expensesBreakdown), findsOneWidget);
    expect(find.text(en.installationsByType), findsOneWidget);
    expect(find.text('2/4'), findsOneWidget);
  });

  testWidgets('shows the empty state for a month without data', (tester) async {
    await pumpApp(
      tester,
      const MonthlySummaryScreen(),
      surfaceSize: const Size(700, 1600),
      overrides: overrides(),
    );
    await settle(tester);

    expect(find.text(en.noDataForPeriod), findsOneWidget);
    expect(find.text(en.earningsBreakdown), findsNothing);
    expect(find.text(en.expensesBreakdown), findsNothing);
  });

  testWidgets('shows a localized error card with retry on failure', (
    tester,
  ) async {
    final failure = EarningException.saveFailed();
    await pumpApp(
      tester,
      const MonthlySummaryScreen(),
      surfaceSize: const Size(700, 1600),
      overrides: overrides(earningsError: failure),
    );
    await settle(tester);

    expect(find.byType(ErrorCard), findsOneWidget);
    expect(find.text(failure.message('en')), findsOneWidget);
    expect(find.text(en.tryAgain), findsOneWidget);
  });

  testWidgets('month navigator steps back to the previous month', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const MonthlySummaryScreen(),
      surfaceSize: const Size(700, 1600),
      overrides: overrides(),
    );
    await settle(tester);

    await tester.tap(find.byTooltip(en.previousMonth));
    await settle(tester);

    expect(
      find.text(AppFormatters.monthLabel(en, DateTime(2026, 4))),
      findsOneWidget,
    );
  });
}
