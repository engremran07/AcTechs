import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/gesture_widgets.dart';
import 'package:ac_techs/features/home/presentation/today_header.dart';
import 'package:ac_techs/features/home/presentation/today_job_card.dart';
import 'package:ac_techs/features/home/presentation/today_quick_actions.dart';
import 'package:ac_techs/features/home/presentation/today_stats.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_widgets.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Today's ingested work across all companies, with direct lifecycle actions.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  JobStatus? _status;

  Future<void> _refresh() async => ref.invalidate(todayJobsProvider);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);

    final jobsAsync = ref.watch(todayJobsProvider);

    final jobs = jobsAsync.value
        ?.where((job) => !job.isDeleted)
        .toList(growable: false);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ArcticRefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppScaffoldBody.listPadding(
              context,
              padding: const EdgeInsets.all(ArcticSpacing.lg),
            ),
            children: [
              TodayHeader(date: today),
              const SizedBox(height: ArcticSpacing.lg),
              TodayStats(
                openJobs: jobs?.where((job) => job.isOpen).length,
                completedJobs: jobs?.where((job) => job.isCompleted).length,
                totalJobs: jobs?.length,
              ),
              const TodayQuickActions(),
              const SizedBox(height: ArcticSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.todaysJobs,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  DropdownButton<JobStatus>(
                    value: _status,
                    hint: Text(l.all),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l.all)),
                      for (final status in JobStatus.values)
                        DropdownMenuItem(
                          value: status,
                          child: Text(jobStatusView(l, status).$2),
                        ),
                    ],
                    onChanged: (status) => setState(() => _status = status),
                  ),
                ],
              ),
              const SizedBox(height: ArcticSpacing.md),
              _animated(
                context,
                _JobsSection(jobsAsync: jobsAsync, status: _status),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Short fade-in, skipped entirely when the platform disables animations.
  Widget _animated(BuildContext context, Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return child.animate().fadeIn(duration: ArcticMotion.normal);
  }
}

class _JobsSection extends ConsumerWidget {
  const _JobsSection({required this.jobsAsync, required this.status});

  final AsyncValue<List<JobModel>> jobsAsync;
  final JobStatus? status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return jobsAsync.when(
      loading: () => const ArcticShimmer(),
      error: (error, _) => ErrorCard(
        exception: error is AppException ? error : JobException.loadFailed(),
        locale: Localizations.localeOf(context).languageCode,
        onRetry: () => ref.invalidate(todayJobsProvider),
      ),
      data: (allJobs) {
        final jobs = allJobs
            .where(
              (job) =>
                  !job.isDeleted && (status == null || job.status == status),
            )
            .toList(growable: false);
        if (jobs.isEmpty) return _EmptyJobs(filtered: status != null);
        return Column(
          children: [for (final job in jobs) TodayJobCard(job: job)],
        );
      },
    );
  }
}

class _EmptyJobs extends StatelessWidget {
  const _EmptyJobs({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ArcticCard(
      padding: const EdgeInsets.all(ArcticSpacing.xl),
      child: Column(
        children: [
          Icon(
            Icons.event_available_rounded,
            size: ArcticSpacing.xxl,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: ArcticSpacing.sm),
          Text(
            filtered ? context.l10n.noJobsFound : context.l10n.noJobsToday,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
