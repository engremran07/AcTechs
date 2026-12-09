import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/features/settings/presentation/legal/legal_widgets.dart';
import 'package:ac_techs/l10n/l10n.dart';

// NOTE: intended location is presentation/legal/privacy_policy_screen.dart;
// this session could not create the subfolder. Move when a shell is available.

/// Play-Store-compliant privacy policy rendered from localized sections.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.privacyPolicy)),
      body: ListView(
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.all(ArcticSpacing.lg),
        ),
        children: [
          ArcticCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.verified_user_rounded, color: scheme.primary),
                    const SizedBox(width: ArcticSpacing.md),
                    Expanded(
                      child: Text(
                        l.legalPrivacyLastUpdated,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ArcticSpacing.md),
                Text(l.legalPrivacyIntro, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          LegalSectionCard(
            icon: Icons.inventory_2_outlined,
            title: l.legalPrivacyCollectTitle,
            body: l.legalPrivacyCollectBody,
          ),
          LegalSectionCard(
            icon: Icons.cloud_outlined,
            title: l.legalPrivacyStorageTitle,
            body: l.legalPrivacyStorageBody,
          ),
          LegalSectionCard(
            icon: Icons.lock_outline_rounded,
            title: l.legalPrivacyAccessTitle,
            body: l.legalPrivacyAccessBody,
          ),
          LegalSectionCard(
            icon: Icons.block_rounded,
            title: l.legalPrivacyNeverTitle,
            body: l.legalPrivacyNeverBody,
          ),
          LegalSectionCard(
            icon: Icons.bug_report_outlined,
            title: l.legalPrivacyCrashTitle,
            body: l.legalPrivacyCrashBody,
          ),
          LegalSectionCard(
            icon: Icons.schedule_rounded,
            title: l.legalPrivacyRetentionTitle,
            body: l.legalPrivacyRetentionBody,
          ),
          LegalSectionCard(
            icon: Icons.verified_outlined,
            title: l.legalPrivacyRightsTitle,
            body: l.legalPrivacyRightsBody,
          ),
          LegalSectionCard(
            icon: Icons.child_care_rounded,
            title: l.legalPrivacyChildrenTitle,
            body: l.legalPrivacyChildrenBody,
          ),
          LegalSectionCard(
            icon: Icons.update_rounded,
            title: l.legalPrivacyChangesTitle,
            body: l.legalPrivacyChangesBody,
            footer: const LegalEmailRow(),
          ),
        ],
      ),
    );
  }
}
