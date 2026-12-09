import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/category_translator.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Category → amount breakdown with proportional bars, largest first
/// (the map from [LedgerSummary] is already sorted).
class LedgerBreakdownCard extends StatelessWidget {
  const LedgerBreakdownCard({
    super.key,
    required this.title,
    required this.amounts,
    required this.color,
  });

  final String title;
  final Map<String, double> amounts;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final maxValue = amounts.values.fold<double>(
      0,
      (acc, value) => value > acc ? value : acc,
    );
    return ArcticCard(
      margin: const EdgeInsets.only(bottom: ArcticSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: ArcticSpacing.md),
          for (final entry in amounts.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: ArcticSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          translateCategory(entry.key, l),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        AppFormatters.currency(entry.value),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ArcticSpacing.xs),
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: ArcticRadius.smAll,
                    ),
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: maxValue <= 0
                          ? 0
                          : (entry.value / maxValue).clamp(0.0, 1.0).toDouble(),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: ArcticRadius.smAll,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.total,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ArcticTheme.arcticTextSecondary,
                  ),
                ),
              ),
              Text(
                AppFormatters.currency(
                  amounts.values.fold<double>(0, (acc, value) => acc + value),
                ),
                style: theme.textTheme.titleSmall?.copyWith(color: color),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
