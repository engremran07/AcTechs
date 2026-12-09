import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ac_techs/core/widgets/shell_menu_button.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/money/presentation/ledger_entry_sheet.dart';
import 'package:ac_techs/features/money/presentation/ledger_entry_tile.dart';
import 'package:ac_techs/features/money/presentation/ledger_summary_card.dart';
import 'package:ac_techs/features/money/providers/ledger_providers.dart';
import 'package:ac_techs/features/money/utils/ledger_summary.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Shown when a day stream fails with something other than an [AppException]
/// (the repositories normally map every failure). Mirrors the repository's
/// load-failed wording.
const AppException _ledgerLoadFailed = ExpenseException(
  'ledger_load_failed',
  "Couldn't load your entries. Please check your connection and try again.",
  'آپ کے اندراجات لوڈ نہیں ہو سکے۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
  'تعذر تحميل الإدخالات. تحقق من اتصالك وحاول مرة أخرى.',
);

/// Money tab root — the owner's personal daily cash ledger (In / Out).
///
/// No approvals and no settlement: entries save directly to the owner's own
/// `expenses` / `earnings` collections.
class DailyInOutScreen extends ConsumerStatefulWidget {
  const DailyInOutScreen({super.key, this.selectedDate});

  /// Optional `/money?date=yyyy-MM-dd` deep-link target; defaults to today.
  final DateTime? selectedDate;

  @override
  ConsumerState<DailyInOutScreen> createState() => _DailyInOutScreenState();
}

