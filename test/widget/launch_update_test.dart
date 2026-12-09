import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ac_techs/core/providers/connectivity_status_provider.dart';
import 'package:ac_techs/features/auth/presentation/login_screen.dart';
import 'package:ac_techs/features/update/data/play_update_service.dart';
import 'package:ac_techs/features/update/presentation/update_screen.dart';
import 'package:ac_techs/features/update/providers/update_providers.dart';
import 'package:ac_techs/main.dart';

import '../unit/update/fake_play_update_gateway.dart';
import 'shell/shell_app_router_test.dart' show sessionOverrides;

Future<void> _launch(
  WidgetTester tester,
  FakePlayUpdateGateway gateway, {
  bool playInstall = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  PackageInfo.setMockInitialValues(
    appName: 'AC Techs',
    packageName: 'com.actechs.pk',
    version: '2.11.0',
    buildNumber: '135',
    buildSignature: '',
  );
  addTearDown(gateway.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...sessionOverrides(uid: null),
        connectivityStatusProvider.overrideWith(
          (ref) => Stream.value(AppConnectivityStatus.online),
        ),
        playUpdateServiceProvider.overrideWithValue(
          PlayUpdateService(
            gateway: gateway,
            isSupported: () => true,
            isPlayInstall: () async => playInstall,
          ),
        ),
      ],
      child: const AcTechsApp(),
    ),
  );
  for (var index = 0; index < 10; index++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('real app checks on launch without blocking sign-in', (
    tester,
  ) async {
    final gateway = FakePlayUpdateGateway()
      ..checkCompleter = Completer<AppUpdateInfo>();
    await _launch(tester, gateway);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(gateway.calls, ['check']);
    gateway.checkCompleter!.complete(fakeAppUpdateInfo());
    await tester.pumpAndSettle();
    expect(find.text('A new version is available'), findsOneWidget);
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(find.byType(UpdateScreen), findsOneWidget);
    expect(gateway.calls.where((call) => call == 'check'), hasLength(1));
    await tester.tap(find.text('Update now'));
    await tester.pumpAndSettle();
    expect(gateway.calls, contains('flexible'));
  });

  testWidgets('launch check failure is visible and can be retried', (
    tester,
  ) async {
    final gateway = FakePlayUpdateGateway()
      ..checkError = PlatformException(code: 'TASK_FAILURE');
    await _launch(tester, gateway);
    expect(
      find.text("Couldn't check for updates. Please try again later."),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(gateway.calls, ['check']);
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    gateway.checkError = null;
    await tester.tap(find.text('Check again'));
    await tester.pumpAndSettle();
    expect(find.text('Update now'), findsOneWidget);
    expect(gateway.calls.where((call) => call == 'check'), hasLength(2));
  });

  testWidgets('download completed before launch exposes restart', (
    tester,
  ) async {
    final gateway = FakePlayUpdateGateway(
      info: fakeAppUpdateInfo(
        availability: UpdateAvailability.developerTriggeredUpdateInProgress,
        installStatus: InstallStatus.downloaded,
      ),
    );
    await _launch(tester, gateway);
    expect(
      find.text('The update is downloaded. Restart to finish.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart to finish'));
    await tester.pump();
    expect(gateway.calls, contains('complete'));
  });

  testWidgets('sideloads have no false update prompt or Play call', (
    tester,
  ) async {
    final gateway = FakePlayUpdateGateway();
    await _launch(tester, gateway, playInstall: false);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Update'), findsNothing);
    expect(gateway.calls, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
