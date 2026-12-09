import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/presentation/forgot_password_screen.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/app_localizations_en.dart';

import '../../helpers/pump_app.dart';
import 'auth_screen_fakes.dart';

void main() {
  final l10n = AppLocalizationsEn();

  Future<FakeAuthRepository> pumpForgot(WidgetTester tester) async {
    final repository = FakeAuthRepository();
    await pumpApp(
      tester,
      const ForgotPasswordScreen(),
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      surfaceSize: const Size(600, 1200),
    );
    await tester.pump(const Duration(milliseconds: 600));
    return repository;
  }

  group('ForgotPasswordScreen', () {
    testWidgets('renders the email field and send action', (tester) async {
      await pumpForgot(tester);

      expect(find.text(l10n.authForgotTitle), findsOneWidget);
      expect(find.text(l10n.email), findsOneWidget);
      expect(find.text(l10n.authSendResetLink), findsOneWidget);
      expect(find.text(l10n.authBackToSignIn), findsOneWidget);
    });

    testWidgets('validates the email before sending', (tester) async {
      final repository = await pumpForgot(tester);

      await tester.tap(find.text(l10n.authSendResetLink));
      await tester.pump();
      expect(find.text(l10n.enterEmail), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'not-an-email');
      await tester.tap(find.text(l10n.authSendResetLink));
      await tester.pump();
      expect(find.text(l10n.enterValidEmail), findsOneWidget);
      expect(repository.resetEmails, isEmpty);
    });

    testWidgets('sends the reset link and confirms via AppFeedback', (
      tester,
    ) async {
      final repository = await pumpForgot(tester);

      await tester.enterText(find.byType(TextFormField), 'owner@actechs.pk');
      await tester.tap(find.text(l10n.authSendResetLink));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(repository.resetEmails, ['owner@actechs.pk']);
      expect(
        find.text(l10n.passwordResetSent('owner@actechs.pk')),
        findsAtLeastNWidgets(1),
      );
      expect(find.text(l10n.authResetSendAgain), findsOneWidget);
    });

    testWidgets('shows localized error snackbar on AppException', (
      tester,
    ) async {
      final repository = await pumpForgot(tester);
      repository.nextError = AuthException.resetFailed();

      await tester.enterText(find.byType(TextFormField), 'owner@actechs.pk');
      await tester.tap(find.text(l10n.authSendResetLink));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text(AuthException.resetFailed().message('en')),
        findsOneWidget,
      );
    });
  });
}
