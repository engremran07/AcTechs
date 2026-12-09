import 'dart:async';

import 'package:in_app_update/in_app_update.dart';

import 'package:ac_techs/features/update/data/play_update_service.dart';

AppUpdateInfo fakeAppUpdateInfo({
  UpdateAvailability availability = UpdateAvailability.updateAvailable,
  bool immediateAllowed = true,
  bool flexibleAllowed = true,
  int? availableVersionCode = 133,
  InstallStatus installStatus = InstallStatus.unknown,
  int? stalenessDays,
  int priority = 0,
}) => AppUpdateInfo(
  updateAvailability: availability,
  immediateUpdateAllowed: immediateAllowed,
  immediateAllowedPreconditions: null,
  flexibleUpdateAllowed: flexibleAllowed,
  flexibleAllowedPreconditions: null,
  availableVersionCode: availableVersionCode,
  installStatus: installStatus,
  packageName: 'com.actechs.pk',
  clientVersionStalenessDays: stalenessDays,
  updatePriority: priority,
);

/// Scriptable [PlayUpdateGateway]; records every call in [calls]. Callers own
/// [statusController] and must close it (tests use `addTearDown`).
class FakePlayUpdateGateway implements PlayUpdateGateway {
  FakePlayUpdateGateway({AppUpdateInfo? info})
    : info = info ?? fakeAppUpdateInfo();

  AppUpdateInfo info;
  Object? checkError;
  Object? actionError;
  Completer<AppUpdateInfo>? checkCompleter;
  AppUpdateResult flexibleResult = AppUpdateResult.success;
  AppUpdateResult immediateResult = AppUpdateResult.success;
  final calls = <String>[];
  final statusController = StreamController<InstallStatus>.broadcast();

  /// Closes [statusController]; call from `addTearDown` in tests.
  Future<void> dispose() => statusController.close();

  @override
  Future<AppUpdateInfo> checkForUpdate() async {
    calls.add('check');
    if (checkError != null) throw checkError!;
    final completer = checkCompleter;
    return completer != null ? completer.future : info;
  }

  @override
  Future<AppUpdateResult> startFlexibleUpdate() async {
    calls.add('flexible');
    if (actionError != null) throw actionError!;
    return flexibleResult;
  }

  @override
  Future<void> completeFlexibleUpdate() async {
    calls.add('complete');
    if (actionError != null) throw actionError!;
  }

  @override
  Future<AppUpdateResult> performImmediateUpdate() async {
    calls.add('immediate');
    if (actionError != null) throw actionError!;
    return immediateResult;
  }

  @override
  Stream<InstallStatus> get installStatus => statusController.stream;
}
