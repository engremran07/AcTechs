import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Counts derived only from today's jobs. A `null` value means the provider is
/// still loading and renders as an em dash.
class TodayStats extends StatelessWidget {
  const TodayStats({
    super.key,
    this.openJobs,
    this.completedJobs,
    this.totalJobs,
  });

  final int? openJobs;
  final int? completedJobs;
  final int? totalJobs;

  static String _count(int? value) =>
      value == null ? '—' : NumeralNormalizer.normalizeForDisplay('$value');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final palette = StatusPalette.of(context);
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.play_circle_outline_rounded,
                color: palette.primary,
                label: l.jobStatusOpen,
                value: _count(openJobs),
              ),
            ),
            const SizedBox(width: ArcticSpacing.md),
            Expanded(
              child: _StatCard(
                icon: Icons.check_circle_rounded,
                color: palette.success,
                label: l.completed,
                value: _count(completedJobs),
              ),
            ),
            const SizedBox(width: ArcticSpacing.md),
            Expanded(
              child: _StatCard(
                icon: Icons.assignment_outlined,
                color: palette.primary,
                label: l.jobs,
                value: _count(totalJobs),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value',
      container: true,
      child: ExcludeSemantics(
        child: ArcticCard(
          padding: const EdgeInsets.all(ArcticSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: ArcticSpacing.xl, color: color),
              const SizedBox(height: ArcticSpacing.sm),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: ArcticSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
