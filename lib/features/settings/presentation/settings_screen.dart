import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/providers/app_build_provider.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/whats_new_dialog.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/settings/presentation/branding_section.dart';
import 'package:ac_techs/features/settings/presentation/default_phone_country_section.dart';
import 'package:ac_techs/features/settings/presentation/settings_section.dart';
import 'package:ac_techs/features/update/providers/update_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Owner settings: phone country, branding, about and account actions.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final versionLabel = ref.watch(appVersionLabelProvider).value;
    final updateInfo = ref.watch(updateInfoProvider).value;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    Widget animated(Widget child, int index) => reduceMotion
        ? child
        : child
              .animate()
              .fadeIn(duration: 180.ms, delay: (30 * index).ms)
              .slideY(begin: 0.02, duration: 180.ms);

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.all(ArcticSpacing.lg),
        ),
        children: [
          animated(const DefaultPhoneCountrySection(), 0),
          animated(const BrandingSection(), 1),
          animated(
            SettingsSection(
              title: l.billingSetupProfileTitle,
              children: [
                ListTile(
                  leading: Icon(Icons.tune_rounded, color: scheme.primary),
                  title: Text(l.customerInvoiceDesign),
                  trailing: const SettingsChevron(),
                  onTap: () => context.push('/billing/setup'),
                ),
              ],
            ),
            2,
          ),
          animated(
            SettingsSection(
              title: l.about,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: scheme.primary,
                  ),
                  title: Text(l.version),
                  trailing: Text(
                    versionLabel ?? '',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.new_releases_rounded,
                    color: scheme.primary,
                  ),
                  title: Text(l.whatsNewTitle),
                  subtitle: Text(l.settingsWhatsNewSubtitle),
                  onTap: () => _showWhatsNew(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.history_rounded, color: scheme.primary),
                  title: Text(l.whatsNewHistory),
                  trailing: const SettingsChevron(),
                  onTap: () => _showReleaseHistory(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.system_update_rounded,
                    color: scheme.primary,
                  ),
                  title: Text(l.settingsCheckForUpdates),
                  subtitle: (updateInfo?.isAvailable ?? false)
                      ? Text(
                          l.updateAvailable,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                          ),
                        )
                      : null,
                  trailing: const SettingsChevron(),
                  onTap: () => context.push('/update'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.business_rounded, color: scheme.primary),
                  title: Text(l.about),
                  trailing: const SettingsChevron(),
                  onTap: () => context.push('/about'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.privacy_tip_outlined,
                    color: scheme.primary,
                  ),
                  title: Text(l.privacyPolicy),
                  trailing: const SettingsChevron(),
                  onTap: () => context.push('/privacy-policy'),
                ),
              ],
            ),
            3,
          ),
          animated(
            SettingsSection(
              title: l.dangerZone,
              titleColor: scheme.error,
              children: [
                ListTile(
                  leading: Icon(Icons.logout_rounded, color: scheme.error),
                  title: Text(l.signOut),
                  onTap: () => _signOut(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_rounded,
                    color: scheme.error,
                  ),
                  title: Text(l.settingsResetDataTitle),
                  subtitle: Text(l.settingsResetDataSubtitle),
                  trailing: const SettingsChevron(),
                  onTap: () => context.push('/reset-data'),
                ),
              ],
            ),
            4,
          ),
        ],
      ),
    );
  }

  Future<void> _showWhatsNew(BuildContext context, WidgetRef ref) async {
    final info = await ref.read(appPackageInfoProvider.future);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => WhatsNewDialog(versionName: info.version),
    );
  }

  Future<void> _showReleaseHistory(BuildContext context, WidgetRef ref) async {
    final info = await ref.read(appPackageInfoProvider.future);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => WhatsNewDialog(
        versionName: info.version,
        historyInitiallyExpanded: true,
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.signOut),
        content: Text(l.signOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.signOut),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(signInProvider.notifier).signOut();
    } on AppException catch (error) {
      if (context.mounted) {
        AppFeedback.error(context, message: error.message(languageCode));
      }
    } catch (_) {
      if (context.mounted) {
        AppFeedback.error(context, message: l.settingsSignOutFailed);
      }
    }
  }
}
