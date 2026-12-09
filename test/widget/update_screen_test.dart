import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:ac_techs/core/providers/app_build_provider.dart';
import 'package:ac_techs/core/widgets/whats_new_dialog.dart';
import 'package:ac_techs/features/update/data/play_update_service.dart';
import 'package:ac_techs/features/update/presentation/update_banner.dart';
import 'package:ac_techs/features/update/presentation/update_screen.dart';
import 'package:ac_techs/features/update/providers/update_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart' show appLocalizationsDelegates;

import '../unit/update/fake_play_update_gateway.dart';

Widget _app(
  Widget home,
  FakePlayUpdateGateway gateway, {
  bool supported = true,
  Locale locale = const Locale('en'),
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(body: home),
      ),
      GoRoute(
        path: '/update',
        builder: (_, _) => const Scaffold(body: Text('update route')),
      ),
    ],
  );
  return ProviderScope(
    // Errored providers must stay errored for deterministic assertions.
    retry: (retryCount, error) => null,
    overrides: [
      playUpdateServiceProvider.overrideWithValue(
        PlayUpdateService(
          gateway: gateway,
          isSupported: () => supported,
          isPlayInstall: () async => true,
        ),
      ),
      appPackageInfoProvider.overrideWith(
        (ref) async => PackageInfo(
          appName: 'AC Techs',
          packageName: 'com.actechs.pk',
          version: '2.9.0',
          buildNumber: '133',
        ),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

Future<void> _pumpScreen(
  WidgetTester tester,
  FakePlayUpdateGateway gateway, {
  bool supported = true,
}) async {
  await tester.pumpWidget(
    _app(const UpdateScreen(), gateway, supported: supported),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  group('UpdateScreen', () {
    testWidgets('shows the installed version and a loading state', (
      tester,
    ) async {
      final gateway = FakePlayUpdateGateway()
        ..checkCompleter = Completer<AppUpdateInfo>();
      await _pumpScreen(tester, gateway);

      expect(find.text('2.9.0 (133)'), findsOneWidget);
      expect(find.text('Checking for updates…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('unsupported platform explains itself', (tester) async {
      final gateway = FakePlayUpdateGateway();
      await _pumpScreen(tester, gateway, supported: false);

      expect(find.textContaining('Google Play'), findsOneWidget);
      expect(find.text('Update now'), findsNothing);
      expect(gateway.calls, isEmpty);
    });

    testWidgets('up to date offers a re-check', (tester) async {
      final gateway = FakePlayUpdateGateway(
        info: fakeAppUpdateInfo(
          availability: UpdateAvailability.updateNotAvailable,
        ),
      );
      await _pumpScreen(tester, gateway);

      expect(find.text("You're on the latest version."), findsOneWidget);
      await tester.tap(find.text('Check again'));
      await tester.pump();
      await tester.pump();
      expect(gateway.calls.where((c) => c == 'check'), hasLength(2));
    });

    testWidgets('check failure is surfaced with a retry', (tester) async {
      final gateway = FakePlayUpdateGateway()
        ..checkError = PlatformException(code: 'TASK_FAILURE');
      await _pumpScreen(tester, gateway);

      expect(
        find.text("Couldn't check for updates. Please try again later."),
        findsOneWidget,
      );
      expect(find.text('Check again'), findsOneWidget);
    });

    testWidgets('failure messages follow the locale', (tester) async {
      final gateway = FakePlayUpdateGateway()
        ..checkError = PlatformException(code: 'TASK_FAILURE');
      await tester.pumpWidget(
        _app(const UpdateScreen(), gateway, locale: const Locale('ar')),
      );
      await tester.pump();
      await tester.pump();

      expect(
        find.text('تعذر التحقق من التحديثات. يرجى المحاولة لاحقاً.'),
        findsOneWidget,
      );
    });

    testWidgets('available update starts a flexible download', (tester) async {
      final gateway = FakePlayUpdateGateway();
      await _pumpScreen(tester, gateway);

      expect(find.text('A new version is available.'), findsOneWidget);
      await tester.tap(find.text('Update now'));
      await tester.pump();
      await tester.pump();

      expect(gateway.calls, containsAllInOrder(['check', 'flexible']));
      expect(gateway.calls, isNot(contains('immediate')));
    });

    testWidgets('high priority update runs the immediate flow', (tester) async {
      final gateway = FakePlayUpdateGateway(
        info: fakeAppUpdateInfo(priority: 5),
      );
      await _pumpScreen(tester, gateway);

      expect(
        find.text('An important update is available. Please update now.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Update now'));
      await tester.pump();
      await tester.pump();

      expect(gateway.calls, contains('immediate'));
      expect(gateway.calls, isNot(contains('flexible')));
    });

    testWidgets('declined update shows a notice', (tester) async {
      final gateway = FakePlayUpdateGateway()
        ..flexibleResult = AppUpdateResult.userDeniedUpdate;
      await _pumpScreen(tester, gateway);

      await tester.tap(find.text('Update now'));
      await tester.pump();
      await tester.pump();

      expect(find.text('The update was not started.'), findsOneWidget);
    });

    testWidgets('failed update start is shown, not swallowed', (tester) async {
      final gateway = FakePlayUpdateGateway()
        ..actionError = PlatformException(code: 'X');
      await _pumpScreen(tester, gateway);

      await tester.tap(find.text('Update now'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text("The update couldn't be completed. Please try again."),
        findsOneWidget,
      );
    });

    testWidgets('download progress then restart to finish', (tester) async {
      final gateway = FakePlayUpdateGateway();
      await _pumpScreen(tester, gateway);

      gateway.statusController.add(InstallStatus.downloading);
      await tester.pump();
      await tester.pump();
      expect(find.text('Downloading the update…'), findsOneWidget);

      gateway.statusController.add(InstallStatus.downloaded);
      await tester.pump();
      await tester.pump();
      expect(find.text('Restart to finish'), findsOneWidget);

      await tester.tap(find.text('Restart to finish'));
      await tester.pump();
      expect(gateway.calls, contains('complete'));
    });

    testWidgets('an already downloaded update offers the restart', (
      tester,
    ) async {
      final gateway = FakePlayUpdateGateway(
        info: fakeAppUpdateInfo(
          availability: UpdateAvailability.developerTriggeredUpdateInProgress,
          installStatus: InstallStatus.downloaded,
        ),
      );
      await _pumpScreen(tester, gateway);

      expect(find.text('Restart to finish'), findsOneWidget);
    });

    testWidgets('interrupted immediate update offers a resumable action', (
      tester,
    ) async {
      final gateway = FakePlayUpdateGateway(
        info: fakeAppUpdateInfo(
          availability: UpdateAvailability.developerTriggeredUpdateInProgress,
        ),
      );
      await _pumpScreen(tester, gateway);
      expect(find.text('Update now'), findsOneWidget);
      await tester.tap(find.text('Update now'));
      await tester.pump();
      await tester.pump();
      expect(gateway.calls, contains('immediate'));
      expect(gateway.calls, isNot(contains('flexible')));
    });
  });

  group('UpdateBanner', () {
    testWidgets('appears for an available update and opens /update', (
      tester,
    ) async {
      final gateway = FakePlayUpdateGateway();
      await tester.pumpWidget(_app(const UpdateBanner(), gateway));
      await tester.pump();
      await tester.pump();

      expect(find.text('A new version is available'), findsOneWidget);
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(find.text('update route'), findsOneWidget);
    });

    testWidgets('can be dismissed for the session', (tester) async {
      final gateway = FakePlayUpdateGateway();
      await tester.pumpWidget(_app(const UpdateBanner(), gateway));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(find.text('A new version is available'), findsNothing);
    });

    testWidgets('stays hidden when up to date or unsupported', (tester) async {
      await tester.pumpWidget(
        _app(const UpdateBanner(), FakePlayUpdateGateway(), supported: false),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(Card), findsNothing);
    });
  });

  group('WhatsNewDialog', () {
    testWidgets(
      'lists the 2.9.0 changes with one icon per bullet in the active '
      'language',
      (tester) async {
        await tester.pumpWidget(
          _app(
            const WhatsNewDialog(versionName: '2.9.0'),
            FakePlayUpdateGateway(),
          ),
        );
        await tester.pump();

        expect(find.text('v2.9.0'), findsOneWidget);
        expect(find.textContaining('Private accounts'), findsOneWidget);
        expect(find.textContaining('Google Play updates'), findsOneWidget);

        final entries = WhatsNewDialog.entriesFor('2.9.0');
        expect(entries, isNotEmpty);
        for (final entry in entries) {
          expect(find.text(entry.forLanguage('en')), findsOneWidget);
          expect(find.byIcon(entry.icon), findsOneWidget);
        }
      },
    );

    testWidgets('unknown versions fall back to the older-versions note', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const WhatsNewDialog(versionName: '2.1.0'),
          FakePlayUpdateGateway(),
          locale: const Locale('ur'),
        ),
      );
      await tester.pump();

      expect(find.textContaining('پچھلے ورژن'), findsOneWidget);
      expect(find.textContaining('Private accounts'), findsNothing);

      final fallback = WhatsNewDialog.entriesFor('2.1.0');
      expect(WhatsNewDialog.hasChangelog('2.1.0'), isFalse);
      for (final entry in fallback) {
        expect(find.text(entry.forLanguage('ur')), findsOneWidget);
        expect(find.byIcon(entry.icon), findsOneWidget);
      }
    });
  });
}
