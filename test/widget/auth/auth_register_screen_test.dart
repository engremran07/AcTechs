import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/presentation/register_screen.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/app_localizations_en.dart';

import '../../helpers/pump_app.dart';
import 'auth_screen_fakes.dart';

void main() {
  final l10n = AppLocalizationsEn();

  Future<FakeAuthRepository> pumpRegister(WidgetTester tester) async {
    final repository = FakeAuthRepository();
    await pumpApp(
      tester,
      const RegisterScreen(),
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      surfaceSize: const Size(600, 1400),
    );
    await tester.pump(const Duration(milliseconds: 600));
    return repository;
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String confirm = 'secret1',
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'Owner');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'owner@actechs.pk',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'secret1');
    await tester.enterText(find.byType(TextFormField).at(3), confirm);
  }

  group('RegisterScreen', () {
    testWidgets('renders all fields and the create-account action', (
      tester,
    ) async {
      await pumpRegister(tester);

      expect(find.text(l10n.authRegisterTitle), findsOneWidget);
      expect(find.text(l10n.name), findsOneWidget);
      expect(find.text(l10n.email), findsOneWidget);
      expect(find.text(l10n.password), findsOneWidget);
      expect(find.text(l10n.confirmPassword), findsOneWidget);
      expect(find.text(l10n.authCreateAccount), findsOneWidget);
      expect(find.text(l10n.authTermsNote), findsOneWidget);
    });

    testWidgets('validates empty, short and mismatched input', (tester) async {
      final repository = await pumpRegister(tester);

      await tester.tap(find.text(l10n.authCreateAccount));
      await tester.pump();
      expect(find.text(l10n.nameRequired), findsOneWidget);
      expect(find.text(l10n.enterEmail), findsOneWidget);
      expect(find.text(l10n.enterPassword), findsOneWidget);
      expect(find.text(l10n.authConfirmPasswordRequired), findsOneWidget);

      await fillForm(tester, confirm: 'different');
      await tester.tap(find.text(l10n.authCreateAccount));
      await tester.pump();
      expect(find.text(l10n.passwordsDoNotMatch), findsOneWidget);
      expect(repository.registerCalls, isEmpty);
    });

    testWidgets('valid submit registers and moves to verify-email', (
      tester,
    ) async {
      final repository = await pumpRegister(tester);

      await fillForm(tester);
      await tester.tap(find.text(l10n.authCreateAccount));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(repository.registerCalls, hasLength(1));
      expect(repository.registerCalls.single.name, 'Owner');
      expect(repository.registerCalls.single.email, 'owner@actechs.pk');
      expect(find.text('route:/verify-email'), findsOneWidget);
    });

    testWidgets('shows localized error snackbar on AppException', (
      tester,
    ) async {
      final repository = await pumpRegister(tester);
      repository.nextError = AuthException.emailAlreadyInUse();

      await fillForm(tester);
      await tester.tap(find.text(l10n.authCreateAccount));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text(AuthException.emailAlreadyInUse().message('en')),
        findsOneWidget,
      );
    });
  });
}
