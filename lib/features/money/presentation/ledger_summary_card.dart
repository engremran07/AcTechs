import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Running totals for the visible ledger: earned (In), spent (Out) and the
/// resulting profit or loss.
class LedgerSummaryCard extends StatelessWidget {
  const LedgerSummaryCard({
    super.key,
    required this.totalIn,
    required this.totalOut,
  });

  final double totalIn;
  final double totalOut;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final net = totalIn - totalOut;
    final isProfit = net >= 0;
    final netColor = isProfit
        ? ArcticTheme.arcticSuccess
        : ArcticTheme.arcticError;
    final card = ArcticCard(
      margin: const EdgeInsets.only(bottom: ArcticSpacing.md),
      child: Row(
        children: [
          _SummaryColumn(
            label: l.earned,
            value: totalIn,
            icon: Icons.arrow_downward_rounded,
            color: ArcticTheme.arcticSuccess,
          ),
          const _SummaryDivider(),
          _SummaryColumn(
            label: l.spent,
            value: totalOut,
            icon: Icons.arrow_upward_rounded,
            color: ArcticTheme.arcticError,
          ),
          const _SummaryDivider(),
          _SummaryColumn(
            label: isProfit ? l.profit : l.loss,
            value: net.abs(),
            icon: isProfit
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            color: netColor,
          ),
        ],
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return card;
    return card.animate().fadeIn(duration: 220.ms);
  }
}

class _SummaryColumn extends StatelessWidget {
  const _SummaryColumn({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final double value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: ArcticSpacing.xs),
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AppFormatters.currency(value),
              style: theme.textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  const _SummaryDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 52, color: ArcticTheme.arcticDivider);
  }
}
