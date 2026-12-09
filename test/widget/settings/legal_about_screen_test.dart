import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/providers/app_build_provider.dart';
import 'package:ac_techs/features/settings/presentation/legal/about_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/legal_widgets.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

void main() {
  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(AboutScreen)))!;

  testWidgets('renders identity card, provider line, version and sections', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AboutScreen(),
      overrides: [
        appVersionLabelProvider.overrideWith((ref) async => '3.2.0+77'),
      ],
      surfaceSize: const Size(900, 2400),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(find.text(l.appName), findsOneWidget);
    expect(find.text(l.legalAboutProvidedBy), findsOneWidget);
    expect(find.textContaining('3.2.0+77'), findsOneWidget);
    expect(find.text(l.legalAboutWhatTitle), findsOneWidget);
    expect(find.text(l.contactLabel), findsOneWidget);
    expect(find.text(kLegalSupportEmail), findsOneWidget);
    expect(find.text(l.legalAboutLegalSection), findsOneWidget);
    expect(find.text(l.privacyPolicy), findsOneWidget);
    expect(find.text(l.legalDeletionTitle), findsOneWidget);
    expect(find.text(l.legalAboutCopyright), findsOneWidget);
  });

  testWidgets('omits the version line when the build info fails', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const AboutScreen(),
      overrides: [
        appVersionLabelProvider.overrideWith((ref) async {
          throw StateError('boom');
        }),
      ],
      surfaceSize: const Size(900, 2400),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(find.text(l.appName), findsOneWidget);
    expect(find.byKey(const ValueKey('aboutVersionLabel')), findsNothing);
  });

  testWidgets('privacy policy link pushes /privacy-policy', (tester) async {
    await pumpApp(
      tester,
      const AboutScreen(),
      overrides: [
        appVersionLabelProvider.overrideWith((ref) async => '3.2.0+77'),
      ],
      surfaceSize: const Size(900, 2400),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('aboutPrivacyPolicyTile')),
    );
    await tester.tap(find.byKey(const ValueKey('aboutPrivacyPolicyTile')));
    await tester.pumpAndSettle();

    expect(find.text('route:/privacy-policy'), findsOneWidget);
  });

  testWidgets('account deletion link pushes /account-deletion', (tester) async {
    await pumpApp(
      tester,
      const AboutScreen(),
      overrides: [
        appVersionLabelProvider.overrideWith((ref) async => '3.2.0+77'),
      ],
      surfaceSize: const Size(900, 2400),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('aboutAccountDeletionTile')),
    );
    await tester.tap(find.byKey(const ValueKey('aboutAccountDeletionTile')));
    await tester.pumpAndSettle();

    expect(find.text('route:/account-deletion'), findsOneWidget);
  });

  testWidgets('renders right-to-left in Urdu', (tester) async {
    await pumpApp(
      tester,
      const AboutScreen(),
      overrides: [
        appVersionLabelProvider.overrideWith((ref) async => '3.2.0+77'),
      ],
      locale: const Locale('ur'),
      surfaceSize: const Size(900, 2400),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(
      Directionality.of(tester.element(find.byType(AboutScreen))),
      TextDirection.rtl,
    );
    expect(find.text(l.legalAboutProvidedBy), findsOneWidget);
    expect(find.text(l.legalAboutCopyright), findsOneWidget);
  });
}
