import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/money/data/earning_repository.dart';
import 'package:ac_techs/features/money/data/expense_repository.dart';
import 'package:ac_techs/features/money/presentation/daily_in_out_screen.dart';
import 'package:ac_techs/features/money/providers/ledger_providers.dart';
import 'package:ac_techs/l10n/app_localizations_en.dart';
import 'package:ac_techs/l10n/app_localizations_ur.dart';

import '../../helpers/pump_app.dart';

class _FakeEarningRepository implements EarningRepository {
  final added = <EarningModel>[];
  final updated = <EarningModel>[];
  final archived = <String>[];
  final restored = <String>[];

  @override
  Future<String> add(EarningModel earning) async {
    added.add(earning);
    return 'e-new';
  }

  @override
  Future<void> update(EarningModel earning) async => updated.add(earning);

  @override
  Future<void> archive(String id) async => archived.add(id);

  @override
  Future<void> restore(String id) async => restored.add(id);

  @override
  Future<void> deletePermanently(String id) async {}

  @override
  Future<List<EarningModel>> fetchMonth(DateTime month, {int limit = 500}) =>
      Future.value(const <EarningModel>[]);

  @override
  Stream<List<EarningModel>> watchDay(DateTime day) =>
      Stream.value(const <EarningModel>[]);
}

class _FakeExpenseRepository implements ExpenseRepository {
  final added = <ExpenseModel>[];
  final archived = <String>[];

  @override
  Future<String> add(ExpenseModel expense) async {
    added.add(expense);
    return 'x-new';
  }

  @override
  Future<void> update(ExpenseModel expense) async {}

  @override
  Future<void> archive(String id) async => archived.add(id);

  @override
  Future<void> restore(String id) async {}

  @override
  Future<void> deletePermanently(String id) async {}

  @override
  Future<List<ExpenseModel>> fetchMonth(DateTime month, {int limit = 500}) =>
      Future.value(const <ExpenseModel>[]);

  @override
  Stream<List<ExpenseModel>> watchDay(DateTime day) =>
      Stream.value(const <ExpenseModel>[]);
}

void main() {
  final en = AppLocalizationsEn();
  final today = DateTime(2026, 5, 10);

  final earning = EarningModel(
    id: 'e1',
    category: 'Sold Scrap',
    amount: 120,
    note: 'copper coils',
    date: DateTime(2026, 5, 10, 9),
  );
  final expense = ExpenseModel(
    id: 'x1',
    category: 'Petrol',
    amount: 50,
    date: DateTime(2026, 5, 10, 8),
  );

  List<Override> overrides({
    List<EarningModel> earnings = const [],
    List<ExpenseModel> expenses = const [],
    Object? earningsError,
    _FakeEarningRepository? earningRepo,
    _FakeExpenseRepository? expenseRepo,
  }) {
    return [
      ledgerTodayProvider.overrideWith((ref) => today),
      dayEarningsProvider.overrideWith(
        (ref, day) => earningsError != null
            ? Stream<List<EarningModel>>.error(earningsError)
            : Stream.value(earnings),
      ),
      dayExpensesProvider.overrideWith((ref, day) => Stream.value(expenses)),
      earningRepositoryProvider.overrideWith(
        (ref) => earningRepo ?? _FakeEarningRepository(),
      ),
      expenseRepositoryProvider.overrideWith(
        (ref) => expenseRepo ?? _FakeExpenseRepository(),
      ),
    ];
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets('renders the day entries with running totals', (tester) async {
    await pumpApp(
      tester,
      const DailyInOutScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(earnings: [earning], expenses: [expense]),
    );
    await settle(tester);

    expect(find.text('Sold Scrap'), findsOneWidget);
    expect(find.text('copper coils'), findsOneWidget);
    expect(find.text('Petrol'), findsOneWidget);
    // Summary (Western digits): IN 120, OUT 50, net profit 70.
    expect(find.text('SAR 120'), findsOneWidget);
    expect(find.text('SAR 50'), findsOneWidget);
    expect(find.text('SAR 70'), findsOneWidget);
    expect(find.text(en.profit), findsOneWidget);
    // Signed tile amounts.
    expect(find.text('+ SAR 120'), findsOneWidget);
    expect(find.text('- SAR 50'), findsOneWidget);
  });

  testWidgets('shows the empty state when the day has no entries', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const DailyInOutScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(),
    );
    await settle(tester);

    expect(find.text(en.noEntriesToday), findsOneWidget);
    expect(find.text(en.addFirstEntry), findsOneWidget);
  });

  testWidgets('adding an earning writes through the repository', (
    tester,
  ) async {
    final repo = _FakeEarningRepository();
    await pumpApp(
      tester,
      const DailyInOutScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(earningRepo: repo),
    );
    await settle(tester);

    await tester.tap(find.text(en.addEarning));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '75');
    await tester.tap(find.text(en.save));
    await tester.pumpAndSettle();

    expect(repo.added, hasLength(1));
    expect(repo.added.single.amount, 75);
    expect(repo.added.single.category, AppConstants.earningCategories.first);
    expect(find.text(en.entriesSaved), findsOneWidget);

    // Let the snackbar expire.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('shows a localized error card when a stream fails', (
    tester,
  ) async {
    final failure = EarningException.saveFailed();
    await pumpApp(
      tester,
      const DailyInOutScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(earningsError: failure),
    );
    await settle(tester);

    expect(find.byType(ErrorCard), findsOneWidget);
    expect(find.text(failure.message('en')), findsOneWidget);
  });

  testWidgets('app bar actions push the installs and summary routes', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const DailyInOutScreen(),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(),
    );
    await settle(tester);

    await tester.tap(find.byTooltip(en.acInstallations));
    await tester.pumpAndSettle();
    expect(find.text('route:/installs'), findsOneWidget);
  });

  testWidgets('mirrors to RTL with Urdu text', (tester) async {
    final ur = AppLocalizationsUr();
    await pumpApp(
      tester,
      const DailyInOutScreen(),
      locale: const Locale('ur'),
      surfaceSize: const Size(600, 1600),
      overrides: overrides(),
    );
    await settle(tester);

    expect(find.text(ur.inOut), findsOneWidget);
    final context = tester.element(find.byType(DailyInOutScreen));
    expect(Directionality.of(context), TextDirection.rtl);
  });
}
