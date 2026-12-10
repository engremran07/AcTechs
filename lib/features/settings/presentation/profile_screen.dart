import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/providers/app_build_provider.dart';
import 'package:ac_techs/core/providers/locale_provider.dart';
import 'package:ac_techs/core/providers/theme_provider.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/whats_new_dialog.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Owner profile: edit the display name, see the sign-in email, and request
/// a password reset email (there is no in-app password change API).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _seeded = false;
  bool _saving = false;
  bool _sendingReset = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = ref.watch(currentUserProvider).value;
    final authUser = ref.watch(authRepositoryProvider).currentUser;
    final themeMode = ref.watch(appThemeModeProvider);
    final locale = ref.watch(appLocaleProvider);
    final verified = ref.watch(emailVerifiedProvider).value ?? false;
    // Fall back to the Auth account while the profile doc is missing/stale.
    final email = (user?.email.trim().isNotEmpty ?? false)
        ? user!.email.trim()
        : (authUser?.email?.trim() ?? '');

    if (!_seeded && (user != null || authUser != null)) {
      _seeded = true;
      _nameController.text = (user?.name.trim().isNotEmpty ?? false)
          ? user!.name.trim()
          : (authUser?.displayName?.trim() ?? '');
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.profile)),
      body: ListView(
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.all(ArcticSpacing.lg),
        ),
        children: [
          ArcticCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l.name,
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? l.nameRequired
                        : null,
                  ),
                  const SizedBox(height: ArcticSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _saveName,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ArcticCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.alternate_email_rounded,
                color: scheme.primary,
              ),
              title: Text(l.email),
              subtitle: Text(email),
              trailing: Text(
                verified
                    ? l.settingsProfileEmailVerified
                    : l.settingsProfileEmailNotVerified,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: verified ? scheme.primary : scheme.error,
                ),
              ),
            ),
          ),
          ArcticCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.appearance, style: theme.textTheme.titleMedium),
                const SizedBox(height: ArcticSpacing.sm),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.dark_mode_rounded, color: scheme.primary),
                  title: Text(l.theme),
                  trailing: DropdownButton<AppThemeMode>(
                    key: const ValueKey('profileThemeDropdown'),
                    value: themeMode,
                    underline: const SizedBox.shrink(),
                    borderRadius: ArcticRadius.mdAll,
                    onChanged: (mode) {
                      if (mode != null) {
                        ref.read(appThemeModeProvider.notifier).setMode(mode);
                      }
                    },
                    items: [
                      for (final mode in AppThemeMode.values)
                        DropdownMenuItem(
                          value: mode,
                          child: Text(_themeModeLabel(l, mode)),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    0,
                    ArcticSpacing.md,
                    0,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.language, style: theme.textTheme.bodyLarge),
                      const SizedBox(height: ArcticSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          segments: [
                            ButtonSegment(value: 'en', label: Text(l.english)),
                            ButtonSegment(value: 'ur', label: Text(l.urdu)),
                            ButtonSegment(value: 'ar', label: Text(l.arabic)),
                          ],
                          selected: {locale},
                          showSelectedIcon: false,
                          onSelectionChanged: (selection) => ref
                              .read(appLocaleProvider.notifier)
                              .setLocale(selection.first),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ArcticCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.history_rounded, color: scheme.primary),
              title: Text(l.whatsNewHistory),
              subtitle: Text(l.settingsWhatsNewSubtitle),
              trailing: const Icon(Icons.open_in_new_rounded),
              onTap: _showReleaseHistory,
            ),
          ),
          ArcticCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.changePassword, style: theme.textTheme.titleMedium),
                const SizedBox(height: ArcticSpacing.sm),
                Text(
                  l.settingsProfilePasswordHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: ArcticSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _sendingReset || email.isEmpty
                        ? null
                        : () => _sendPasswordReset(email),
                    icon: const Icon(Icons.lock_reset_rounded),
                    label: Text(l.settingsProfileSendReset),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showReleaseHistory() async {
    final info = await ref.read(appPackageInfoProvider.future);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => WhatsNewDialog(
        versionName: info.version,
        historyInitiallyExpanded: true,
      ),
    );
  }

  Future<void> _saveName() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    setState(() => _saving = true);
    try {
      await ref.read(authRepositoryProvider).updateName(_nameController.text);
      if (mounted) AppFeedback.success(context, message: l.profileUpdated);
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(context, message: error.message(languageCode));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _sendPasswordReset(String email) async {
    final l = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    setState(() => _sendingReset = true);
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (mounted) {
        AppFeedback.success(context, message: l.passwordResetSent(email));
      }
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(context, message: error.message(languageCode));
      }
    } finally {
      if (mounted) setState(() => _sendingReset = false);
    }
  }

  String _themeModeLabel(AppLocalizations l, AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.auto => l.themeAuto,
      AppThemeMode.dark => l.themeDark,
      AppThemeMode.light => l.themeLight,
      AppThemeMode.highContrast => l.themeHighContrast,
    };
  }
}
