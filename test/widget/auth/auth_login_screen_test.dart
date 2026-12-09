import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/presentation/login_screen.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/app_localizations_en.dart';

import '../../helpers/pump_app.dart';
import 'auth_screen_fakes.dart';

void main() {
  final l10n = AppLocalizationsEn();

  Future<FakeAuthRepository> pumpLogin(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = FakeAuthRepository();
    await pumpApp(
      tester,
      const LoginScreen(),
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      surfaceSize: const Size(600, 1200),
    );
    await tester.pump(const Duration(milliseconds: 600));
    return repository;
  }

  group('LoginScreen', () {
    testWidgets('renders email, password and sign-in action', (tester) async {
      await pumpLogin(tester);

      expect(find.text(l10n.email), findsOneWidget);
      expect(find.text(l10n.password), findsOneWidget);
      expect(find.text(l10n.signIn), findsOneWidget);
      expect(find.text(l10n.authForgotPasswordLink), findsOneWidget);
      expect(find.text(l10n.authCreateAccount), findsOneWidget);
    });

    testWidgets('shows validation errors on empty submit', (tester) async {
      final repository = await pumpLogin(tester);

      await tester.tap(find.text(l10n.signIn));
      await tester.pump();

      expect(find.text(l10n.enterEmail), findsOneWidget);
      expect(find.text(l10n.enterPassword), findsOneWidget);
      expect(repository.signInCalls, isEmpty);
    });

    testWidgets('submits trimmed credentials to the repository', (
      tester,
    ) async {
      final repository = await pumpLogin(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        ' owner@actechs.pk ',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
      await tester.tap(find.text(l10n.signIn));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(repository.signInCalls, hasLength(1));
      expect(repository.signInCalls.single.email, 'owner@actechs.pk');
      expect(repository.signInCalls.single.password, 'secret1');
    });

    testWidgets('shows localized error snackbar on AppException', (
      tester,
    ) async {
      final repository = await pumpLogin(tester);
      repository.nextError = AuthException.wrongCredentials();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'owner@actechs.pk',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'badpass');
      await tester.tap(find.text(l10n.signIn));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text(AuthException.wrongCredentials().message('en')),
        findsOneWidget,
      );
    });

    testWidgets('create account link navigates to /register', (tester) async {
      await pumpLogin(tester);

      await tester.tap(find.text(l10n.authCreateAccount));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('route:/register'), findsOneWidget);
    });
  });
}
