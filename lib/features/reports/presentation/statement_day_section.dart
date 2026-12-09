import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/payment_status_badge.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/core/widgets/technician_contact_row.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// One day of the monthly statement: a date header followed by that day's
/// job cards. Tapping a card opens the job details route.
class StatementDaySection extends StatelessWidget {
  const StatementDaySection({super.key, required this.day, required this.jobs});

  final DateTime day;
  final List<JobModel> jobs;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ArcticSpacing.xs,
            top: ArcticSpacing.sm,
            bottom: ArcticSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppFormatters.date(day),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text(
                l.reportsJobsCount(jobs.length),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        for (final job in jobs) _StatementJobCard(job: job),
      ],
    );
  }
}

class _StatementJobCard extends StatelessWidget {
  const _StatementJobCard({required this.job});

  final JobModel job;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final secondaryStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final subtitle = [
      job.clientName.trim(),
      job.companyName.trim(),
    ].where((part) => part.isNotEmpty).join(' · ');

    return ArcticCard(
      onTap: () => context.push('/jobs/${job.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppFormatters.safeText(job.invoiceNumber),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: ArcticSpacing.sm),
              JobStatusBadge(status: job.status),
            ],
          ),
          if (subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.xs),
              child: Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: secondaryStyle,
              ),
            ),
          const SizedBox(height: ArcticSpacing.sm),
          Wrap(
            spacing: ArcticSpacing.sm,
            runSpacing: ArcticSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PaymentStatusBadge(status: job.paymentStatus, paidAt: job.paidAt),
              Text(
                '${l.totalUnits}: ${AppFormatters.units(job.totalUnits)}',
                style: secondaryStyle,
              ),
              if (job.totalCharges > 0)
                Text(
                  AppFormatters.currency(job.totalCharges),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.xs),
          if (job.technicianName.trim().isEmpty)
            Text(
              l.unassigned,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            )
          else
            TechnicianContactRow(
              name: job.technicianName,
              phoneE164: job.technicianPhone,
            ),
        ],
      ),
    );
  }
}
