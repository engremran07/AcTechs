import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/providers/app_build_provider.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/features/settings/presentation/legal/legal_widgets.dart';
import 'package:ac_techs/features/settings/presentation/settings_section.dart';
import 'package:ac_techs/l10n/l10n.dart';

// NOTE: intended location is presentation/legal/about_screen.dart; this
// session could not create the subfolder. Move when a shell is available.

/// App identity, contact and legal links (Play Store compliance).
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Null while loading or on failure; the identity card simply omits the
    // version line in those cases.
    final version = ref.watch(appVersionLabelProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l.about)),
      body: ListView(
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.all(ArcticSpacing.lg),
        ),
        children: [
          ArcticCard(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(ArcticSpacing.lg),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: ArcticRadius.xlAll,
                  ),
                  child: Icon(
                    Icons.ac_unit_rounded,
                    size: 40,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: ArcticSpacing.md),
                Text(
                  l.appName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: ArcticSpacing.xs),
                Text(
                  l.legalAboutProvidedBy,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (version != null) ...[
                  const SizedBox(height: ArcticSpacing.sm),
                  Text(
                    '${l.version} $version',
                    key: const ValueKey('aboutVersionLabel'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          LegalSectionCard(
            icon: Icons.handyman_rounded,
            title: l.legalAboutWhatTitle,
            body: l.legalAboutWhatBody,
          ),
          LegalSectionCard(
            icon: Icons.mail_outline_rounded,
            title: l.contactLabel,
            body: l.legalAboutContactBody,
            footer: const LegalEmailRow(),
          ),
          SettingsSection(
            title: l.legalAboutLegalSection,
            children: [
              ListTile(
                key: const ValueKey('aboutPrivacyPolicyTile'),
                leading: Icon(
                  Icons.privacy_tip_outlined,
                  color: scheme.primary,
                ),
                title: Text(l.privacyPolicy),
                trailing: const SettingsChevron(),
                onTap: () => context.push('/privacy-policy'),
              ),
              const Divider(height: 1),
              ListTile(
                key: const ValueKey('aboutAccountDeletionTile'),
                leading: Icon(
                  Icons.person_remove_outlined,
                  color: scheme.primary,
                ),
                title: Text(l.legalDeletionTitle),
                trailing: const SettingsChevron(),
                onTap: () => context.push('/account-deletion'),
              ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.md),
          Text(
            l.legalAboutCopyright,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
