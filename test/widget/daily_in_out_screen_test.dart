import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/expenses/providers/expense_providers.dart';
import 'package:ac_techs/features/expenses/presentation/daily_in_out_screen.dart';
import 'package:ac_techs/features/settings/providers/approval_config_provider.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

void main() {
  const technician = UserModel(
    uid: 'tech-1',
    name: 'Tech One',
    email: 'tech@example.com',
  );

  Future<void> pumpScreen(WidgetTester tester, {DateTime? selectedDate}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith((ref) => Stream.value(technician)),
          techEarningsProvider.overrideWith(
            (ref) => Stream.value(const <EarningModel>[]),
          ),
          techExpensesProvider.overrideWith(
            (ref) => Stream.value(const <ExpenseModel>[]),
          ),
          todaysEarningsProvider.overrideWithValue(
            const AsyncData(<EarningModel>[]),
          ),
          todaysExpensesProvider.overrideWithValue(
            const AsyncData(<ExpenseModel>[]),
          ),
          approvalConfigProvider.overrideWith(
            (ref) => Stream.value(ApprovalConfig.defaults()),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('ur'), Locale('ar')],
          home: DailyInOutScreen(selectedDate: selectedDate),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders empty today form and switches between IN and OUT', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.byType(TextFormField), findsWidgets);
    final outIcon = find.byIcon(Icons.arrow_upward_rounded);
    expect(outIcon, findsWidgets);
    await tester.tap(outIcon.last);
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsWidgets);
  });

  testWidgets('historical mode hides the add-entry form', (tester) async {
    await pumpScreen(tester, selectedDate: DateTime(2026, 1, 15));

    expect(find.byType(TextFormField), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
