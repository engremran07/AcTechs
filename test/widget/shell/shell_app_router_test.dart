// Intended location: test/widget/shell/app_router_test.dart (the shell/
// directory could not be created in this environment — move when possible,
// updating the helper import in shell_app_shell_test.dart).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/data/auth_repository.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/reports/presentation/monthly_statement_screen.dart';
import 'package:ac_techs/features/import/presentation/historical_import_screen.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart' show appLocalizationsDelegates;
import 'package:ac_techs/routing/app_router.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockUser extends Mock implements User {}

AuthRepository fakeAuthRepository({String? uid, bool emailVerified = true}) {
  final repository = _MockAuthRepository();
  final firestore = FakeFirebaseFirestore();
  User? user;
  if (uid != null) {
    final mockUser = _MockUser();
    when(() => mockUser.uid).thenReturn(uid);
    when(() => mockUser.email).thenReturn('owner@example.com');
    when(() => mockUser.emailVerified).thenReturn(emailVerified);
    user = mockUser;
  }
  when(() => repository.firestore).thenReturn(firestore);
  when(() => repository.currentUser).thenAnswer((_) => user);
  when(
    () => repository.authStateChanges,
  ).thenAnswer((_) => Stream<User?>.value(user));
  return repository;
}

List<Override> sessionOverrides({
  required String? uid,
  bool emailVerified = true,
  UserModel? user,
}) {
  return [
    authRepositoryProvider.overrideWithValue(
      fakeAuthRepository(uid: uid, emailVerified: emailVerified),
    ),
    authStateProvider.overrideWith((ref) => Stream<User?>.value(null)),
    ownerUidProvider.overrideWithValue(uid),
    emailVerifiedProvider.overrideWith((ref) => Stream.value(emailVerified)),
    currentUserProvider.overrideWith((ref) => Stream<UserModel?>.value(user)),
  ];
}

Future<ProviderContainer> pumpRouterApp(
  WidgetTester tester,
  List<Override> overrides, {
  bool showReleaseNotes = false,
  Locale? locale,
}) async {
  PackageInfo.setMockInitialValues(
    appName: 'AC Techs',
    packageName: 'com.actechs.pk',
    version: '2.11.0',
    buildNumber: '135',
    buildSignature: '',
  );
  if (!showReleaseNotes) {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.lastSeenVersionKey, '2.11.0+135');
  }
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  // Keep the router provider active: Riverpod 3 pauses unlistened providers,
  // which would freeze the auth refresh listeners (the app watches it).
  final keepAlive = container.listen(appRouterProvider, (_, _) {});
  addTearDown(keepAlive.close);
  final router = container.read(appRouterProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  // Fixed pumps instead of pumpAndSettle: the signed-out login screen runs
  // entry animations that must not stall the test.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return container;
}

