import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/features/jobs/utils/job_stats.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Month totals for the statement: job and unit counts, status breakdown,
/// and paid versus unpaid charge amounts. All digits are Western.
class StatementTotalsCard extends StatelessWidget {
  const StatementTotalsCard({super.key, required this.stats});

  final JobStats stats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final palette = StatusPalette.of(context);
    final statusChips = <Widget>[
      _statusChip(
        Icons.play_circle_outline_rounded,
        l.jobStatusOpen,
        stats.countFor(JobStatus.open),
        palette.primary,
      ),
      _statusChip(
        Icons.check_circle_rounded,
        l.completed,
        stats.countFor(JobStatus.completed),
        palette.success,
      ),
      _statusChip(
        Icons.timelapse_rounded,
        l.jobStatusPartial,
        stats.countFor(JobStatus.partial),
        palette.pending,
      ),
      _statusChip(
        Icons.pause_circle_outline_rounded,
        l.postponed,
        stats.countFor(JobStatus.postponed),
        palette.warning,
      ),
      _statusChip(
        Icons.cancel_rounded,
        l.cancelled,
        stats.countFor(JobStatus.cancelled),
        palette.error,
      ),
    ];

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Metric(label: l.totalJobs, value: '${stats.total}'),
              _Metric(
                label: l.totalUnits,
                value: AppFormatters.units(stats.totalUnits),
              ),
              _Metric(label: l.brackets, value: '${stats.bracketCount}'),
            ],
          ),
          const SizedBox(height: ArcticSpacing.md),
          Wrap(
            spacing: ArcticSpacing.sm,
            runSpacing: ArcticSpacing.sm,
            children: statusChips,
          ),
          const SizedBox(height: ArcticSpacing.md),
          Row(
            children: [
              Expanded(
                child: _AmountTile(
                  label: l.paymentStatusPaid,
                  count: stats.paidCount,
                  amount: stats.paidAmount,
                  color: palette.success,
                ),
              ),
              const SizedBox(width: ArcticSpacing.md),
              Expanded(
                child: _AmountTile(
                  label: l.unpaid,
                  count: stats.unpaidCount,
                  amount: stats.unpaidAmount,
                  color: palette.warning,
                ),
              ),
            ],
          ),
          if (stats.pendingUnits > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.md),
              child: Text(
                '${l.pending}: ${AppFormatters.units(stats.pendingUnits)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statusChip(IconData icon, String label, int count, Color color) {
    return StatusPill(icon: icon, label: '$label · $count', color: color);
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.textTheme.titleLarge),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountTile extends StatelessWidget {
  const _AmountTile({
    required this.label,
    required this.count,
    required this.amount,
    required this.color,
  });

  final String label;
  final int count;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(ArcticSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: ArcticRadius.mdAll,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: color),
          ),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            '$count · ${AppFormatters.currency(amount)}',
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
