import 'dart:collection';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/jobs/utils/job_stats.dart';
import 'package:ac_techs/features/reports/presentation/statement_day_section.dart';
import 'package:ac_techs/features/reports/presentation/statement_export_buttons.dart';
import 'package:ac_techs/features/reports/presentation/statement_overview_chart.dart';
import 'package:ac_techs/features/reports/presentation/statement_totals_card.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Navigation payload for [MonthlyStatementScreen], passed via `state.extra`
/// on the `/statement` route.
class MonthlyStatementArgs {
  const MonthlyStatementArgs({
    required this.month,
    this.technicianId,
    this.companyId,
  });

  final DateTime month;
  final String? technicianId;
  final String? companyId;
}

/// One month of jobs grouped by day with totals, a daily overview chart and
/// PDF/Excel export, optionally scoped to one technician or company.
///
/// Reads are one-shot and bounded ([jobRangeProvider] →
/// `JobQueryRepository.fetchRange`, limit 500); no new listeners.
class MonthlyStatementScreen extends ConsumerStatefulWidget {
  const MonthlyStatementScreen({super.key, required this.args});

  final MonthlyStatementArgs args;

  @override
  ConsumerState<MonthlyStatementScreen> createState() =>
      _MonthlyStatementScreenState();
}

class _MonthlyStatementScreenState
    extends ConsumerState<MonthlyStatementScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _month = DateTime(widget.args.month.year, widget.args.month.month);
  }

  JobQuery get _query => JobQuery(
    from: _month,
    to: DateTime(_month.year, _month.month + 1, 1),
    technicianId: widget.args.technicianId,
    companyId: widget.args.companyId,
  );

  bool get _canGoNext {
    final now = DateTime.now();
    return _month.isBefore(DateTime(now.year, now.month));
  }

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  List<MapEntry<DateTime, List<JobModel>>> _groupByDay(List<JobModel> jobs) {
    final byDay = SplayTreeMap<DateTime, List<JobModel>>(
      (a, b) => b.compareTo(a),
    );
    for (final job in jobs) {
      final date = job.date!;
      final day = DateTime(date.year, date.month, date.day);
      byDay.putIfAbsent(day, () => <JobModel>[]).add(job);
    }
    return byDay.entries.toList(growable: false);
  }

  List<JobModel> _forMonth(List<JobModel> jobs) {
    return jobs
        .where((job) {
          if (job.isDeleted) return false;
          final date = job.date;
          return date != null &&
              date.year == _month.year &&
              date.month == _month.month;
        })
        .toList(growable: false);
  }

  Widget _animated(Widget child, int index) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return child
        .animate(delay: (40 * index).ms)
        .fadeIn(duration: 220.ms, curve: ArcticMotion.emphasized)
        .slideY(
          begin: 0.04,
          end: 0,
          duration: 220.ms,
          curve: ArcticMotion.emphasized,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final jobsAsync = ref.watch(jobRangeProvider(_query));
    final technicianId = widget.args.technicianId;
    final companyId = widget.args.companyId;
    final technician = technicianId == null
        ? null
        : ref.watch(technicianByIdProvider(technicianId));
    final company = companyId == null
        ? null
        : ref.watch(companyByIdProvider(companyId));
    final scope = <(IconData, String)>[
      if (technicianId != null)
        (
          Icons.engineering_rounded,
          technician?.name.trim().isNotEmpty ?? false
              ? technician!.name.trim()
              : l.technician,
        ),
      if (companyId != null)
        (
          Icons.apartment_rounded,
          company?.name.trim().isNotEmpty ?? false
              ? company!.name.trim()
              : l.company,
        ),
    ];
    final listPadding = AppScaffoldBody.listPadding(
      context,
      padding: const EdgeInsets.all(ArcticSpacing.lg),
    );
    final header = _MonthHeader(
      month: _month,
      scope: scope,
      onPrevious: () => _shiftMonth(-1),
      onNext: _canGoNext ? () => _shiftMonth(1) : null,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.monthlyStatement)),
      body: jobsAsync.when(
        loading: () => ListView(
          padding: listPadding,
          children: [
            header,
            const SizedBox(height: ArcticSpacing.md),
            const ArcticShimmer(count: 4),
          ],
        ),
        error: (error, _) => ListView(
          padding: listPadding,
          children: [
            header,
            ErrorCard(
              exception: error is AppException
                  ? error
                  : JobException.loadFailed(),
              locale: Localizations.localeOf(context).languageCode,
              onRetry: () => ref.invalidate(jobRangeProvider(_query)),
            ),
          ],
        ),
        data: (jobs) {
          final monthJobs = _forMonth(jobs);
          final stats = JobStats.from(monthJobs);
          final groups = _groupByDay(monthJobs);
          var index = 0;
          return ListView(
            padding: listPadding,
            children: [
              header,
              const SizedBox(height: ArcticSpacing.md),
              if (monthJobs.isEmpty)
                _animated(const _EmptyMonthCard(), index++)
              else ...[
                _animated(StatementTotalsCard(stats: stats), index++),
                _animated(
                  StatementOverviewChart(jobs: monthJobs, month: _month),
                  index++,
                ),
                _animated(
                  StatementExportButtons(
                    jobs: monthJobs,
                    month: _month,
                    technician: technician,
                    company: company,
                  ),
                  index++,
                ),
                const SizedBox(height: ArcticSpacing.sm),
                for (final group in groups)
                  _animated(
                    StatementDaySection(day: group.key, jobs: group.value),
                    index++,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.scope,
    required this.onPrevious,
    this.onNext,
  });

  final DateTime month;
  final List<(IconData, String)> scope;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final previousIcon = isRtl ? Icons.chevron_right : Icons.chevron_left;
    final nextIcon = isRtl ? Icons.chevron_left : Icons.chevron_right;
    return ArcticCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(ArcticSpacing.sm),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(icon: Icon(previousIcon), onPressed: onPrevious),
              Expanded(
                child: Center(
                  child: Text(
                    AppFormatters.monthLabel(l, month),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              IconButton(icon: Icon(nextIcon), onPressed: onNext),
            ],
          ),
          if (scope.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ArcticSpacing.sm,
                end: ArcticSpacing.sm,
                bottom: ArcticSpacing.sm,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: ArcticSpacing.sm,
                  runSpacing: ArcticSpacing.xs,
                  children: [
                    for (final (icon, label) in scope)
                      StatusPill(
                        icon: icon,
                        label: label,
                        color: theme.colorScheme.primary,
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

class _EmptyMonthCard extends StatelessWidget {
  const _EmptyMonthCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ArcticCard(
      child: Column(
        children: [
          Icon(
            Icons.inbox_rounded,
            size: 40,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: ArcticSpacing.md),
          Text(
            context.l10n.noJobsForMonth,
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
