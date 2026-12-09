import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/features/settings/presentation/legal/legal_widgets.dart';
import 'package:ac_techs/features/settings/presentation/legal/privacy_policy_screen.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

void main() {
  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(PrivacyPolicyScreen)))!;

  testWidgets('renders header, every policy section and the contact email', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const PrivacyPolicyScreen(),
      surfaceSize: const Size(1000, 3600),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(find.text(l.privacyPolicy), findsOneWidget);
    expect(find.text(l.legalPrivacyLastUpdated), findsOneWidget);
    expect(find.text(l.legalPrivacyIntro), findsOneWidget);
    expect(find.text(l.legalPrivacyCollectTitle), findsOneWidget);
    expect(find.text(l.legalPrivacyStorageTitle), findsOneWidget);
    expect(find.text(l.legalPrivacyAccessTitle), findsOneWidget);
    expect(find.text(l.legalPrivacyNeverTitle), findsOneWidget);
    expect(find.text(l.legalPrivacyCrashTitle), findsOneWidget);
    expect(find.text(l.legalPrivacyRetentionTitle), findsOneWidget);
    expect(find.text(l.legalPrivacyRightsTitle), findsOneWidget);
    expect(find.text(l.legalPrivacyChildrenTitle), findsOneWidget);
    expect(find.text(l.legalPrivacyChangesTitle), findsOneWidget);
    expect(find.text(kLegalSupportEmail), findsOneWidget);
  });

  testWidgets('renders right-to-left in Urdu', (tester) async {
    await pumpApp(
      tester,
      const PrivacyPolicyScreen(),
      locale: const Locale('ur'),
      surfaceSize: const Size(1000, 3600),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(
      Directionality.of(tester.element(find.byType(PrivacyPolicyScreen))),
      TextDirection.rtl,
    );
    expect(find.text(l.legalPrivacyLastUpdated), findsOneWidget);
    expect(find.text(l.legalPrivacyCollectTitle), findsOneWidget);
  });
}
