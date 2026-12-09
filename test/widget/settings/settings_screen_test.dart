import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/providers/app_build_provider.dart';
import 'package:ac_techs/core/providers/locale_provider.dart';
import 'package:ac_techs/core/providers/theme_provider.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/settings/presentation/settings_screen.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/features/auth/data/auth_repository.dart';
import 'package:ac_techs/features/update/data/play_update_service.dart';
import 'package:ac_techs/features/update/providers/update_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

// Intended location: test/widget/settings/settings_screen_test.dart; this
// session could not create the subfolder.

class _FakeThemeNotifier extends ThemeModeNotifier {
  final List<AppThemeMode> modes = [];

  @override
  AppThemeMode build() => AppThemeMode.dark;

  @override
  Future<void> setMode(AppThemeMode mode) async {
    modes.add(mode);
    state = mode;
  }
}

class _FakeLocaleNotifier extends LocaleNotifier {
  final List<String> locales = [];

  @override
  String build() => 'en';

  @override
  Future<void> setLocale(String locale) async {
    locales.add(locale);
    state = locale;
  }
}

const _user = UserModel(uid: 'u1', name: 'Owner', email: 'owner@acme.com');

/// The screen falls back to the Auth account when the profile doc is blank;
/// these tests provide a full profile doc, so a null Auth user suffices.
class _FakeAuthRepository extends Fake implements AuthRepository {
  @override
  User? get currentUser => null;
}

const _branding = AppBrandingConfig(
  companyName: 'Polar AC',
  phoneNumber: '0501234567',
  logoBase64: '',
);

void main() {
  List<Override> overrides({
    required _FakeThemeNotifier theme,
    required _FakeLocaleNotifier locale,
    Object? brandingError,
  }) {
    return [
      authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      currentUserProvider.overrideWith((ref) => Stream.value(_user)),
      appThemeModeProvider.overrideWith(() => theme),
      appLocaleProvider.overrideWith(() => locale),
      appVersionLabelProvider.overrideWith((ref) async => '2.9.0+209'),
      updateInfoProvider.overrideWith(
        (ref) async => PlayUpdateInfo.unsupported,
      ),
      appBrandingProvider.overrideWith((ref) async {
        if (brandingError != null) throw brandingError;
        return _branding;
      }),
    ];
  }

  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(SettingsScreen)))!;

  testWidgets('renders account, appearance, branding, about and danger zone', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SettingsScreen(),
      overrides: overrides(
        theme: _FakeThemeNotifier(),
        locale: _FakeLocaleNotifier(),
      ),
      surfaceSize: const Size(900, 2000),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(find.text(_user.name), findsOneWidget);
    expect(find.text(_user.email), findsOneWidget);
    expect(find.text(l.appearance), findsOneWidget);
    expect(find.text('Polar AC'), findsOneWidget);
    expect(find.text('2.9.0+209'), findsOneWidget);
    expect(find.text(l.dangerZone), findsOneWidget);
    expect(find.text(l.settingsResetDataTitle), findsOneWidget);
  });

  testWidgets('theme and language selection call the providers', (
    tester,
  ) async {
    final theme = _FakeThemeNotifier();
    final locale = _FakeLocaleNotifier();
    await pumpApp(
      tester,
      const SettingsScreen(),
      overrides: overrides(theme: theme, locale: locale),
      surfaceSize: const Size(900, 2000),
    );
    await tester.pumpAndSettle();
    final l = l10nOf(tester);

    await tester.tap(find.byKey(const ValueKey('settingsThemeDropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.themeLight).last);
    await tester.pumpAndSettle();
    expect(theme.modes, [AppThemeMode.light]);

    await tester.tap(find.text(l.urdu));
    await tester.pumpAndSettle();
    expect(locale.locales, ['ur']);
  });

  testWidgets('shows an error card when branding fails to load', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SettingsScreen(),
      overrides: overrides(
        theme: _FakeThemeNotifier(),
        locale: _FakeLocaleNotifier(),
        brandingError: NetworkException.syncFailed(),
      ),
      surfaceSize: const Size(900, 2000),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorCard), findsOneWidget);
  });

  testWidgets('account row pushes the profile route', (tester) async {
    await pumpApp(
      tester,
      const SettingsScreen(),
      overrides: overrides(
        theme: _FakeThemeNotifier(),
        locale: _FakeLocaleNotifier(),
      ),
      surfaceSize: const Size(900, 2000),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(_user.email));
    await tester.pumpAndSettle();

    expect(find.text('route:/profile'), findsOneWidget);
  });
}
