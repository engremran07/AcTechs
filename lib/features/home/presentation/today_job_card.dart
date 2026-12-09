import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/payment_status_badge.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/core/widgets/technician_contact_row.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_widgets.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// One of today's jobs: invoice number, client, status and payment badges,
/// and the assigned technician with call/WhatsApp shortcuts. Tapping opens
/// the job details.
class TodayJobCard extends ConsumerWidget {
  const TodayJobCard({super.key, required this.job});

  final JobModel job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return ArcticCard(
      key: ValueKey(job.id),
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
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: ArcticSpacing.sm),
              if (job.jobType == JobType.installation)
                Text(
                  AppFormatters.units(job.totalUnits),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            AppFormatters.safeText(job.companyName),
            style: theme.textTheme.bodyMedium,
          ),
          Text(
            job.jobType == JobType.maintenance
                ? l.jobTypeMaintenance
                : l.jobTypeInstallation,
            style: theme.textTheme.bodySmall,
          ),
          if (job.clientName.trim().isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.xs),
            Text(
              AppFormatters.safeText(job.clientName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: ArcticSpacing.sm),
          Wrap(
            spacing: ArcticSpacing.sm,
            runSpacing: ArcticSpacing.xs,
            children: [
              JobStatusBadge(status: job.status),
              PaymentStatusBadge(status: job.paymentStatus, paidAt: job.paidAt),
            ],
          ),
          const SizedBox(height: ArcticSpacing.sm),
          if (job.hasTechnician)
            TechnicianContactRow(
              name: job.technicianName,
              phoneE164: job.technicianPhone,
            )
          else
            Row(
              children: [
                Icon(
                  Icons.person_off_outlined,
                  size: ArcticSpacing.lg,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(width: ArcticSpacing.xs),
                Text(
                  context.l10n.unassigned,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              icon: const Icon(Icons.published_with_changes_rounded),
              label: Text(l.updateStatus),
              onPressed: () =>
                  JobDetailsActionsCard.changeStatus(context, ref, job),
            ),
          ),
        ],
      ),
    );
  }
}
