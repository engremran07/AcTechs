import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/payment_status_badge.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/jobs/utils/job_stats.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Bounded job-history summary for one technician: totals for the last 30
/// days, the most recent jobs, and a link to the filtered jobs tab.
class TechnicianJobSummary extends ConsumerWidget {
  const TechnicianJobSummary({super.key, required this.technicianId});

  final String technicianId;

  static const int _recentJobs = 5;

  /// Date-only bounds keep the [JobQuery] value stable across rebuilds so the
  /// family provider is shared ([JobQuery.to] is exclusive).
  JobQuery _query() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return JobQuery(
      from: today.subtract(const Duration(days: 29)),
      to: today.add(const Duration(days: 1)),
      technicianId: technicianId,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final query = _query();
    final jobsAsync = ref.watch(jobRangeProvider(query));

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.jobHistory, style: theme.textTheme.titleMedium),
              ),
              Text(
                l.techniciansLast30Days,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.md),
          jobsAsync.when(
            loading: () => const ArcticShimmer(height: 56, count: 2),
            error: (error, _) => ErrorCard(
              exception: error is AppException
                  ? error
                  : JobException.loadFailed(),
              locale: Localizations.localeOf(context).languageCode,
              onRetry: () => ref.invalidate(jobRangeProvider(query)),
            ),
            data: (jobs) => _JobsContent(
              jobs: jobs,
              technicianId: technicianId,
              recentJobs: _recentJobs,
            ),
          ),
        ],
      ),
    );
  }
}

class _JobsContent extends StatelessWidget {
  const _JobsContent({
    required this.jobs,
    required this.technicianId,
    required this.recentJobs,
  });

  final List<JobModel> jobs;
  final String technicianId;
  final int recentJobs;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    if (jobs.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(bottom: ArcticSpacing.sm),
        child: Text(
          l.techniciansNoRecentJobs,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final stats = JobStats.from(jobs);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _Stat(label: l.totalJobs, value: '${stats.total}'),
            _Stat(label: l.totalUnits, value: '${stats.totalUnits}'),
            _Stat(
              label: l.techniciansUnpaidJobs,
              value: '${stats.unpaidCount}',
            ),
          ],
        ),
        const Divider(height: ArcticSpacing.xl),
        for (final job in jobs.take(recentJobs)) _JobRow(job: job),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => context.go('/jobs?tech=$technicianId'),
            icon: const Icon(Icons.list_alt_rounded, size: 18),
            label: Text(l.techniciansViewJobs),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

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
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.job});

  final JobModel job;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(job.clientName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${job.invoiceNumber} \u00B7 ${AppFormatters.date(job.date)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: PaymentStatusBadge(
        status: job.paymentStatus,
        paidAt: job.paidAt,
      ),
      onTap: () => context.push('/jobs/${job.id}'),
    );
  }
}
