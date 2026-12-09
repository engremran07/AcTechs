import 'package:in_app_update/in_app_update.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/providers/app_build_provider.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/update/data/play_update_service.dart';
import 'package:ac_techs/features/update/providers/update_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Shows the installed version and drives the Play in-app update flow.
class UpdateScreen extends ConsumerStatefulWidget {
  const UpdateScreen({super.key});

  @override
  ConsumerState<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends ConsumerState<UpdateScreen> {
  bool _busy = false;

  String _locale() => Localizations.localeOf(context).languageCode;

  void _showError(Object error) {
    final text = error is AppException
        ? error.message(_locale())
        : context.l10n.updateCheckFailed;
    AppFeedback.error(context, message: text);
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startUpdate(PlayUpdateInfo info) => _run(() async {
    final service = ref.read(playUpdateServiceProvider);
    final immediate = info.recommendedMode == UpdateMode.immediate;
    final started = immediate
        ? await service.performImmediate()
        : await service.startFlexible();
    if (!mounted) return;
    if (!started) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.updateDeclined)));
      return;
    }
    if (immediate) ref.invalidate(updateInfoProvider);
  });

  Future<void> _restart() =>
      _run(() => ref.read(playUpdateServiceProvider).completeFlexible());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final info = ref.watch(updateInfoProvider);
    final install =
        info.value?.status == UpdateStatus.available ||
            info.value?.status == UpdateStatus.inProgress
        ? ref.watch(updateInstallStatusProvider)
        : const AsyncValue<InstallStatus>.data(InstallStatus.unknown);
    final package = ref.watch(appPackageInfoProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.updateScreenTitle)),
      body: AppScaffoldBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l.updateInstalledVersion),
              subtitle: Text(
                package.value == null
                    ? '…'
                    : '${package.value!.version} (${package.value!.buildNumber})',
              ),
            ),
            const SizedBox(height: 8),
            _body(info, install),
          ],
        ),
      ),
    );
  }

  Widget _body(
    AsyncValue<PlayUpdateInfo> info,
    AsyncValue<InstallStatus> install,
  ) {
    final l = context.l10n;
    if (install.hasError) {
      return _StatusCard(
        icon: Icons.error_outline_rounded,
        message: _errorText(install.error!),
        error: true,
        actions: [_retryButton()],
      );
    }
    final progress = install.value;
    if (progress == InstallStatus.failed) {
      return _StatusCard(
        icon: Icons.error_outline_rounded,
        message: PlayUpdateService.updateFailed.message(_locale()),
        error: true,
        actions: [_retryButton()],
      );
    }
    if (progress == InstallStatus.downloaded) {
      return _readyCard();
    }
    if (progress == InstallStatus.pending ||
        progress == InstallStatus.downloading) {
      return _StatusCard(busy: true, message: l.updateDownloading);
    }
    if (progress == InstallStatus.installing) {
      return _StatusCard(busy: true, message: l.updateInstalling);
    }

    return info.when(
      loading: () => _StatusCard(busy: true, message: l.updateChecking),
      error: (error, _) => _StatusCard(
        icon: Icons.error_outline_rounded,
        message: _errorText(error),
        error: true,
        actions: [_retryButton()],
      ),
      data: (data) => switch (data.status) {
        UpdateStatus.unsupported => _StatusCard(
          icon: Icons.phone_android_rounded,
          message: l.updateUnsupported,
        ),
        UpdateStatus.upToDate => _StatusCard(
          icon: Icons.check_circle_outline_rounded,
          message: l.updateUpToDate,
          actions: [
            TextButton.icon(
              onPressed: () => ref.invalidate(updateInfoProvider),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l.updateCheckAgain),
            ),
          ],
        ),
        UpdateStatus.available => _availableCard(data),
        UpdateStatus.inProgress =>
          data.readyToInstall
              ? _readyCard()
              : data.installStatus == InstallStatus.unknown
              ? _availableCard(data)
              : _StatusCard(
                  busy: true,
                  message: data.installStatus == InstallStatus.installing
                      ? l.updateInstalling
                      : l.updateDownloading,
                ),
      },
    );
  }

  Widget _availableCard(PlayUpdateInfo data) {
    final l = context.l10n;
    final canUpdate = data.recommendedMode != null;
    return _StatusCard(
      icon: Icons.system_update_rounded,
      message: data.immediateRecommended
          ? l.updateAvailableImportant
          : l.updateAvailable,
      detail: data.availableVersionCode == null
          ? null
          : '${l.updateAvailableBuild}: ${data.availableVersionCode}',
      actions: [
        if (canUpdate)
          FilledButton.icon(
            onPressed: _busy ? null : () => _startUpdate(data),
            icon: const Icon(Icons.download_rounded),
            label: Text(l.updateNow),
          ),
      ],
    );
  }

  Widget _readyCard() {
    final l = context.l10n;
    return _StatusCard(
      icon: Icons.restart_alt_rounded,
      message: l.updateReadyToInstall,
      actions: [
        FilledButton.icon(
          onPressed: _busy ? null : _restart,
          icon: const Icon(Icons.restart_alt_rounded),
          label: Text(l.updateRestartToFinish),
        ),
      ],
    );
  }

  Widget _retryButton() => TextButton.icon(
    onPressed: () {
      ref.invalidate(updateInfoProvider);
      ref.invalidate(updateInstallStatusProvider);
    },
    icon: const Icon(Icons.refresh_rounded),
    label: Text(context.l10n.updateCheckAgain),
  );

  String _errorText(Object error) => error is AppException
      ? error.message(_locale())
      : context.l10n.updateCheckFailed;
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.message,
    this.icon,
    this.detail,
    this.busy = false,
    this.error = false,
    this.actions = const <Widget>[],
  });

  final String message;
  final IconData? icon;
  final String? detail;
  final bool busy;
  final bool error;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy)
              const CircularProgressIndicator()
            else if (icon != null)
              Icon(
                icon,
                size: 40,
                color: error ? scheme.error : scheme.primary,
              ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge,
            ),
            if (detail != null) ...[
              const SizedBox(height: 4),
              Text(
                detail!,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ],
            for (final action in actions) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