class _DailyInOutScreenState extends ConsumerState<DailyInOutScreen> {
  @override
  void initState() {
    super.initState();
    final selected = widget.selectedDate;
    if (selected != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(ledgerDateProvider.notifier).state = DateTime(
          selected.year,
          selected.month,
          selected.day,
        );
      });
    }
  }

  String get _locale => Localizations.localeOf(context).languageCode;

  void _invalidateDay() {
    final day = ref.read(ledgerDateProvider);
    ref.invalidate(dayEarningsProvider(day));
    ref.invalidate(dayExpensesProvider(day));
  }

  Future<void> _addEntry({required bool isEarning}) async {
    final day = ref.read(ledgerDateProvider);
    final draft = await showLedgerEntrySheet(
      context,
      isEarning: isEarning,
      initialDate: day,
    );
    if (draft == null || !mounted) return;
    try {
      if (isEarning) {
        await ref
            .read(earningRepositoryProvider)
            .add(
              EarningModel(
                category: draft.category,
                amount: draft.amount,
                note: draft.note,
                date: draft.date,
              ),
            );
      } else {
        await ref
            .read(expenseRepositoryProvider)
            .add(
              ExpenseModel(
                category: draft.category,
                amount: draft.amount,
                note: draft.note,
                expenseType: draft.expenseType,
                date: draft.date,
              ),
            );
      }
      if (mounted) {
        AppFeedback.success(context, message: context.l10n.entriesSaved);
      }
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(_locale));
    }
  }

  Future<void> _editEarning(EarningModel earning) async {
    final draft = await showLedgerEntrySheet(
      context,
      isEarning: true,
      isEdit: true,
      initialDate: earning.date ?? ref.read(ledgerDateProvider),
      initialCategory: earning.category,
      initialAmount: earning.amount,
      initialNote: earning.note,
    );
    if (draft == null || !mounted) return;
    try {
      await ref
          .read(earningRepositoryProvider)
          .update(
            earning.copyWith(
              category: draft.category,
              amount: draft.amount,
              note: draft.note,
              date: draft.date,
            ),
          );
      if (mounted) {
        AppFeedback.success(context, message: context.l10n.entryUpdated);
      }
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(_locale));
    }
  }

  Future<void> _editExpense(ExpenseModel expense) async {
    final draft = await showLedgerEntrySheet(
      context,
      isEarning: false,
      isEdit: true,
      initialDate: expense.date ?? ref.read(ledgerDateProvider),
      initialCategory: expense.category,
      initialAmount: expense.amount,
      initialNote: expense.note,
      initialExpenseType: expense.expenseType,
    );
    if (draft == null || !mounted) return;
    try {
      await ref
          .read(expenseRepositoryProvider)
          .update(
            expense.copyWith(
              category: draft.category,
              amount: draft.amount,
              note: draft.note,
              expenseType: draft.expenseType,
              date: draft.date,
            ),
          );
      if (mounted) {
        AppFeedback.success(context, message: context.l10n.entryUpdated);
      }
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(_locale));
    }
  }

  Future<void> _archiveEarning(String id) {
    final repo = ref.read(earningRepositoryProvider);
    return _archive(id: id, archive: repo.archive, restore: repo.restore);
  }

  Future<void> _archiveExpense(String id) {
    final repo = ref.read(expenseRepositoryProvider);
    return _archive(id: id, archive: repo.archive, restore: repo.restore);
  }

  Future<void> _archive({
    required String id,
    required Future<void> Function(String id) archive,
    required Future<void> Function(String id) restore,
  }) async {
    final l = context.l10n;
    try {
      await archive(id);
      if (!mounted) return;
      AppFeedback.undo(
        context,
        message: l.entryDeleted,
        undoLabel: l.undo,
        onUndo: () => _restore(restore, id),
      );
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(_locale));
    }
  }

  Future<void> _restore(
    Future<void> Function(String id) restore,
    String id,
  ) async {
    try {
      await restore(id);
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(_locale));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final today = ref.watch(ledgerTodayProvider);
    final day = ref.watch(ledgerDateProvider);
    final earningsAsync = ref.watch(dayEarningsProvider(day));
    final expensesAsync = ref.watch(dayExpensesProvider(day));

    return Scaffold(
      appBar: AppBar(
        leading: const ShellMenuButton(),
        title: Text(l.inOut),
        actions: [
          IconButton(
            icon: const Icon(Icons.ac_unit_rounded),
            tooltip: l.acInstallations,
            onPressed: () => context.push('/installs'),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            tooltip: l.monthlySummary,
            onPressed: () => context.push('/summary'),
          ),
        ],
      ),
      body: SafeArea(
        child: ArcticRefreshIndicator(
          onRefresh: () async => _invalidateDay(),
          child: ListView(
            padding: AppScaffoldBody.listPadding(
              context,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            ),
            children: [
              _DayNavigator(
                day: day,
                today: today,
                onChanged: (value) =>
                    ref.read(ledgerDateProvider.notifier).state = value,
              ),
              ..._entrySections(earningsAsync, expensesAsync),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _entrySections(
    AsyncValue<List<EarningModel>> earningsAsync,
    AsyncValue<List<ExpenseModel>> expensesAsync,
  ) {
    final l = context.l10n;
    if (earningsAsync.isLoading || expensesAsync.isLoading) {
      return const [ArcticShimmer(count: 4)];
    }
    final error = earningsAsync.error ?? expensesAsync.error;
    if (error != null) {
      return [
        ErrorCard(
          exception: error is AppException ? error : _ledgerLoadFailed,
          locale: _locale,
          onRetry: _invalidateDay,
        ),
      ];
    }
    final earnings = earningsAsync.value ?? const <EarningModel>[];
    final expenses = expensesAsync.value ?? const <ExpenseModel>[];
    final summary = LedgerSummary.from(expenses, earnings);
    return [
      LedgerSummaryCard(totalIn: summary.totalIn, totalOut: summary.totalOut),
      _SectionHeader(
        title: l.inEarned,
        icon: Icons.arrow_downward_rounded,
        color: ArcticTheme.arcticSuccess,
        actionLabel: l.addEarning,
        onAdd: () => _addEntry(isEarning: true),
      ),
      for (final earning in earnings)
        LedgerEntryTile(
          id: earning.id,
          isEarning: true,
          category: earning.category,
          amount: earning.amount,
          note: earning.note,
          technicianName: earning.technicianName,
          onEdit: () => _editEarning(earning),
          onArchive: () => _archiveEarning(earning.id),
        ),
      _SectionHeader(
        title: l.outSpent,
        icon: Icons.arrow_upward_rounded,
        color: ArcticTheme.arcticError,
        actionLabel: l.addExpense,
        onAdd: () => _addEntry(isEarning: false),
      ),
      for (final expense in expenses)
        LedgerEntryTile(
          id: expense.id,
          isEarning: false,
          category: expense.category,
          amount: expense.amount,
          note: expense.note,
          isHome: expense.isHome,
          technicianName: expense.technicianName,
          onEdit: () => _editExpense(expense),
          onArchive: () => _archiveExpense(expense.id),
        ),
      if (earnings.isEmpty && expenses.isEmpty) const _EmptyDayCard(),
    ];
  }
}

class _DayNavigator extends StatelessWidget {
  const _DayNavigator({
    required this.day,
    required this.today,
    required this.onChanged,
  });

  final DateTime day;
  final DateTime today;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: day.isAfter(today) ? today : day,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked == null) return;
    onChanged(DateTime(picked.year, picked.month, picked.day));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isToday = DateUtils.isSameDay(day, today);
    return ArcticCard(
      margin: const EdgeInsets.only(bottom: ArcticSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: ArcticSpacing.sm,
        vertical: ArcticSpacing.xs,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () =>
                onChanged(DateTime(day.year, day.month, day.day - 1)),
            icon: Icon(
              isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
            ),
          ),
          Expanded(
            child: InkWell(
              borderRadius: ArcticRadius.smAll,
              onTap: () => _pick(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: ArcticSpacing.xs),
                child: Column(
                  children: [
                    Text(
                      isToday ? l.today : AppFormatters.date(day),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (isToday)
                      Text(
                        AppFormatters.date(day),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: ArcticTheme.arcticTextSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: day.isBefore(today)
                ? () => onChanged(DateTime(day.year, day.month, day.day + 1))
                : null,
            icon: Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.color,
    required this.actionLabel,
    required this.onAdd,
  });

  final String title;
  final IconData icon;
  final Color color;
  final String actionLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: ArcticSpacing.sm,
        bottom: ArcticSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: ArcticSpacing.sm),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _EmptyDayCard extends StatelessWidget {
  const _EmptyDayCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final card = ArcticCard(
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_rounded,
            color: ArcticTheme.arcticTextSecondary,
            size: 48,
          ),
          const SizedBox(height: ArcticSpacing.md),
          Text(
            l.noEntriesToday,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: ArcticTheme.arcticTextSecondary,
            ),
          ),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            l.addFirstEntry,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: ArcticTheme.arcticTextSecondary,
            ),
          ),
        ],
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return card;
    return card.animate().fadeIn(duration: 220.ms);
  }
}