String currentLocation(ProviderContainer container) {
  return container
      .read(appRouterProvider)
      .routerDelegate
      .currentConfiguration
      .uri
      .toString();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('signed-out session is redirected to /login', (tester) async {
    final container = await pumpRouterApp(tester, sessionOverrides(uid: null));

    expect(currentLocation(container), '/login');
  });

  testWidgets('unverified session is redirected to /verify-email', (
    tester,
  ) async {
    final container = await pumpRouterApp(
      tester,
      sessionOverrides(uid: 'owner-1', emailVerified: false),
    );

    expect(currentLocation(container), '/verify-email');
  });

  testWidgets('profile mid-wipe is redirected to /reset-data', (tester) async {
    final container = await pumpRouterApp(
      tester,
      sessionOverrides(
        uid: 'owner-1',
        user: const UserModel(uid: 'owner-1', deletionState: 'wiping'),
      ),
    );

    expect(currentLocation(container), '/reset-data');
  });

  testWidgets('redirects statement route without valid arguments', (
    tester,
  ) async {
    final container = await pumpRouterApp(
      tester,
      sessionOverrides(uid: 'owner-1'),
    );
    final router = container.read(appRouterProvider);

    for (final extra in [null, 'invalid']) {
      router.go('/statement', extra: extra);
      await tester.pumpAndSettle();
      expect(currentLocation(container), '/summary');
    }

    router.go(
      '/statement',
      extra: MonthlyStatementArgs(month: DateTime(2026, 12)),
    );
    await tester.pumpAndSettle();
    expect(currentLocation(container), '/statement');
  });

  testWidgets('verified session lands on /today', (tester) async {
    final container = await pumpRouterApp(
      tester,
      sessionOverrides(uid: 'owner-1'),
    );

    expect(currentLocation(container), '/today');
  });

  for (final todayOnly in [true, false]) {
    testWidgets('import links retain mode and maintenance type ($todayOnly)', (
      tester,
    ) async {
      final container = await pumpRouterApp(
        tester,
        sessionOverrides(uid: 'owner-1'),
      );
      final query = 'today=${todayOnly ? 1 : 0}&type=maintenance';
      container.read(appRouterProvider).go('/import?$query');
      await tester.pumpAndSettle();
      expect(currentLocation(container), '/invoices/import?$query');
      final wizard = tester.widget<HistoricalImportScreen>(
        find.byType(HistoricalImportScreen),
      );
      expect(wizard.todayOnly, todayOnly);
      expect(wizard.initialJobType, JobType.maintenance);
    });
  }

  group('resolveAuthRedirect', () {
    test('updates stay reachable before sign-in and during recovery', () {
      for (final loading in [true, false]) {
        for (final signedIn in [true, false]) {
          expect(
            resolveAuthRedirect(
              matchedLocation: '/update',
              isAuthLoading: loading,
              signedIn: signedIn,
              emailVerified: false,
              isWiping: true,
            ),
            isNull,
          );
        }
      }
    });

    test('keeps splash while auth is loading', () {
      expect(
        resolveAuthRedirect(
          matchedLocation: '/splash',
          isAuthLoading: true,
          signedIn: false,
          emailVerified: false,
          isWiping: false,
        ),
        isNull,
      );
      expect(
        resolveAuthRedirect(
          matchedLocation: '/today',
          isAuthLoading: true,
          signedIn: false,
          emailVerified: false,
          isWiping: false,
        ),
        '/splash',
      );
    });

    test('signed out can reach register and forgot-password', () {
      for (final location in ['/login', '/register', '/forgot-password']) {
        expect(
          resolveAuthRedirect(
            matchedLocation: location,
            isAuthLoading: false,
            signedIn: false,
            emailVerified: false,
            isWiping: false,
          ),
          isNull,
        );
      }
      expect(
        resolveAuthRedirect(
          matchedLocation: '/jobs',
          isAuthLoading: false,
          signedIn: false,
          emailVerified: false,
          isWiping: false,
        ),
        '/login',
      );
    });

    test('verified session leaves auth routes and keeps app routes', () {
      expect(
        resolveAuthRedirect(
          matchedLocation: '/login',
          isAuthLoading: false,
          signedIn: true,
          emailVerified: true,
          isWiping: false,
        ),
        '/today',
      );
      expect(
        resolveAuthRedirect(
          matchedLocation: '/jobs',
          isAuthLoading: false,
          signedIn: true,
          emailVerified: true,
          isWiping: false,
        ),
        isNull,
      );
    });

    test('unverified session is held on verify-email', () {
      expect(
        resolveAuthRedirect(
          matchedLocation: '/today',
          isAuthLoading: false,
          signedIn: true,
          emailVerified: false,
          isWiping: false,
        ),
        '/verify-email',
      );
      expect(
        resolveAuthRedirect(
          matchedLocation: '/verify-email',
          isAuthLoading: false,
          signedIn: true,
          emailVerified: false,
          isWiping: false,
        ),
        isNull,
      );
    });

    test('wiping session is held on reset-data', () {
      expect(
        resolveAuthRedirect(
          matchedLocation: '/money',
          isAuthLoading: false,
          signedIn: true,
          emailVerified: true,
          isWiping: true,
        ),
        '/reset-data',
      );
      expect(
        resolveAuthRedirect(
          matchedLocation: '/reset-data',
          isAuthLoading: false,
          signedIn: true,
          emailVerified: true,
          isWiping: true,
        ),
        isNull,
      );
    });
  });
}
