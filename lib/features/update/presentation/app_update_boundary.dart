import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/features/update/data/play_update_service.dart';
import 'package:ac_techs/features/update/presentation/update_banner.dart';
import 'package:ac_techs/features/update/providers/update_providers.dart';

/// Keeps the launch check active across auth screens and pushed routes.
class AppUpdateBoundary extends ConsumerWidget {
  const AppUpdateBoundary({
    super.key,
    required this.child,
    required this.onOpenUpdate,
  });

  final Widget child;
  final VoidCallback onOpenUpdate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(updateInfoProvider);
    final install =
        info.value?.status == UpdateStatus.available ||
            info.value?.status == UpdateStatus.inProgress
        ? ref.watch(updateInstallStatusProvider)
        : const AsyncValue<InstallStatus>.data(InstallStatus.unknown);
    final dismissed = ref.watch(updatePromptDismissedProvider);
    final data = info.value;
    final showBanner =
        !dismissed &&
        (info.hasError ||
            install.hasError ||
            data?.status == UpdateStatus.available ||
            data?.status == UpdateStatus.inProgress ||
            install.value == InstallStatus.downloaded ||
            install.value == InstallStatus.failed);

    return Column(
      children: [
        if (showBanner)
          SafeArea(
            bottom: false,
            child: UpdateBanner(onOpenUpdate: onOpenUpdate),
          ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: showBanner,
            child: child,
          ),
        ),
      ],
    );
  }
}
