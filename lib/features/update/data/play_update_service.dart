import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:ac_techs/core/models/app_exception.dart';

enum UpdateStatus { unsupported, upToDate, available, inProgress }

enum UpdateMode { flexible, immediate }

/// Result of a Play in-app update check.
@immutable
class PlayUpdateInfo {
  const PlayUpdateInfo({
    required this.status,
    this.availableVersionCode,
    this.immediateAllowed = false,
    this.flexibleAllowed = false,
    this.stalenessDays,
    this.priority = 0,
    this.installStatus = InstallStatus.unknown,
  });

  /// Returned on web, iOS, non-Android hosts and debug builds.
  static const PlayUpdateInfo unsupported = PlayUpdateInfo(
    status: UpdateStatus.unsupported,
  );

  /// Priority (0-5, set in Play Console) from which an update is forced.
  static const int immediatePriority = 4;

  /// Days an update may wait before it is forced.
  static const int immediateStalenessDays = 60;

  final UpdateStatus status;
  final int? availableVersionCode;
  final bool immediateAllowed;
  final bool flexibleAllowed;

  /// Null when Play has no staleness information.
  final int? stalenessDays;
  final int priority;

  /// Meaningful only while [status] is [UpdateStatus.inProgress].
  final InstallStatus installStatus;

  bool get isAvailable => status == UpdateStatus.available;

  /// A flexible download finished and only the restart is missing.
  bool get readyToInstall =>
      status == UpdateStatus.inProgress &&
      installStatus == InstallStatus.downloaded;

  /// Immediate updates are reserved for high priority or very stale builds.
  bool get immediateRecommended =>
      immediateAllowed &&
      (priority >= immediatePriority ||
          (stalenessDays ?? 0) >= immediateStalenessDays);

  /// Flexible by default; immediate when recommended, or when it is the only
  /// mode Play allows. Null when Play allows neither.
  UpdateMode? get recommendedMode {
    if (status == UpdateStatus.inProgress &&
        installStatus == InstallStatus.unknown &&
        immediateAllowed) {
      return UpdateMode.immediate;
    }
    if (immediateRecommended) return UpdateMode.immediate;
    if (flexibleAllowed) return UpdateMode.flexible;
    if (immediateAllowed) return UpdateMode.immediate;
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is PlayUpdateInfo &&
      other.status == status &&
      other.availableVersionCode == availableVersionCode &&
      other.immediateAllowed == immediateAllowed &&
      other.flexibleAllowed == flexibleAllowed &&
      other.stalenessDays == stalenessDays &&
      other.priority == priority &&
      other.installStatus == installStatus;

  @override
  int get hashCode => Object.hash(
    status,
    availableVersionCode,
    immediateAllowed,
    flexibleAllowed,
    stalenessDays,
    priority,
    installStatus,
  );
}

/// Seam over the static `InAppUpdate` API so the policy is testable.
abstract class PlayUpdateGateway {
  Future<AppUpdateInfo> checkForUpdate();
  Future<AppUpdateResult> startFlexibleUpdate();
  Future<void> completeFlexibleUpdate();
  Future<AppUpdateResult> performImmediateUpdate();
  Stream<InstallStatus> get installStatus;
}

class InAppUpdateGateway implements PlayUpdateGateway {
  const InAppUpdateGateway();

  @override
  Future<AppUpdateInfo> checkForUpdate() => InAppUpdate.checkForUpdate();

  @override
  Future<AppUpdateResult> startFlexibleUpdate() =>
      InAppUpdate.startFlexibleUpdate();

  @override
  Future<void> completeFlexibleUpdate() => InAppUpdate.completeFlexibleUpdate();

  @override
  Future<AppUpdateResult> performImmediateUpdate() =>
      InAppUpdate.performImmediateUpdate();

  @override
  Stream<InstallStatus> get installStatus => InAppUpdate.installUpdateListener;
}

bool defaultPlayUpdateSupported() =>
    !kIsWeb && !kDebugMode && defaultTargetPlatform == TargetPlatform.android;

class PlayUpdateService {
  PlayUpdateService({
    PlayUpdateGateway gateway = const InAppUpdateGateway(),
    bool Function()? isSupported,
    Future<bool> Function()? isPlayInstall,
  }) : _gateway = gateway,
       _isSupported = isSupported ?? defaultPlayUpdateSupported,
       _isPlayInstall = isPlayInstall ?? _installedFromPlay;

