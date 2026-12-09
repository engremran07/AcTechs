import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/presentation/verify_email_screen.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/app_localizations_en.dart';

import '../../helpers/pump_app.dart';
import 'auth_screen_fakes.dart';

void main() {
  final l10n = AppLocalizationsEn();

  Future<FakeAuthRepository> pumpVerify(WidgetTester tester) async {
    final repository = FakeAuthRepository();
    await pumpApp(
      tester,
      const VerifyEmailScreen(),
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      surfaceSize: const Size(600, 1200),
    );
    await tester.pump(const Duration(milliseconds: 600));
    return repository;
  }

  group('VerifyEmailScreen', () {
    testWidgets('renders the account email and both actions', (tester) async {
      await pumpVerify(tester);

      expect(find.text(l10n.authVerifyTitle), findsOneWidget);
      expect(find.textContaining('owner@actechs.pk'), findsOneWidget);
      expect(find.text(l10n.authVerifiedButton), findsOneWidget);
      expect(find.text(l10n.authResendVerification), findsOneWidget);
      expect(find.text(l10n.authUseDifferentAccount), findsOneWidget);
    });

    testWidgets('warns when the email is still unverified', (tester) async {
      final repository = await pumpVerify(tester);
      repository.verifiedResult = false;

      await tester.tap(find.text(l10n.authVerifiedButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(l10n.authNotVerifiedYet), findsOneWidget);
      expect(repository.ensureProfileCount, 0);
    });

    testWidgets('creates the profile and enters the app once verified', (
      tester,
    ) async {
      final repository = await pumpVerify(tester);
      repository.verifiedResult = true;

      await tester.tap(find.text(l10n.authVerifiedButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(repository.ensureProfileCount, 1);
      expect(find.text('route:/today'), findsOneWidget);
    });

    testWidgets('resend sends the email, confirms and starts the cooldown', (
      tester,
    ) async {
      final repository = await pumpVerify(tester);

      await tester.tap(find.text(l10n.authResendVerification));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(repository.resendCount, 1);
      expect(
        find.text(l10n.authVerificationSent('owner@actechs.pk')),
        findsOneWidget,
      );
      expect(find.text(l10n.authResendIn(60)), findsOneWidget);
    });

    testWidgets('shows localized error snackbar when resend fails', (
      tester,
    ) async {
      final repository = await pumpVerify(tester);
      repository.nextError = AuthException.verificationSendFailed();

      await tester.tap(find.text(l10n.authResendVerification));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text(AuthException.verificationSendFailed().message('en')),
        findsOneWidget,
      );
    });
  });
}
