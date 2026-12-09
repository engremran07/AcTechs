import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Compact bar chart of units done per day across [month]. Cancelled and
/// archived jobs are excluded, matching how month totals are computed.
class StatementOverviewChart extends StatelessWidget {
  const StatementOverviewChart({
    super.key,
    required this.jobs,
    required this.month,
  });

  final List<JobModel> jobs;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final unitsPerDay = List<int>.filled(daysInMonth + 1, 0);
    var totalUnits = 0;
    for (final job in jobs) {
      final date = job.date;
      if (date == null || job.isDeleted || job.isCancelled) continue;
      if (date.year != month.year || date.month != month.month) continue;
      unitsPerDay[date.day] += job.totalUnits;
      totalUnits += job.totalUnits;
    }
    var maxUnits = 1;
    for (final value in unitsPerDay) {
      if (value > maxUnits) maxUnits = value;
    }
    final barColor = theme.colorScheme.primary;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.reportsDailyOverview,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text(
                '${l.totalUnits}: ${AppFormatters.units(totalUnits)}',
                style: labelStyle,
              ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.lg),
          SizedBox(
            height: 140,
            child: BarChart(
              BarChartData(
                maxY: (maxUnits + 1).toDouble(),
                alignment: BarChartAlignment.spaceBetween,
                barTouchData: const BarTouchData(enabled: false),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 22,
                      getTitlesWidget: (value, meta) {
                        final day = value.toInt();
                        if (day != 1 && day % 5 != 0) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: ArcticSpacing.xs,
                          ),
                          child: Text('$day', style: labelStyle),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var day = 1; day <= daysInMonth; day++)
                    BarChartGroupData(
                      x: day,
                      barRods: [
                        BarChartRodData(
                          toY: unitsPerDay[day].toDouble(),
                          width: 3.5,
                          color: barColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
