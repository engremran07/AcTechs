import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/features/settings/presentation/legal/account_deletion_info_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/legal_widgets.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

void main() {
  AppLocalizations l10nOf(WidgetTester tester) => AppLocalizations.of(
    tester.element(find.byType(AccountDeletionInfoScreen)),
  )!;

  testWidgets('renders intro, deletion sections and the support email', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AccountDeletionInfoScreen(),
      surfaceSize: const Size(1000, 2800),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(find.text(l.legalDeletionTitle), findsOneWidget);
    expect(find.text(l.legalDeletionIntro), findsOneWidget);
    expect(find.text(l.legalDeletionRemovesTitle), findsOneWidget);
    expect(find.text(l.legalDeletionPermanentTitle), findsOneWidget);
    expect(find.text(l.legalDeletionStepsTitle), findsOneWidget);
    expect(find.text(l.legalDeletionNoAccessTitle), findsOneWidget);
    expect(find.text(kLegalSupportEmail), findsOneWidget);
  });

  testWidgets('reset data button pushes /reset-data', (tester) async {
    await pumpApp(
      tester,
      const AccountDeletionInfoScreen(),
      surfaceSize: const Size(1000, 2800),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('legalDeletionResetButton')),
    );
    await tester.tap(find.byKey(const ValueKey('legalDeletionResetButton')));
    await tester.pumpAndSettle();

    expect(find.text('route:/reset-data'), findsOneWidget);
  });

  testWidgets('renders right-to-left in Urdu', (tester) async {
    await pumpApp(
      tester,
      const AccountDeletionInfoScreen(),
      locale: const Locale('ur'),
      surfaceSize: const Size(1000, 2800),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(
      Directionality.of(tester.element(find.byType(AccountDeletionInfoScreen))),
      TextDirection.rtl,
    );
    expect(find.text(l.legalDeletionStepsTitle), findsOneWidget);
    expect(find.text(l.legalDeletionButton), findsOneWidget);
  });
}
