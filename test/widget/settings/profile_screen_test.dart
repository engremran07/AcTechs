import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/providers/app_build_provider.dart';
import 'package:ac_techs/core/providers/locale_provider.dart';
import 'package:ac_techs/core/providers/theme_provider.dart';
import 'package:ac_techs/core/widgets/whats_new_dialog.dart';
import 'package:ac_techs/features/auth/data/auth_repository.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/settings/presentation/profile_screen.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/pump_app.dart';

// Intended location: test/widget/settings/profile_screen_test.dart; this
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

class _FakeAuthRepository extends Fake implements AuthRepository {
  String? updatedName;
  String? resetEmail;
  AppException? error;

  @override
  User? get currentUser => null;

  @override
  Future<void> updateName(String name) async {
    if (error != null) throw error!;
    updatedName = name.trim();
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    if (error != null) throw error!;
    resetEmail = email;
  }
}

const _user = UserModel(uid: 'u1', name: 'Owner', email: 'owner@acme.com');

void main() {
  List<Override> overrides(
    _FakeAuthRepository repository, {
    _FakeThemeNotifier? theme,
    _FakeLocaleNotifier? locale,
  }) {
    return [
      authRepositoryProvider.overrideWithValue(repository),
      currentUserProvider.overrideWith((ref) => Stream.value(_user)),
      emailVerifiedProvider.overrideWith((ref) => Stream.value(true)),
      appThemeModeProvider.overrideWith(() => theme ?? _FakeThemeNotifier()),
      appLocaleProvider.overrideWith(() => locale ?? _FakeLocaleNotifier()),
    ];
  }

  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(ProfileScreen)))!;

  testWidgets('renders name, read-only email and verified badge', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const ProfileScreen(),
      overrides: overrides(_FakeAuthRepository()),
      surfaceSize: const Size(800, 1200),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(find.text(_user.name), findsOneWidget);
    expect(find.text(_user.email), findsOneWidget);
    expect(find.text(l.settingsProfileEmailVerified), findsOneWidget);
    expect(find.text(l.settingsProfileSendReset), findsOneWidget);
  });

  testWidgets('theme and language preferences are available in Profile', (
    tester,
  ) async {
    final theme = _FakeThemeNotifier();
    final locale = _FakeLocaleNotifier();
    await pumpApp(
      tester,
      const ProfileScreen(),
      overrides: overrides(_FakeAuthRepository(), theme: theme, locale: locale),
      surfaceSize: const Size(800, 1400),
    );
    await tester.pumpAndSettle();

    final l = l10nOf(tester);
    expect(find.text(l.appearance), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('profileThemeDropdown')),
    );
    await tester.tap(find.byKey(const ValueKey('profileThemeDropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.themeLight).last);
    await tester.pumpAndSettle();
    expect(theme.modes, [AppThemeMode.light]);

    await tester.ensureVisible(find.text(l.urdu));
    await tester.tap(find.text(l.urdu));
    await tester.pumpAndSettle();
    expect(locale.locales, ['ur']);
  });

  testWidgets('saving a new name calls the repository', (tester) async {
    final repository = _FakeAuthRepository();
    await pumpApp(
      tester,
      const ProfileScreen(),
      overrides: overrides(repository),
      surfaceSize: const Size(800, 1200),
    );
    await tester.pumpAndSettle();
    final l = l10nOf(tester);

    await tester.enterText(find.byType(TextFormField), 'New Owner');
    await tester.tap(find.text(l.save));
    await tester.pumpAndSettle();

    expect(repository.updatedName, 'New Owner');
    expect(find.text(l.profileUpdated), findsOneWidget);
  });

  testWidgets('an empty name is rejected before calling the repository', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    await pumpApp(
      tester,
      const ProfileScreen(),
      overrides: overrides(repository),
      surfaceSize: const Size(800, 1200),
    );
    await tester.pumpAndSettle();
    final l = l10nOf(tester);

    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.text(l.save));
    await tester.pumpAndSettle();

    expect(repository.updatedName, isNull);
    expect(find.text(l.nameRequired), findsOneWidget);
  });

  testWidgets('password reset button emails the owner address', (tester) async {
    final repository = _FakeAuthRepository();
    await pumpApp(
      tester,
      const ProfileScreen(),
      overrides: overrides(repository),
      surfaceSize: const Size(800, 1200),
    );
    await tester.pumpAndSettle();
    final l = l10nOf(tester);

    await tester.ensureVisible(find.text(l.settingsProfileSendReset));
    await tester.tap(find.text(l.settingsProfileSendReset));
    await tester.pumpAndSettle();

    expect(repository.resetEmail, _user.email);
    expect(find.text(l.passwordResetSent(_user.email)), findsOneWidget);
  });

  testWidgets('profile opens release history expanded', (tester) async {
    await pumpApp(
      tester,
      const ProfileScreen(),
      overrides: [
        ...overrides(_FakeAuthRepository()),
        appPackageInfoProvider.overrideWith(
          (ref) async => PackageInfo(
            appName: 'AC Techs',
            packageName: 'com.actechs.pk',
            version: '2.11.3',
            buildNumber: '137',
            buildSignature: '',
          ),
        ),
      ],
      surfaceSize: const Size(800, 1200),
    );
    await tester.pumpAndSettle();
    final l = l10nOf(tester);

    await tester.tap(find.text(l.whatsNewHistory));
    await tester.pumpAndSettle();

    expect(find.byType(WhatsNewDialog), findsOneWidget);
    expect(find.text('v2.11.1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
