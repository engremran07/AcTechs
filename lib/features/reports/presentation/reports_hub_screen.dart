import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/features/reports/presentation/statement_scope_sheet.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Index of the available reports. Each card either pushes a report route or
/// opens the statement scope sheet first.
class ReportsHubScreen extends StatelessWidget {
  const ReportsHubScreen({super.key});

  Future<void> _openStatementScope(BuildContext context) async {
    final args = await showStatementScopeSheet(context);
    if (args == null || !context.mounted) return;
    context.push('/statement', extra: args);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final animate = !MediaQuery.of(context).disableAnimations;
    final entries = <Widget>[
      Text(
        l.reportsSubtitle,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: ArcticSpacing.lg),
      _ReportCard(
        icon: Icons.receipt_long_rounded,
        color: theme.colorScheme.primary,
        title: l.monthlyStatement,
        subtitle: l.reportsMonthlyStatementSubtitle,
        onTap: () => _openStatementScope(context),
      ),
      _ReportCard(
        icon: Icons.insights_rounded,
        color: theme.colorScheme.secondary,
        title: l.monthlySummary,
        subtitle: l.monthlyInOutReportDesc,
        onTap: () => context.push('/summary'),
      ),
      _ReportCard(
        icon: Icons.payments_rounded,
        color: theme.colorScheme.tertiary,
        title: l.reportsPaymentsTitle,
        subtitle: l.reportsPaymentsSubtitle,
        onTap: () => context.push('/payments'),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.reports)),
      body: ListView(
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.all(ArcticSpacing.lg),
        ),
        children: [
          for (var i = 0; i < entries.length; i++)
            if (animate)
              entries[i]
                  .animate(delay: (40 * i).ms)
                  .fadeIn(duration: 220.ms, curve: ArcticMotion.emphasized)
                  .slideY(
                    begin: 0.04,
                    end: 0,
                    duration: 220.ms,
                    curve: ArcticMotion.emphasized,
                  )
            else
              entries[i],
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return ArcticCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(ArcticSpacing.md),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: ArcticRadius.mdAll,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: ArcticSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: ArcticSpacing.xs),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: ArcticSpacing.sm),
          Icon(
            isRtl ? Icons.chevron_left : Icons.chevron_right,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
