import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/features/update/data/play_update_service.dart';
import 'package:ac_techs/features/update/providers/update_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Dismissible launch notice; details and retry remain on the update screen.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key, this.onOpenUpdate});

  final VoidCallback? onOpenUpdate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dismissed = ref.watch(updatePromptDismissedProvider);
    final info = ref.watch(updateInfoProvider);
    final install =
        info.value?.status == UpdateStatus.available ||
            info.value?.status == UpdateStatus.inProgress
        ? ref.watch(updateInstallStatusProvider)
        : const AsyncValue<InstallStatus>.data(InstallStatus.unknown);
    final failed =
        info.hasError ||
        install.hasError ||
        install.value == InstallStatus.failed;
    final ready =
        (info.value?.readyToInstall ?? false) ||
        install.value == InstallStatus.downloaded;
    final inProgress = info.value?.status == UpdateStatus.inProgress;
    if (dismissed ||
        (!failed &&
            !ready &&
            !inProgress &&
            !(info.value?.isAvailable ?? false))) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      color: scheme.primaryContainer,
      child: ListTile(
        iconColor: scheme.onPrimaryContainer,
        textColor: scheme.onPrimaryContainer,
        leading: const Icon(Icons.system_update_rounded),
        title: Text(
          failed
              ? l.updateCheckFailed
              : ready
              ? l.updateReadyToInstall
              : inProgress
              ? l.updateDownloading
              : l.updateBannerMessage,
        ),
        onTap: onOpenUpdate ?? () => context.push('/update'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: onOpenUpdate ?? () => context.push('/update'),
              child: Text(l.updateBannerAction),
            ),
            Semantics(
              label: l.updateBannerDismiss,
              button: true,
              child: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () =>
                    ref.read(updatePromptDismissedProvider.notifier).state =
                        true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
