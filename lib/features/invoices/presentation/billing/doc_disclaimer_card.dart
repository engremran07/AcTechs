import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Always-visible Phase 1 disclaimer: the app is not a ZATCA-certified
/// e-invoicing solution and never claims clearance or reporting.
class DocDisclaimerCard extends StatelessWidget {
  const DocDisclaimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = StatusPalette.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: ArcticSpacing.md),
      padding: const EdgeInsets.all(ArcticSpacing.lg),
      decoration: BoxDecoration(
        color: palette.warning.withValues(alpha: 0.1),
        borderRadius: ArcticRadius.lgAll,
        border: Border.all(color: palette.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: palette.warning),
          const SizedBox(width: ArcticSpacing.md),
          Expanded(
            child: Text(
              context.l10n.billingDisclaimer,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
