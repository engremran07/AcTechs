import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/category_translator.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/money/presentation/install_card.dart';
import 'package:ac_techs/features/money/presentation/install_entry_sheet.dart';
import 'package:ac_techs/features/money/presentation/month_navigator.dart';
import 'package:ac_techs/features/money/providers/ledger_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// The owner's AC installation log — unit counts per day or per month
/// (invoice total vs the share personally installed), kept separately from
/// the cash ledger.
class AcInstallationsScreen extends ConsumerStatefulWidget {
  const AcInstallationsScreen({super.key});

  @override
  ConsumerState<AcInstallationsScreen> createState() =>
      _AcInstallationsScreenState();
}

class _AcInstallationsScreenState extends ConsumerState<AcInstallationsScreen> {
  bool _monthView = false;
  DateTime? _month;

  String get _locale => Localizations.localeOf(context).languageCode;

  DateTime _resolvedMonth(DateTime today) =>
      _month ?? DateTime(today.year, today.month);

  void _invalidateInstalls() {
    final today = ref.read(ledgerTodayProvider);
    ref.invalidate(dayInstallsProvider(today));
    ref.invalidate(monthInstallsProvider);
  }

  Future<void> _addInstall() async {
    final today = ref.read(ledgerTodayProvider);
    final month = _resolvedMonth(today);
    final viewingCurrentMonth =
        month.year == today.year && month.month == today.month;
    final draft = await showInstallEntrySheet(
      context,
      initialDate: _monthView && !viewingCurrentMonth
          ? DateTime(month.year, month.month)
          : today,
    );
    if (draft == null || !mounted) return;
    try {
      await ref
          .read(acInstallRepositoryProvider)
          .add(
            AcInstallModel(
              splitTotal: draft.splitTotal,
              splitShare: draft.splitShare,
              windowTotal: draft.windowTotal,
              windowShare: draft.windowShare,
              freestandingTotal: draft.freestandingTotal,
              freestandingShare: draft.freestandingShare,
              note: draft.note,
              date: draft.date,
            ),
          );
      if (!mounted) return;
      _invalidateInstalls();
      AppFeedback.success(context, message: context.l10n.installationsLogged);
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(_locale));
    }
  }

  Future<void> _editInstall(AcInstallModel install) async {
    final today = ref.read(ledgerTodayProvider);
    final draft = await showInstallEntrySheet(
      context,
      initialDate: today,
      initial: install,
    );
    if (draft == null || !mounted) return;
    try {
      await ref
          .read(acInstallRepositoryProvider)
          .update(
            install.copyWith(
              splitTotal: draft.splitTotal,
              splitShare: draft.splitShare,
              windowTotal: draft.windowTotal,
              windowShare: draft.windowShare,
              freestandingTotal: draft.freestandingTotal,
              freestandingShare: draft.freestandingShare,
              note: draft.note,
              date: draft.date,
            ),
          );
      if (!mounted) return;
      _invalidateInstalls();
      AppFeedback.success(context, message: context.l10n.entryUpdated);
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(_locale));
    }
  }

  Future<void> _archiveInstall(AcInstallModel install) async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteInstallRecord),
        content: Text(l.deleteWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ArcticTheme.arcticError,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(acInstallRepositoryProvider).archive(install.id);
      if (!mounted) return;
      _invalidateInstalls();
      AppFeedback.undo(
        context,
        message: l.entryDeleted,
        undoLabel: l.undo,
        onUndo: () => _restoreInstall(install.id),
      );
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(_locale));
    }
  }

  Future<void> _restoreInstall(String id) async {
    try {
      await ref.read(acInstallRepositoryProvider).restore(id);
      if (mounted) _invalidateInstalls();
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(_locale));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final today = ref.watch(ledgerTodayProvider);
    final month = _resolvedMonth(today);
    final installsAsync = _monthView
        ? ref.watch(monthInstallsProvider(month))
        : ref.watch(dayInstallsProvider(today));
    final jobsAsync = _monthView
        ? ref.watch(
            jobRangeProvider(
              JobQuery(
                from: month,
                to: DateTime(month.year, month.month + 1),
                status: JobStatus.completed,
              ),
            ),
          )
        : ref.watch(dayJobsProvider(today));
    final completedJobs = [
      for (final job in jobsAsync.value ?? const <JobModel>[])
        if (job.isCompleted) job,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.acInstallations)),
      floatingActionButton: FloatingActionButton(
        onPressed: _addInstall,
        tooltip: l.logAcInstallations,
        child: const Icon(Icons.add_rounded),
      ),
      floatingActionButtonLocation: ShellFabLocation(
        ShellInsets.of(context).bottomInset,
      ),
      body: SafeArea(
        child: ArcticRefreshIndicator(
          onRefresh: () async => _invalidateInstalls(),
          child: ListView(
            padding: AppScaffoldBody.listPadding(
              context,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            ),
            children: [
              Center(
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(l.today),
                      icon: const Icon(Icons.today_rounded),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text(l.thisMonth),
                      icon: const Icon(Icons.calendar_month_rounded),
                    ),
                  ],
                  selected: {_monthView},
                  onSelectionChanged: (selection) =>
                      setState(() => _monthView = selection.first),
                ),
              ),
              const SizedBox(height: ArcticSpacing.md),
              if (_monthView)
                MonthNavigator(
                  month: month,
                  latestMonth: DateTime(today.year, today.month),
                  onChanged: (value) => setState(() => _month = value),
                ),
              ..._records(installsAsync),
              if (completedJobs.isNotEmpty)
                _JobsDerivedCard(jobs: completedJobs),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _records(AsyncValue<List<AcInstallModel>> installsAsync) {
    final l = context.l10n;
    if (installsAsync.isLoading) return const [ArcticShimmer(count: 3)];
    final error = installsAsync.error;
    if (error != null) {
      return [
        ErrorCard(
          exception: error is AppException
              ? error
              : AcInstallException.updateFailed(),
          locale: _locale,
          onRetry: _invalidateInstalls,
        ),
      ];
    }
    final installs = installsAsync.value ?? const <AcInstallModel>[];
    if (installs.isEmpty) {
      return [
        ArcticCard(
          child: Column(
            children: [
              const Icon(
                Icons.ac_unit_rounded,
                color: ArcticTheme.arcticTextSecondary,
                size: 48,
              ),
              const SizedBox(height: ArcticSpacing.md),
              Text(
                _monthView ? l.noDataForPeriod : l.noEntriesToday,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: ArcticTheme.arcticTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ];
    }
    return [
      _InstallTotalsCard(installs: installs),
      for (final install in installs)
        InstallCard(
          install: install,
          onEdit: () => _editInstall(install),
          onArchive: () => _archiveInstall(install),
        ),
    ];
  }
}

class _JobsDerivedCard extends StatelessWidget {
  const _JobsDerivedCard({required this.jobs});

  final List<JobModel> jobs;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final byType = <String, int>{};
    for (final job in jobs) {
      for (final entry in job.unitsByType.entries) {
        byType[entry.key] = (byType[entry.key] ?? 0) + entry.value;
      }
    }
    final total = byType.values.fold(0, (acc, count) => acc + count);
    return ArcticCard(
      margin: const EdgeInsets.only(top: ArcticSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.task_alt_rounded,
                color: ArcticTheme.arcticBlue,
                size: 20,
              ),
              const SizedBox(width: ArcticSpacing.sm),
              Expanded(
                child: Text(
                  l.installsFromJobsTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.md),
          Wrap(
            spacing: ArcticSpacing.sm,
            runSpacing: ArcticSpacing.sm,
            children: [
              for (final entry in byType.entries)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ArcticSpacing.md,
                    vertical: ArcticSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: ArcticTheme.arcticBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${translateCategory(entry.key, l)}: ${entry.value}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: ArcticTheme.arcticBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.sm),
          Text(
            l.installsFromJobsTotal(total),
            style: theme.textTheme.bodySmall?.copyWith(
              color: ArcticTheme.arcticTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _InstallTotalsCard extends StatelessWidget {
  const _InstallTotalsCard({required this.installs});

  final List<AcInstallModel> installs;

  int _sum(int Function(AcInstallModel install) pick) =>
      installs.fold(0, (acc, install) => acc + pick(install));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final splitShare = _sum((i) => i.splitShare);
    final splitTotal = _sum((i) => i.splitTotal);
    final windowShare = _sum((i) => i.windowShare);
    final windowTotal = _sum((i) => i.windowTotal);
    final freestandingShare = _sum((i) => i.freestandingShare);
    final freestandingTotal = _sum((i) => i.freestandingTotal);
    final shareUnits = splitShare + windowShare + freestandingShare;
    final totalUnits = splitTotal + windowTotal + freestandingTotal;
    return ArcticCard(
      margin: const EdgeInsets.only(bottom: ArcticSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.installStatsTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            '${l.yourShare} / ${l.totalOnInvoice}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: ArcticTheme.arcticTextSecondary,
            ),
          ),
          const SizedBox(height: ArcticSpacing.md),
          Wrap(
            spacing: ArcticSpacing.sm,
            runSpacing: ArcticSpacing.sm,
            children: [
              _TotalsChip(
                label: l.splitAcLabel,
                share: splitShare,
                total: splitTotal,
              ),
              _TotalsChip(
                label: l.windowAcLabel,
                share: windowShare,
                total: windowTotal,
              ),
              _TotalsChip(
                label: l.freestandingAcLabel,
                share: freestandingShare,
                total: freestandingTotal,
              ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.invoiceUnitsLabel(totalUnits),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ArcticTheme.arcticTextSecondary,
                  ),
                ),
              ),
              Text(
                '${l.yourShare}: $shareUnits',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: ArcticTheme.arcticBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TotalsChip extends StatelessWidget {
  const _TotalsChip({
    required this.label,
    required this.share,
    required this.total,
  });

  final String label;
  final int share;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ArcticSpacing.md,
        vertical: ArcticSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: ArcticTheme.arcticBlue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $share/$total',
        style: theme.textTheme.bodySmall?.copyWith(
          color: ArcticTheme.arcticBlue,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
