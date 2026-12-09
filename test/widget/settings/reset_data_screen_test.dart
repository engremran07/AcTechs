import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/settings/data/account_wipe_service.dart';
import 'package:ac_techs/features/settings/presentation/reset_data_screen.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

// Intended location: test/widget/settings/reset_data_screen_test.dart; this
// session could not create the subfolder.

class _FakeWipeService extends Fake implements AccountWipeService {
  String? lastPassword;
  bool resumed = false;
  AppException? error;

  @override
  Future<void> resetData({
    required String password,
    WipeProgressCallback? onProgress,
  }) async {
    lastPassword = password;
    if (error != null) throw error!;
    onProgress?.call(
      const WipeProgress(collection: 'jobs', deleted: 3, done: true),
    );
  }

  @override
  Future<void> resumeIfNeeded({WipeProgressCallback? onProgress}) async {
    resumed = true;
  }
}

class _FakeSignInNotifier extends SignInNotifier {
  int signOutCalls = 0;

  @override
  FutureOr<void> build() {}

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}

const _user = UserModel(uid: 'u1', name: 'Owner', email: 'owner@acme.com');

const _wipingUser = UserModel(
  uid: 'u1',
  name: 'Owner',
  email: 'owner@acme.com',
  deletionState: 'wiping',
);

void main() {
  List<Override> overrides({
    required _FakeWipeService service,
    required _FakeSignInNotifier signIn,
    UserModel user = _user,
  }) {
    return [
      currentUserProvider.overrideWith((ref) => Stream.value(user)),
      accountWipeServiceProvider.overrideWithValue(service),
      signInProvider.overrideWith(() => signIn),
    ];
  }

  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(ResetDataScreen)))!;

  Finder submitButton() => find.byKey(const ValueKey('resetSubmitButton'));

  Future<void> pumpScreen(
    WidgetTester tester, {
    required _FakeWipeService service,
    required _FakeSignInNotifier signIn,
    UserModel user = _user,
  }) async {
    await pumpApp(
      tester,
      const ResetDataScreen(),
      overrides: overrides(service: service, signIn: signIn, user: user),
      surfaceSize: const Size(900, 2400),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('erase stays disabled until DELETE and a password are typed', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      service: _FakeWipeService(),
      signIn: _FakeSignInNotifier(),
    );

    final l = l10nOf(tester);
    expect(find.text(l.settingsResetDataWarningTitle), findsOneWidget);
    expect(find.text(l.settingsWipeCollectionJobs), findsOneWidget);
    expect(tester.widget<FilledButton>(submitButton()).onPressed, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('resetPasswordField')),
      'hunter2',
    );
    await tester.pump();
    expect(tester.widget<FilledButton>(submitButton()).onPressed, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('resetConfirmField')),
      'delete',
    );
    await tester.pump();
    expect(tester.widget<FilledButton>(submitButton()).onPressed, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('resetConfirmField')),
      ResetDataScreen.confirmWord,
    );
    await tester.pump();
    expect(tester.widget<FilledButton>(submitButton()).onPressed, isNotNull);
  });

  testWidgets('a confirmed erase wipes the data and signs out', (tester) async {
    final service = _FakeWipeService();
    final signIn = _FakeSignInNotifier();
    await pumpScreen(tester, service: service, signIn: signIn);
    final l = l10nOf(tester);

    await tester.enterText(
      find.byKey(const ValueKey('resetConfirmField')),
      ResetDataScreen.confirmWord,
    );
    await tester.enterText(
      find.byKey(const ValueKey('resetPasswordField')),
      'hunter2',
    );
    await tester.pump();
    await tester.ensureVisible(submitButton());
    await tester.tap(submitButton());
    await tester.pumpAndSettle();

    expect(service.lastPassword, 'hunter2');
    expect(signIn.signOutCalls, 1);
    expect(find.textContaining(l.settingsWipeDone), findsOneWidget);
  });

  testWidgets('a wipe failure shows the localized error and keeps session', (
    tester,
  ) async {
    final service = _FakeWipeService()
      ..error = AccountWipeException.wrongPassword();
    final signIn = _FakeSignInNotifier();
    await pumpScreen(tester, service: service, signIn: signIn);

    await tester.enterText(
      find.byKey(const ValueKey('resetConfirmField')),
      ResetDataScreen.confirmWord,
    );
    await tester.enterText(
      find.byKey(const ValueKey('resetPasswordField')),
      'wrong',
    );
    await tester.pump();
    await tester.ensureVisible(submitButton());
    await tester.tap(submitButton());
    await tester.pumpAndSettle();

    expect(signIn.signOutCalls, 0);
    expect(
      find.text(AccountWipeException.wrongPassword().message('en')),
      findsOneWidget,
    );
  });

  testWidgets('an interrupted wipe offers to resume', (tester) async {
    final service = _FakeWipeService();
    final signIn = _FakeSignInNotifier();
    await pumpScreen(
      tester,
      service: service,
      signIn: signIn,
      user: _wipingUser,
    );
    final l = l10nOf(tester);

    expect(find.text(l.settingsResetDataResumeOffer), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('resetResumeButton')));
    await tester.tap(find.byKey(const ValueKey('resetResumeButton')));
    await tester.pumpAndSettle();

    expect(service.resumed, isTrue);
    expect(signIn.signOutCalls, 1);
  });
}
