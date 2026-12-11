import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/providers/app_build_provider.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/whats_new_dialog.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/settings/presentation/settings_screen.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/features/auth/data/auth_repository.dart';
import 'package:ac_techs/features/update/data/play_update_service.dart';
import 'package:ac_techs/features/update/providers/update_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/pump_app.dart';

// Intended location: test/widget/settings/settings_screen_test.dart; this
// session could not create the subfolder.

class _FakeAuthRepository extends Fake implements AuthRepository {}

const _branding = AppBrandingConfig(
  companyName: 'Polar AC',
  phoneNumber: '0501234567',
  logoBase64: '',
);

void main() {
  List<Override> overrides({
    Object? brandingError,
    Object? phoneCountryError,
    String defaultPhoneCountry = 'PK',
    Future<void> Function(String country)? saveDefaultPhoneCountry,
  }) {
    return [
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      appVersionLabelProvider.overrideWith((ref) async => '2.9.0+209'),
      appPackageInfoProvider.overrideWith(
        (ref) async => PackageInfo(
          appName: 'AC Techs',
          packageName: 'com.actechs.pk',
          version: '2.11.3',
          buildNumber: '137',
          buildSignature: '',
        ),
      ),
      updateInfoProvider.overrideWith(
        (ref) async => PlayUpdateInfo.unsupported,
      ),
      appBrandingProvider.overrideWith((ref) async {
        if (brandingError != null) throw brandingError;
        return _branding;
      }),
      defaultPhoneCountryProvider.overrideWith((ref) async {
        if (phoneCountryError != null) throw phoneCountryError;
        return defaultPhoneCountry;
      }),
      saveDefaultPhoneCountryProvider.overrideWithValue(
        saveDefaultPhoneCountry ?? (country) async {},
      ),
    ];
  }

  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!;

  testWidgets('keeps profile preferences out of Settings', (tester) async {
    await pumpApp(
      tester,
      const SettingsScreen(),
      overrides: overrides(),
      surfaceSize: const Size(900, 2000),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(find.text(l.appearance), findsNothing);
    expect(find.byKey(const ValueKey('profileThemeDropdown')), findsNothing);
    expect(find.text('Polar AC'), findsOneWidget);
    expect(find.text('2.9.0+209'), findsOneWidget);
    expect(find.text(l.dangerZone), findsOneWidget);
    expect(find.text(l.settingsResetDataTitle), findsOneWidget);
    expect(find.text(l.settingsDefaultPhoneCountry), findsOneWidget);
    expect(find.textContaining('+92'), findsOneWidget);
  });

  testWidgets('opens expanded release history from Settings', (tester) async {
    for (final locale in const [Locale('en'), Locale('ur'), Locale('ar')]) {
      await pumpApp(
        tester,
        const SettingsScreen(),
        locale: locale,
        overrides: overrides(),
        surfaceSize: const Size(900, 2000),
      );
      await tester.pumpAndSettle();
      final l = l10nOf(tester);

      await tester.tap(find.text(l.whatsNewHistory));
      await tester.pumpAndSettle();

      expect(find.byType(WhatsNewDialog), findsOneWidget);
      expect(find.text('v2.11.1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('opens the existing invoice design from Settings', (
    tester,
  ) async {
    for (final locale in const [Locale('en'), Locale('ur'), Locale('ar')]) {
      await pumpApp(
        tester,
        const SettingsScreen(),
        locale: locale,
        overrides: overrides(),
        surfaceSize: const Size(900, 2000),
      );
      await tester.pumpAndSettle();
      final l = l10nOf(tester);

      expect(find.text(l.billingSetupProfileTitle), findsOneWidget);
      await tester.tap(find.text(l.customerInvoiceDesign));
      await tester.pumpAndSettle();

      expect(find.text('route:/billing/setup'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('default phone country is localized and can be changed', (
    tester,
  ) async {
    String? savedCountry;
    for (final locale in const [Locale('en'), Locale('ur'), Locale('ar')]) {
      await pumpApp(
        tester,
        const SettingsScreen(),
        locale: locale,
        overrides: overrides(
          saveDefaultPhoneCountry: (country) async => savedCountry = country,
        ),
        surfaceSize: const Size(900, 2000),
      );
      await tester.pumpAndSettle();
      final l = l10nOf(tester);
      expect(find.text(l.settingsDefaultPhoneCountry), findsOneWidget);
      expect(
        find.text(l.settingsDefaultPhoneCountryDescription),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('settingsDefaultPhoneCountry')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'saudi');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saudi Arabia'));
      await tester.pumpAndSettle();
      expect(savedCountry, 'SA');
    }
  });

  testWidgets('shows an error card when branding fails to load', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SettingsScreen(),
      overrides: overrides(brandingError: NetworkException.syncFailed()),
      surfaceSize: const Size(900, 2000),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorCard), findsOneWidget);
  });

  testWidgets('shows a retryable error when the default country cannot load', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SettingsScreen(),
      overrides: overrides(phoneCountryError: NetworkException.syncFailed()),
      surfaceSize: const Size(900, 2000),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorCard), findsOneWidget);
    expect(
      find.text(NetworkException.syncFailed().message('en')),
      findsOneWidget,
    );
  });
}
