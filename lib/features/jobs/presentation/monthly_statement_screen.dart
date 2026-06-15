import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/job_share.dart';
import 'package:ac_techs/core/utils/technician_job_summary.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// Navigation payload for [MonthlyStatementScreen].
///
/// Passed via `state.extra`. A tech opens their own statement
/// (`isAdminView: false`); an admin opens any technician's statement
/// (`isAdminView: true`) to cross-check before settling payment.
class MonthlyStatementArgs {
  const MonthlyStatementArgs({
    required this.techId,
    required this.techName,
    required this.month,
    this.isAdminView = false,
  });

  final String techId;
  final String techName;
  final DateTime month;
  final bool isAdminView;
}

/// Per-technician, per-month installation statement.
///
/// Shows the technician's install stats for the selected month followed by the
/// month's jobs grouped by payment / reconciliation status (Pending payment →
/// Awaiting confirmation → Correction required → Paid → Disputed). Reuses the
/// existing job providers (no new Firestore listeners): tech self-view reads
/// [monthlyJobsProvider]; admin view reads [filteredAdminJobsProvider].
class MonthlyStatementScreen extends ConsumerStatefulWidget {
  const MonthlyStatementScreen({super.key, required this.args});

  final MonthlyStatementArgs args;

  @override
  ConsumerState<MonthlyStatementScreen> createState() =>
      _MonthlyStatementScreenState();
}

