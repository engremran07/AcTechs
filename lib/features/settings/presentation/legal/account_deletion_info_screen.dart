import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/features/settings/presentation/legal/legal_widgets.dart';
import 'package:ac_techs/l10n/l10n.dart';

// NOTE: intended location is presentation/legal/account_deletion_info_screen
// .dart; this session could not create the subfolder. Move when a shell is
// available.

/// Explains the in-app account deletion flow (Play Store account-deletion
/// requirement) and links to the actual wipe screen at /reset-data.
class AccountDeletionInfoScreen extends StatelessWidget {
  const AccountDeletionInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.legalDeletionTitle)),
      body: ListView(
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.all(ArcticSpacing.lg),
        ),
        children: [
          ArcticCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: scheme.primary),
                const SizedBox(width: ArcticSpacing.md),
                Expanded(
                  child: Text(
                    l.legalDeletionIntro,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          LegalSectionCard(
            icon: Icons.delete_sweep_outlined,
            title: l.legalDeletionRemovesTitle,
            body: l.legalDeletionRemovesBody,
            color: scheme.error,
          ),
          LegalSectionCard(
            icon: Icons.warning_amber_rounded,
            title: l.legalDeletionPermanentTitle,
            body: l.legalDeletionPermanentBody,
            color: scheme.error,
          ),
          LegalSectionCard(
            icon: Icons.checklist_rounded,
            title: l.legalDeletionStepsTitle,
            body: l.legalDeletionStepsBody,
            footer: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('legalDeletionResetButton'),
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                onPressed: () => context.push('/reset-data'),
                icon: const Icon(Icons.delete_forever_rounded),
                label: Text(l.legalDeletionButton),
              ),
            ),
          ),
          LegalSectionCard(
            icon: Icons.help_outline_rounded,
            title: l.legalDeletionNoAccessTitle,
            body: l.legalDeletionNoAccessBody,
            footer: const LegalEmailRow(),
          ),
        ],
      ),
    );
  }
}
