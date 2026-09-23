import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/utils/responsive.dart';
import 'package:ac_techs/core/utils/secure_screen.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/features/admin/providers/company_providers.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/jobs/presentation/monthly_statement_screen.dart';
import 'package:ac_techs/features/jobs/providers/shared_install_providers.dart';
import 'package:ac_techs/features/admin/providers/admin_providers.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    SecureScreen.enable();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    SecureScreen.disable();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _openStatementPicker(List<UserModel> techs) async {
    final l = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final sorted = [...techs]..sort((a, b) => a.name.compareTo(b.name));
    final selected = await showModalBottomSheet<UserModel>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                l.viewMonthlyStatement,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            ...sorted.map(
              (tech) => ListTile(
                leading: const Icon(Icons.person_outline_rounded),
                title: Text(tech.name),
                onTap: () => Navigator.of(ctx).pop(tech),
              ),
            ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted || !context.mounted) return;
    await context.push(
      '/admin/statement',
      extra: MonthlyStatementArgs(
        techId: selected.uid,
        techName: selected.name,
        month: DateTime(now.year, now.month),
        isAdminView: true,
      ),
    );
  }

  String _sharedTechnicianNames(JobModel job, List<JobModel> pendingJobs) {
    if (!job.isSharedInstall || job.sharedInstallGroupKey.isEmpty) {
      return job.techName;
    }
    final names =
        pendingJobs
            .where((j) => j.sharedInstallGroupKey == job.sharedInstallGroupKey)
            .map((j) => j.techName.trim())
            .where((n) => n.isNotEmpty)
            .toSet()
            .toList(growable: false)
          ..sort();
    return names.isEmpty ? job.techName : names.join(', ');
  }

  void refresh() {
    ref.invalidate(adminJobSummaryProvider);
    ref.invalidate(pendingApprovalsProvider);
    ref.invalidate(allTechniciansProvider);
    ref.invalidate(allCompaniesProvider);
    ref.invalidate(staleSharedAggregatesProvider);
  }

  Widget _buildOperationsStrip(BuildContext context, AppLocalizations l) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () => context.push('/admin/approvals'),
          icon: const Icon(Icons.pending_actions_outlined),
          label: Text(l.approvals),
        ),
        OutlinedButton.icon(
          onPressed: () => context.push('/admin/daily-assignments'),
          icon: const Icon(Icons.assignment_turned_in_outlined),
          label: Text(l.dailyDispatchTitle),
        ),
        OutlinedButton.icon(
          onPressed: () => context.push('/admin/received-invoices'),
          icon: const Icon(Icons.receipt_long_outlined),
          label: Text(l.reconcileInvoices),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = ref.watch(currentUserProvider).value;
    final adminSummary = ref.watch(adminJobSummaryProvider);
    final pending = ref.watch(pendingApprovalsProvider);
    final technicians = ref.watch(allTechniciansProvider);
    final companies = ref.watch(allCompaniesProvider);
    final pendingCollabs = ref.watch(pendingCollaborationAggregatesProvider);
    final staleAggregates = ref.watch(staleSharedAggregatesProvider);
    final approvedShared = ref.watch(approvedSharedInstallsProvider);

    return AppShortcuts(
      onRefresh: refresh,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.menu_rounded),
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            onPressed: () => AppDrawerScope.of(context).toggle(),
          ),
          title: Text(l.adminPanel),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_rounded),
              tooltip: l.settings,
              onPressed: () => context.push('/admin/settings'),
            ),
          ],
        ),
        body: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ArcticRefreshIndicator(
              onRefresh: () async => refresh(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l.welcomeBack,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    user?.name ?? l.admin,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  _buildOperationsStrip(context, l),
                  const SizedBox(height: 20),

                  // Summary Cards
                  adminSummary.when(
                    data: (summary) {
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _DashCard(
                                  title: l.totalJobs,
                                  value: '${summary.totalJobs}',
                                  icon: Icons.work_outline,
                                  color: ArcticTheme.arcticBlue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _DashCard(
                                  title: l.pending,
                                  value: '${summary.pendingJobs}',
                                  icon: Icons.pending_outlined,
                                  color: ArcticTheme.arcticPending,
                                  onTap: () => context.push('/admin/approvals'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _DashCard(
                            title: l.reconcileInvoices,
                            value: l.monthlySummary,
                            icon: Icons.fact_check_outlined,
                            color: ArcticTheme.arcticPurple,
                            onTap: () =>
                                context.push('/admin/received-invoices'),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _DashCard(
                                  title: l.approved,
                                  value: '${summary.approvedJobs}',
                                  icon: Icons.check_circle_outline,
                                  color: ArcticTheme.arcticSuccess,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _DashCard(
                                  title: l.expenses,
                                  value: AppFormatters.currency(
                                    summary.totalExpenses,
                                  ),
                                  icon: Icons.payments_outlined,
                                  color: ArcticTheme.arcticWarning,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _DashCard(
                                  title: l.splits,
                                  value: '${summary.splitUnits}',
                                  icon: Icons.ac_unit_rounded,
                                  color: ArcticTheme.arcticBlue,
                                  onTap: () => context.push(
                                    '/admin/jobs/filter/${jobAcTypeFilterToPath(JobAcTypeFilter.split)}',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _DashCard(
                                  title: l.windowAc,
                                  value: '${summary.windowUnits}',
                                  icon: Icons.window_rounded,
                                  color: ArcticTheme.arcticSuccess,
                                  onTap: () => context.push(
                                    '/admin/jobs/filter/${jobAcTypeFilterToPath(JobAcTypeFilter.window)}',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _DashCard(
                                  title: l.standing,
                                  value: '${summary.freestandingUnits}',
                                  icon: Icons.kitchen_rounded,
                                  color: ArcticTheme.arcticWarning,
                                  onTap: () => context.push(
                                    '/admin/jobs/filter/${jobAcTypeFilterToPath(JobAcTypeFilter.freestanding)}',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _DashCard(
                                  title: l.acOutdoorBracket,
                                  value: '${summary.bracketCount}',
                                  icon: Icons.hardware_outlined,
                                  color: ArcticTheme.arcticPurple,
                                  onTap: () => context.push(
                                    '/admin/jobs/filter/${jobAcTypeFilterToPath(JobAcTypeFilter.bracket)}',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _DashCard(
                                  title: l.uninstalls,
                                  value: '${summary.uninstallTotal}',
                                  icon: Icons.build_circle_outlined,
                                  color: ArcticTheme.arcticError,
                                  onTap: () => context.push(
                                    '/admin/jobs/filter/${jobAcTypeFilterToPath(JobAcTypeFilter.uninstall)}',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          approvedShared.when(
                            data: (sharedJobs) => _DashCard(
                              title: l.approvedSharedInstalls,
                              value: '${sharedJobs.length}',
                              icon: Icons.groups_rounded,
                              color: ArcticTheme.arcticBlue,
                              onTap: sharedJobs.isEmpty
                                  ? null
                                  : () => context.push('/admin/jobs/shared'),
                            ),
                            loading: () =>
                                const ArcticShimmer(height: 70, count: 1),
                            error: (_, _) => _DashCard(
                              title: l.approvedSharedInstalls,
                              value: '—',
                              icon: Icons.groups_rounded,
                              color: ArcticTheme.arcticBlue,
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => const ArcticShimmer(height: 90, count: 2),
                    error: (e, _) => ErrorCard(
                      exception: e is AppException
                          ? e
                          : NetworkException.syncFailed(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Team Summary
                  technicians.when(
                    data: (techs) {
                      final active = techs.where((t) => t.isActive).length;
                      return Column(
                        children: [
                          _DashCard(
                            title: l.team,
                            value: l.activeOfTotal(active, techs.length),
                            icon: Icons.people_outline,
                            color: ArcticTheme.arcticBlue,
                            onTap: () => context.push('/admin/team'),
                          ),
                          const SizedBox(height: 12),
                          _DashCard(
                            title: l.monthlyStatement,
                            value: l.viewMonthlyStatement,
                            icon: Icons.receipt_long_rounded,
                            color: ArcticTheme.arcticPurple,
                            onTap: () => _openStatementPicker(techs),
                          ),
                          const SizedBox(height: 12),
                          companies.when(
                            data: (items) => _DashCard(
                              title: l.companies,
                              value: '${items.where((c) => c.isActive).length}',
                              icon: Icons.apartment_rounded,
                              color: ArcticTheme.arcticWarning,
                              onTap: () => context.push('/admin/companies'),
                            ),
                            loading: () =>
                                const ArcticShimmer(height: 70, count: 1),
                            error: (e, _) => ErrorCard(
                              exception: e is AppException
                                  ? e
                                  : NetworkException.syncFailed(),
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => const ArcticShimmer(height: 70, count: 1),
                    error: (e, _) => ErrorCard(
                      exception: e is AppException
                          ? e
                          : NetworkException.syncFailed(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Recent Pending
                  Text(
                    l.recentPending,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  pending.when(
                    data: (jobs) {
                      if (jobs.isEmpty) {
                        return ArcticCard(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                l.noApprovals,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: jobs
                            .take(5)
                            .map(
                              (job) => ArcticCard(
                                onTap: () => context.push('/admin/approvals'),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            job.clientName,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleSmall,
                                          ),
                                          Text(
                                            '${_sharedTechnicianNames(job, jobs)} • ${job.invoiceNumber}',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const StatusBadge(status: 'pending'),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                    loading: () => const ArcticShimmer(count: 3),
                    error: (e, _) => ErrorCard(
                      exception: e is AppException
                          ? e
                          : NetworkException.syncFailed(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Pending Collaborations — shared installs awaiting team contributions
                  Text(
                    l.pendingCollaborations,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  pendingCollabs.when(
                    data: (aggList) {
                      if (aggList.isEmpty) {
                        return ArcticCard(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: Text(
                                l.noPendingCollaborations,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ),
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.pendingCollaborationsDescription(aggList.length),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          ...aggList
                              .take(5)
                              .map(
                                (agg) => ArcticCard(
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.group_work_outlined,
                                        color: ArcticTheme.arcticBlue,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              agg.invoiceNumber,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.titleSmall,
                                            ),
                                            Text(
                                              agg.companyName.isNotEmpty
                                                  ? agg.companyName
                                                  : agg.groupKey,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '${agg.teamMemberIds.length}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: ArcticTheme.arcticBlue,
                                            ),
                                      ),
                                      const Icon(
                                        Icons.person_outline,
                                        size: 16,
                                        color: ArcticTheme.arcticTextSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ],
                      );
                    },
                    loading: () => const ArcticShimmer(count: 2),
                    error: (e, _) => ErrorCard(
                      exception: e is AppException
                          ? e
                          : NetworkException.syncFailed(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stale Shared Installs — admin cleanup card
                  staleAggregates.when(
                    data: (staleList) {
                      if (staleList.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.staleSharedInstalls,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          ArcticCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      color: ArcticTheme.arcticWarning,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        l.staleSharedInstallsDescription(
                                          staleList.length,
                                        ),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: FilledButton.tonal(
                                    onPressed: () async {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: Text(l.cleanUpConfirmTitle),
                                          content: Text(
                                            l.cleanUpConfirmMessage(
                                              staleList.length,
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(false),
                                              child: Text(l.cancel),
                                            ),
                                            FilledButton(
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(true),
                                              child: Text(l.cleanUpStale),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirmed != true) return;
                                      final repo = ref.read(
                                        jobRepositoryProvider,
                                      );
                                      for (final agg in staleList) {
                                        await repo.archiveStaleSharedInstall(
                                          agg.groupKey,
                                        );
                                      }
                                      ref.invalidate(
                                        staleSharedAggregatesProvider,
                                      );
                                      if (!context.mounted) return;
                                      AppFeedback.success(
                                        context,
                                        message: l.staleCleanUpSuccess,
                                      );
                                    },
                                    child: Text(l.cleanUpStale),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (e, _) => ErrorCard(
                      exception: e is AppException
                          ? e
                          : NetworkException.syncFailed(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashCard extends StatelessWidget {
  const _DashCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 156;
        final iconBoxSize = isCompact ? 38.0 : 44.0;
        final iconSize = isCompact ? 18.0 : 22.0;
        final gap = isCompact ? 8.0 : 12.0;

        return ArcticCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.all(isCompact ? 12 : 16),
          onTap: onTap,
          child: Row(
            children: [
              Container(
                width: iconBoxSize,
                height: iconBoxSize,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: iconSize),
              ),
              SizedBox(width: gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      alignment: AlignmentDirectional.centerStart,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: color,
                              fontSize: Responsive.scaledFontSize(
                                context,
                                isCompact ? 15 : 16,
                              ),
                            ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: isCompact ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onTap != null && !isCompact)
                const Icon(
                  Icons.chevron_right,
                  color: ArcticTheme.arcticTextSecondary,
                ),
            ],
          ),
        );
      },
    );
  }
}
