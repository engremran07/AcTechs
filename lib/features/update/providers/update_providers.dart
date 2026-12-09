import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:in_app_update/in_app_update.dart';

import 'package:ac_techs/features/update/data/play_update_service.dart';

final playUpdateServiceProvider = Provider<PlayUpdateService>(
  (ref) => PlayUpdateService(),
);

/// One Play check per watch; invalidate to re-check.
final updateInfoProvider = FutureProvider.autoDispose<PlayUpdateInfo>(
  (ref) => ref.watch(playUpdateServiceProvider).check(),
  retry: (retryCount, error) => null,
);

/// Download/install progress of a flexible update started this session.
final updateInstallStatusProvider = StreamProvider.autoDispose<InstallStatus>(
  (ref) => ref.watch(playUpdateServiceProvider).installStatusStream(),
);

/// True once the user dismissed the update banner this session.
final updatePromptDismissedProvider = StateProvider<bool>((ref) => false);