  final PlayUpdateGateway _gateway;
  final bool Function() _isSupported;
  final Future<bool> Function() _isPlayInstall;

  static Future<bool> _installedFromPlay() async =>
      (await PackageInfo.fromPlatform()).installerStore ==
      'com.android.vending';

  bool get isSupported => _isSupported();

  Future<PlayUpdateInfo> check() async {
    if (!isSupported) return PlayUpdateInfo.unsupported;
    final AppUpdateInfo info;
    try {
      if (!await _isPlayInstall()) return PlayUpdateInfo.unsupported;
      info = await _gateway.checkForUpdate();
    } on PlatformException catch (_, st) {
      Error.throwWithStackTrace(checkFailed, st);
    } on MissingPluginException catch (_, st) {
      Error.throwWithStackTrace(checkFailed, st);
    }
    return _map(info);
  }

  /// Starts a background download. Returns false when the user declined.
  Future<bool> startFlexible() async {
    if (!isSupported) return false;
    return _run(_gateway.startFlexibleUpdate);
  }

  /// Installs a finished flexible download and restarts the app.
  Future<void> completeFlexible() async {
    if (!isSupported) return;
    try {
      await _gateway.completeFlexibleUpdate();
    } on PlatformException catch (_, st) {
      Error.throwWithStackTrace(updateFailed, st);
    } on MissingPluginException catch (_, st) {
      Error.throwWithStackTrace(updateFailed, st);
    }
  }

  /// Runs the full-screen Play flow. Returns false when the user declined.
  Future<bool> performImmediate() async {
    if (!isSupported) return false;
    return _run(_gateway.performImmediateUpdate);
  }

  /// Download/install progress of a flexible update.
  Stream<InstallStatus> installStatusStream() {
    if (!isSupported) return const Stream<InstallStatus>.empty();
    return _gateway.installStatus.transform(
      StreamTransformer<InstallStatus, InstallStatus>.fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(
            error is PlatformException ? updateFailed : error,
            stackTrace,
          );
        },
      ),
    );
  }

  Future<bool> _run(Future<AppUpdateResult> Function() action) async {
    final AppUpdateResult result;
    try {
      result = await action();
    } on PlatformException catch (_, st) {
      Error.throwWithStackTrace(updateFailed, st);
    } on MissingPluginException catch (_, st) {
      Error.throwWithStackTrace(updateFailed, st);
    }
    return switch (result) {
      AppUpdateResult.success => true,
      AppUpdateResult.userDeniedUpdate => false,
      AppUpdateResult.inAppUpdateFailed => throw updateFailed,
    };
  }

  PlayUpdateInfo _map(AppUpdateInfo info) {
    final status = switch (info.updateAvailability) {
      UpdateAvailability.updateAvailable => UpdateStatus.available,
      UpdateAvailability.developerTriggeredUpdateInProgress =>
        UpdateStatus.inProgress,
      UpdateAvailability.updateNotAvailable ||
      UpdateAvailability.unknown => UpdateStatus.upToDate,
    };
    if (status == UpdateStatus.upToDate) {
      return const PlayUpdateInfo(status: UpdateStatus.upToDate);
    }
    return PlayUpdateInfo(
      status: status,
      availableVersionCode: info.availableVersionCode,
      immediateAllowed: info.immediateUpdateAllowed,
      flexibleAllowed: info.flexibleUpdateAllowed,
      stalenessDays: info.clientVersionStalenessDays,
      priority: info.updatePriority,
      installStatus: info.installStatus,
    );
  }

  static const AppException checkFailed = NetworkException(
    'update_check_failed',
    "Couldn't check for updates. Please try again later.",
    'اپڈیٹ چیک نہیں ہو سکی۔ براہ کرم بعد میں دوبارہ کوشش کریں۔',
    'تعذر التحقق من التحديثات. يرجى المحاولة لاحقاً.',
  );

  static const AppException updateFailed = NetworkException(
    'update_failed',
    "The update couldn't be completed. Please try again.",
    'اپڈیٹ مکمل نہیں ہو سکی۔ براہ کرم دوبارہ کوشش کریں۔',
    'تعذر إكمال التحديث. يرجى المحاولة مرة أخرى.',
  );
}
