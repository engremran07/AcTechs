import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/features/update/data/play_update_service.dart';

import 'fake_play_update_gateway.dart';

PlayUpdateService _service(
  FakePlayUpdateGateway gateway, {
  bool supported = true,
  bool playInstall = true,
}) => PlayUpdateService(
  gateway: gateway,
  isSupported: () => supported,
  isPlayInstall: () async => playInstall,
);

void main() {
  group('unsupported platforms', () {
    for (final installer in [null, 'com.android.vending']) {
      test(
        'default install-source check uses package metadata ($installer)',
        () async {
          PackageInfo.setMockInitialValues(
            appName: 'AC Techs',
            packageName: 'com.actechs.pk',
            version: '2.11.0',
            buildNumber: '135',
            buildSignature: '',
            installerStore: installer,
          );
          final gateway = FakePlayUpdateGateway();
          final service = PlayUpdateService(
            gateway: gateway,
            isSupported: () => true,
          );
          final result = await service.check();
          expect(
            result.status,
            installer == null
                ? UpdateStatus.unsupported
                : UpdateStatus.available,
          );
          expect(gateway.calls, installer == null ? isEmpty : ['check']);
        },
      );
    }

    test('sideloads do not contact Play or report a false update', () async {
      final gateway = FakePlayUpdateGateway();
      expect(
        await _service(gateway, playInstall: false).check(),
        PlayUpdateInfo.unsupported,
      );
      expect(gateway.calls, isEmpty);
    });

    test('check returns unsupported without touching Play', () async {
      final gateway = FakePlayUpdateGateway();
      final service = _service(gateway, supported: false);

      expect(await service.check(), PlayUpdateInfo.unsupported);
      expect(await service.startFlexible(), isFalse);
      expect(await service.performImmediate(), isFalse);
      await service.completeFlexible();
      expect(await service.installStatusStream().toList(), isEmpty);
      expect(gateway.calls, isEmpty);
    });

    test('default support check is off in the test (debug) runtime', () {
      expect(defaultPlayUpdateSupported(), isFalse);
    });
  });

  group('check mapping', () {
    test('no update maps to upToDate', () async {
      final gateway = FakePlayUpdateGateway(
        info: fakeAppUpdateInfo(
          availability: UpdateAvailability.updateNotAvailable,
        ),
      );
      final info = await _service(gateway).check();
      expect(info.status, UpdateStatus.upToDate);
      expect(info.recommendedMode, isNull);
    });

    test('available update carries every Play field', () async {
      final gateway = FakePlayUpdateGateway(
        info: fakeAppUpdateInfo(
          availableVersionCode: 140,
          stalenessDays: 12,
          priority: 3,
          immediateAllowed: false,
        ),
      );
      final info = await _service(gateway).check();
      expect(info.status, UpdateStatus.available);
      expect(info.availableVersionCode, 140);
      expect(info.stalenessDays, 12);
      expect(info.priority, 3);
      expect(info.immediateAllowed, isFalse);
      expect(info.flexibleAllowed, isTrue);
    });

    test('in-progress download is reported with its install status', () async {
      final gateway = FakePlayUpdateGateway(
        info: fakeAppUpdateInfo(
          availability: UpdateAvailability.developerTriggeredUpdateInProgress,
          installStatus: InstallStatus.downloaded,
        ),
      );
      final info = await _service(gateway).check();
      expect(info.status, UpdateStatus.inProgress);
      expect(info.readyToInstall, isTrue);
    });

    test('Play failure surfaces as a NetworkException', () async {
      final gateway = FakePlayUpdateGateway()
        ..checkError = PlatformException(code: 'TASK_FAILURE');
      await expectLater(
        _service(gateway).check(),
        throwsA(
          isA<NetworkException>().having(
            (e) => e.code,
            'code',
            'update_check_failed',
          ),
        ),
      );
    });

    test('unexpected errors are not swallowed', () async {
      final gateway = FakePlayUpdateGateway()..checkError = StateError('boom');
      await expectLater(_service(gateway).check(), throwsStateError);
    });
  });

  group('policy', () {
    test('an interrupted immediate update resumes the immediate flow', () {
      const info = PlayUpdateInfo(
        status: UpdateStatus.inProgress,
        immediateAllowed: true,
        flexibleAllowed: true,
      );
      expect(info.recommendedMode, UpdateMode.immediate);
    });

    PlayUpdateInfo info({
      bool immediate = true,
      bool flexible = true,
      int priority = 0,
      int? staleness,
    }) => PlayUpdateInfo(
      status: UpdateStatus.available,
      immediateAllowed: immediate,
      flexibleAllowed: flexible,
      priority: priority,
      stalenessDays: staleness,
    );

    test('flexible by default', () {
      expect(info().recommendedMode, UpdateMode.flexible);
      expect(
        info(priority: 3, staleness: 59).recommendedMode,
        UpdateMode.flexible,
      );
      expect(info(staleness: null).immediateRecommended, isFalse);
    });

    test('priority 4 or staleness 60 days forces immediate', () {
      expect(info(priority: 4).recommendedMode, UpdateMode.immediate);
      expect(info(priority: 5).recommendedMode, UpdateMode.immediate);
      expect(info(staleness: 60).recommendedMode, UpdateMode.immediate);
      expect(info(staleness: 200).recommendedMode, UpdateMode.immediate);
    });

    test('forcing needs immediate to be allowed', () {
      expect(
        info(immediate: false, priority: 5, staleness: 90).recommendedMode,
        UpdateMode.flexible,
      );
    });

    test('immediate is the fallback when flexible is not allowed', () {
      expect(info(flexible: false).recommendedMode, UpdateMode.immediate);
    });

    test('no mode when Play allows neither', () {
      expect(info(immediate: false, flexible: false).recommendedMode, isNull);
    });
  });

  group('actions', () {
    test('startFlexible reports acceptance and refusal', () async {
      final gateway = FakePlayUpdateGateway();
      final service = _service(gateway);
      expect(await service.startFlexible(), isTrue);

      gateway.flexibleResult = AppUpdateResult.userDeniedUpdate;
      expect(await service.startFlexible(), isFalse);
      expect(gateway.calls, ['flexible', 'flexible']);
    });

    test('Play-reported failure throws instead of returning false', () async {
      final gateway = FakePlayUpdateGateway()
        ..flexibleResult = AppUpdateResult.inAppUpdateFailed
        ..immediateResult = AppUpdateResult.inAppUpdateFailed;
      final service = _service(gateway);
      await expectLater(
        service.startFlexible(),
        throwsA(isA<NetworkException>()),
      );
      await expectLater(
        service.performImmediate(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('platform errors are mapped on every action', () async {
      final gateway = FakePlayUpdateGateway()
        ..actionError = PlatformException(code: 'X');
      final service = _service(gateway);
      for (final action in [
        service.startFlexible,
        service.performImmediate,
        service.completeFlexible,
      ]) {
        await expectLater(
          action(),
          throwsA(
            isA<NetworkException>().having(
              (e) => e.code,
              'code',
              'update_failed',
            ),
          ),
        );
      }
    });

    test('performImmediate and completeFlexible reach Play', () async {
      final gateway = FakePlayUpdateGateway();
      final service = _service(gateway);
      expect(await service.performImmediate(), isTrue);
      await service.completeFlexible();
      expect(gateway.calls, ['immediate', 'complete']);
    });
  });

  group('install status stream', () {
    test('forwards statuses and maps platform errors', () async {
      final gateway = FakePlayUpdateGateway();
      final events = <Object>[];
      final sub = _service(
        gateway,
      ).installStatusStream().listen(events.add, onError: events.add);

      gateway.statusController
        ..add(InstallStatus.downloading)
        ..add(InstallStatus.downloaded)
        ..addError(PlatformException(code: 'X'));
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(events[0], InstallStatus.downloading);
      expect(events[1], InstallStatus.downloaded);
      expect(events[2], isA<NetworkException>());
    });
  });
}