class _MonthlyStatementScreenState
    extends ConsumerState<MonthlyStatementScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final m = widget.args.month;
    _selectedMonth = DateTime(m.year, m.month);
  }

  bool get _isAdmin => widget.args.isAdminView;

  void _prevMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _nextMonth() {
    final now = DateTime.now();
    final next = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    if (next.isAfter(DateTime(now.year, now.month))) return;
    setState(() => _selectedMonth = next);
  }

  AsyncValue<List<JobModel>> _watchJobs() {
    if (_isAdmin) {
      final start = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
      final end = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
      return ref.watch(
        filteredAdminJobsProvider(
          AdminJobsQuery(start: start, end: end, techId: widget.args.techId),
        ),
      );
    }
    return ref.watch(monthlyJobsProvider(_selectedMonth));
  }

  /// Defensively restricts to the selected month so admin range queries and
  /// monthly streams both yield exactly this month's records.
  List<JobModel> _forSelectedMonth(List<JobModel> jobs) {
    return jobs
        .where((job) {
          if (job.isDeleted) return false;
          final date = job.date;
          if (date == null) return false;
          return date.year == _selectedMonth.year &&
              date.month == _selectedMonth.month;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final atCurrentMonth =
        _selectedMonth.year == now.year && _selectedMonth.month == now.month;
    final jobsAsync = _watchJobs();

    return ShellBackNavigationScope(
      isHome: false,
      homeRoute: _isAdmin ? '/admin' : '/tech',
      child: Scaffold(
        appBar: AppBar(title: Text(l.monthlyStatement), centerTitle: false),
        body: ArcticRefreshIndicator(
          onRefresh: () async {
            if (_isAdmin) {
              ref.invalidate(filteredAdminJobsProvider);
            } else {
              ref.invalidate(monthlyJobsProvider(_selectedMonth));
            }
          },
          child: jobsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ListView(
              padding: const EdgeInsets.all(ArcticSpacing.lg),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: ArcticSpacing.xl,
                  ),
                  child: Center(
                    child: Text(
                      l.genericError,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: ArcticTheme.arcticTextSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            data: (allJobs) {
              final jobs = _forSelectedMonth(allJobs);
              final summary = TechnicianJobSummary.fromJobs(jobs);
              return ListView(
                padding: const EdgeInsets.all(ArcticSpacing.lg),
                children: [
                  _header(context, l, atCurrentMonth),
                  const SizedBox(height: ArcticSpacing.md),
                  _statsCard(context, l, summary, jobs),
                  const SizedBox(height: ArcticSpacing.md),
                  ..._buildSections(context, l, jobs),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(
    BuildContext context,
    AppLocalizations l,
    bool atCurrentMonth,
  ) {
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.args.techName,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: ArcticSpacing.sm),
          Row(
            children: [
              IconButton(
                onPressed: _prevMonth,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: l.previousMonth,
              ),
              Expanded(
                child: Text(
                  AppFormatters.monthLabel(l, _selectedMonth),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: ArcticTheme.arcticBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: atCurrentMonth ? null : _nextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: l.nextMonth,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statsCard(
    BuildContext context,
    AppLocalizations l,
    TechnicianJobSummary summary,
    List<JobModel> jobs,
  ) {
    final settledAmount = StatementBuckets.fromJobs(jobs).settledAmount;

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.installStatsTitle,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: ArcticSpacing.md),
          Wrap(
            spacing: ArcticSpacing.md,
            runSpacing: ArcticSpacing.md,
            children: [
              _statTile(context, l.totalJobs, '${summary.totalJobs}'),
              _statTile(context, l.approved, '${summary.approvedJobs}'),
              _statTile(context, l.pending, '${summary.pendingJobs}'),
              _statTile(context, l.rejected, '${summary.rejectedJobs}'),
            ],
          ),
          const Divider(height: ArcticSpacing.xl),
          Wrap(
            spacing: ArcticSpacing.md,
            runSpacing: ArcticSpacing.md,
            children: [
              _statTile(context, l.splitAcLabel, '${summary.splitUnits}'),
              _statTile(context, l.windowAcLabel, '${summary.windowUnits}'),
              _statTile(
                context,
                l.freestandingAcLabel,
                '${summary.freestandingUnits}',
              ),
              _statTile(context, l.brackets, '${summary.bracketCount}'),
              _statTile(context, l.uninstalls, '${summary.uninstallTotal}'),
            ],
          ),
          if (settledAmount > 0) ...[
            const Divider(height: ArcticSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l.settledAmount,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  AppFormatters.currency(settledAmount),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: ArcticTheme.arcticSuccess,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statTile(BuildContext context, String label, String value) {
    return SizedBox(
      width: 80,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: ArcticTheme.arcticBlue,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: ArcticTheme.arcticTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSections(
    BuildContext context,
    AppLocalizations l,
    List<JobModel> jobs,
  ) {
    final buckets = StatementBuckets.fromJobs(jobs);

    if (jobs.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: ArcticSpacing.xl),
          child: Center(
            child: Text(
              l.noJobsForMonth,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: ArcticTheme.arcticTextSecondary,
              ),
            ),
          ),
        ),
      ];
    }

    return [
      _section(
        context,
        l,
        l.pendingPaymentReconciliation,
        ArcticTheme.arcticPending,
        buckets.pendingReconciliation,
      ),
      _section(
        context,
        l,
        l.paidConfirmed,
        ArcticTheme.arcticSuccess,
        buckets.paid,
      ),
      _section(
        context,
        l,
        l.disputed,
        ArcticTheme.arcticError,
        buckets.disputed,
      ),
      _section(
        context,
        l,
        l.notYetApproved,
        ArcticTheme.arcticTextSecondary,
        buckets.notApproved,
      ),
    ];
  }

  Widget _section(
    BuildContext context,
    AppLocalizations l,
    String title,
    Color accent,
    List<JobModel> jobs,
  ) {
    if (jobs.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: ArcticSpacing.md,
            bottom: ArcticSpacing.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: ArcticSpacing.sm),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: ArcticSpacing.sm),
              Text(
                '(${jobs.length})',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: ArcticTheme.arcticTextSecondary,
                ),
              ),
            ],
          ),
        ),
        ...jobs.map((job) => _jobTile(context, l, job)),
      ],
    );
  }

  Widget _jobTile(BuildContext context, AppLocalizations l, JobModel job) {
    final units = job.isSharedInstall && job.sharedContributionUnits > 0
        ? job.sharedContributionUnits
        : job.totalUnits;
    return ArcticCard(
      key: ValueKey(job.id),
      onTap: () => context.push(
        _isAdmin ? '/admin/job/${job.id}' : '/tech/job/${job.id}',
        extra: job,
      ),
      onLongPress: () => JobShare.shareJob(context, job),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppFormatters.safeText(job.invoiceNumber),
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              _settlementBadge(context, l, job),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            AppFormatters.safeText(job.clientName),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.event_rounded,
                size: 14,
                color: ArcticTheme.arcticTextSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                AppFormatters.date(job.date),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: ArcticTheme.arcticTextSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '$units ${l.totalUnits}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: ArcticTheme.arcticTextSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _settlementBadge(
    BuildContext context,
    AppLocalizations l,
    JobModel job,
  ) {
    if (!job.isApproved) {
      return StatusBadge(status: job.status.name);
    }
    final (color, label) = switch (job.settlementStatus) {
      JobSettlementStatus.unpaid => (ArcticTheme.arcticPending, l.unpaid),
      JobSettlementStatus.awaitingTechnician => (
        ArcticTheme.arcticPending,
        l.awaitingTechnicianConfirmation,
      ),
      JobSettlementStatus.correctionRequired => (
        ArcticTheme.arcticPending,
        l.correctionRequired,
      ),
      JobSettlementStatus.confirmed => (
        ArcticTheme.arcticSuccess,
        l.paidConfirmed,
      ),
      JobSettlementStatus.disputedFinal => (
        ArcticTheme.arcticError,
        l.disputed,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Pure, widget-free grouping of a month's jobs by payment / reconciliation
/// status. Extracted so the statement screen's classification logic can be unit
/// tested without pumping a widget tree. `isDeleted` jobs are ignored.
class StatementBuckets {
  const StatementBuckets({
    required this.pendingPayment,
    required this.awaiting,
    required this.correction,
    required this.paid,
    required this.disputed,
    required this.notApproved,
  });

  final List<JobModel> pendingPayment;
  final List<JobModel> awaiting;
  final List<JobModel> correction;
  final List<JobModel> paid;
  final List<JobModel> disputed;
  final List<JobModel> notApproved;

  /// Approved jobs still awaiting payment or in reconciliation.
  List<JobModel> get pendingReconciliation => [
    ...pendingPayment,
    ...awaiting,
    ...correction,
  ];

  /// Sum of confirmed (paid) settlement amounts.
  double get settledAmount =>
      paid.fold<double>(0, (sum, job) => sum + job.settlementAmount);

  factory StatementBuckets.fromJobs(Iterable<JobModel> jobs) {
    final live = jobs.where((job) => !job.isDeleted).toList();
    final approved = live.where((job) => job.isApproved).toList();
    return StatementBuckets(
      pendingPayment: approved.where((job) => job.isUnpaid).toList(),
      awaiting: approved
          .where((job) => job.isSettlementAwaitingTechnician)
          .toList(),
      correction: approved
          .where((job) => job.isSettlementCorrectionRequired)
          .toList(),
      paid: approved.where((job) => job.isSettlementConfirmed).toList(),
      disputed: approved.where((job) => job.isSettlementDisputedFinal).toList(),
      notApproved: live.where((job) => !job.isApproved).toList(),
    );
  }
}
