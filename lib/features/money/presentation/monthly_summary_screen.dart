import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/excel_export.dart';
import 'package:ac_techs/core/services/pdf_export_service.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/money/presentation/ledger_breakdown_card.dart';
import 'package:ac_techs/features/money/presentation/month_navigator.dart';
import 'package:ac_techs/features/money/providers/ledger_providers.dart';
import 'package:ac_techs/features/money/utils/ledger_summary.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Read-only month overview of the owner's cash ledger: In/Out totals, net
/// position, per-category breakdowns, AC installs by type, and PDF/Excel
/// export through the existing report services.
class MonthlySummaryScreen extends ConsumerStatefulWidget {
  const MonthlySummaryScreen({super.key});

  @override
  ConsumerState<MonthlySummaryScreen> createState() =>
      _MonthlySummaryScreenState();
}

class _MonthlySummaryScreenState extends ConsumerState<MonthlySummaryScreen> {
  DateTime? _month;
  bool _exporting = false;

  String get _locale => Localizations.localeOf(context).languageCode;

  DateTime _resolvedMonth(DateTime today) =>
      _month ?? DateTime(today.year, today.month);

  void _invalidateMonth(DateTime month) {
    ref.invalidate(monthEarningsProvider(month));
    ref.invalidate(monthExpensesProvider(month));
    ref.invalidate(monthInstallsProvider(month));
  }

  Future<void> _export(
    DateTime month,
    List<EarningModel> earnings,
    List<ExpenseModel> expenses,
    List<AcInstallModel> installs, {
    required bool asExcel,
  }) async {
    final l = context.l10n;
    final languageCode = _locale;
    setState(() => _exporting = true);
    try {
      if (asExcel) {
        await ExcelExport.exportInOutToExcel(
          earnings: earnings,
          expenses: expenses,
          reportDate: month,
          acInstalls: installs,
          language: ExcelLanguage.fromCode(languageCode),
        );
      } else {
        await PdfExportService.shareInOutReport(
          earnings: earnings,
          expenses: expenses,
          installs: installs,
          date: month,
          monthly: true,
          fileName: 'in-out-${AppFormatters.monthToken(month)}.pdf',
          language: ReportLanguage.fromCode(languageCode),
        );
      }
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(languageCode));
    } on Exception {
      if (mounted) AppFeedback.error(context, message: l.couldNotExport);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final today = ref.watch(ledgerTodayProvider);
    final month = _resolvedMonth(today);
    final earningsAsync = ref.watch(monthEarningsProvider(month));
    final expensesAsync = ref.watch(monthExpensesProvider(month));
    final installsAsync = ref.watch(monthInstallsProvider(month));

    final loaded =
        earningsAsync.hasValue &&
        expensesAsync.hasValue &&
        installsAsync.hasValue;
    final earnings = earningsAsync.value ?? const <EarningModel>[];
    final expenses = expensesAsync.value ?? const <ExpenseModel>[];
    final installs = installsAsync.value ?? const <AcInstallModel>[];
    final hasData =
        loaded &&
        (earnings.isNotEmpty || expenses.isNotEmpty || installs.isNotEmpty);
    final canExport = hasData && !_exporting;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.monthlySummary),
        actions: [
          IconButton(
            icon: _exporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf_outlined),
            tooltip: l.exportPdf,
            onPressed: canExport
                ? () => _export(
                    month,
                    earnings,
                    expenses,
                    installs,
                    asExcel: false,
                  )
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.table_view_rounded),
            tooltip: l.exportExcel,
            onPressed: canExport
                ? () => _export(
                    month,
                    earnings,
                    expenses,
                    installs,
                    asExcel: true,
                  )
                : null,
          ),
        ],
      ),
      body: SafeArea(
        child: ArcticRefreshIndicator(
          onRefresh: () async => _invalidateMonth(month),
          child: ListView(
            padding: AppScaffoldBody.listPadding(
              context,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            ),
            children: [
              MonthNavigator(
                month: month,
                latestMonth: DateTime(today.year, today.month),
                onChanged: (value) => setState(() => _month = value),
              ),
              ..._content(month, earningsAsync, expensesAsync, installsAsync),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(
    DateTime month,
    AsyncValue<List<EarningModel>> earningsAsync,
    AsyncValue<List<ExpenseModel>> expensesAsync,
    AsyncValue<List<AcInstallModel>> installsAsync,
  ) {
    final l = context.l10n;
    if (earningsAsync.isLoading ||
        expensesAsync.isLoading ||
        installsAsync.isLoading) {
      return const [ArcticShimmer(count: 4)];
    }
    final error =
        earningsAsync.error ?? expensesAsync.error ?? installsAsync.error;
    if (error != null) {
      return [
        ErrorCard(
          exception: error is AppException
              ? error
              : EarningException.updateFailed(),
          locale: _locale,
          onRetry: () => _invalidateMonth(month),
        ),
      ];
    }
    final earnings = earningsAsync.value ?? const <EarningModel>[];
    final expenses = expensesAsync.value ?? const <ExpenseModel>[];
    final installs = installsAsync.value ?? const <AcInstallModel>[];
    final summary = LedgerSummary.from(expenses, earnings);
    if (summary.inCount == 0 && summary.outCount == 0 && installs.isEmpty) {
      return [
        ArcticCard(
          child: Column(
            children: [
              const Icon(
                Icons.insights_rounded,
                color: ArcticTheme.arcticTextSecondary,
                size: 48,
              ),
              const SizedBox(height: ArcticSpacing.md),
              Text(
                l.noDataForPeriod,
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
      _TotalsCard(summary: summary),
      if (summary.totalIn > 0 || summary.totalOut > 0)
        _MonthChartCard(summary: summary),
      if (summary.inByCategory.isNotEmpty)
        LedgerBreakdownCard(
          title: l.earningsBreakdown,
          amounts: summary.inByCategory,
          color: ArcticTheme.arcticSuccess,
        ),
      if (summary.outByCategory.isNotEmpty)
        LedgerBreakdownCard(
          title: l.expensesBreakdown,
          amounts: summary.outByCategory,
          color: ArcticTheme.arcticError,
        ),
      if (installs.isNotEmpty) _InstallsByTypeCard(installs: installs),
    ];
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.summary});

  final LedgerSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final netColor = summary.net >= 0
        ? ArcticTheme.arcticSuccess
        : ArcticTheme.arcticError;
    return ArcticCard(
      margin: const EdgeInsets.only(bottom: ArcticSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TotalRow(
            label: l.earningsIn,
            value: summary.totalIn,
            color: ArcticTheme.arcticSuccess,
          ),
          _TotalRow(
            label: l.expensesOut,
            value: summary.totalOut,
            color: ArcticTheme.arcticError,
          ),
          _TotalRow(
            label: l.workExpenses,
            value: summary.workOut,
            color: ArcticTheme.arcticTextSecondary,
            dense: true,
          ),
          _TotalRow(
            label: l.homeExpenses,
            value: summary.homeOut,
            color: ArcticTheme.arcticTextSecondary,
            dense: true,
          ),
          const Divider(height: ArcticSpacing.lg),
          _TotalRow(
            label: l.netProfit,
            value: summary.net,
            color: netColor,
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    required this.color,
    this.dense = false,
    this.bold = false,
  });

  final String label;
  final double value;
  final Color color;
  final bool dense;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = dense
        ? theme.textTheme.bodySmall?.copyWith(
            color: ArcticTheme.arcticTextSecondary,
          )
        : theme.textTheme.bodyLarge;
    final valueStyle =
        (dense
                ? theme.textTheme.bodySmall
                : bold
                ? theme.textTheme.titleMedium
                : theme.textTheme.bodyLarge)
            ?.copyWith(
              color: color,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
            );
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: dense ? ArcticSpacing.lg : 0,
        bottom: ArcticSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          Text(AppFormatters.currency(value), style: valueStyle),
        ],
      ),
    );
  }
}

class _MonthChartCard extends StatelessWidget {
  const _MonthChartCard({required this.summary});

  final LedgerSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final net = summary.net;
    final labels = [l.earned, l.spent, l.netProfit];
    var maxY = summary.totalIn;
    if (summary.totalOut > maxY) maxY = summary.totalOut;
    if (net.abs() > maxY) maxY = net.abs();
    maxY = maxY <= 0 ? 1 : maxY * 1.2;

    BarChartGroupData group(int x, double y, Color color) => BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 22,
          borderRadius: ArcticRadius.smAll,
        ),
      ],
    );

    return ArcticCard(
      margin: const EdgeInsets.only(bottom: ArcticSpacing.md),
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            minY: net < 0 ? net * 1.2 : 0,
            barGroups: [
              group(0, summary.totalIn, ArcticTheme.arcticSuccess),
              group(1, summary.totalOut, ArcticTheme.arcticError),
              group(
                2,
                net,
                net >= 0 ? ArcticTheme.arcticBlue : ArcticTheme.arcticWarning,
              ),
            ],
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            barTouchData: const BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(),
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= labels.length) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        labels[index],
                        style: theme.textTheme.bodySmall,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InstallsByTypeCard extends StatelessWidget {
  const _InstallsByTypeCard({required this.installs});

  final List<AcInstallModel> installs;

  int _sum(int Function(AcInstallModel install) pick) =>
      installs.fold(0, (acc, install) => acc + pick(install));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final rows = <(String, int, int)>[
      (l.splitAcLabel, _sum((i) => i.splitShare), _sum((i) => i.splitTotal)),
      (l.windowAcLabel, _sum((i) => i.windowShare), _sum((i) => i.windowTotal)),
      (
        l.freestandingAcLabel,
        _sum((i) => i.freestandingShare),
        _sum((i) => i.freestandingTotal),
      ),
    ];
    final shareUnits = rows.fold(0, (acc, row) => acc + row.$2);
    final totalUnits = rows.fold(0, (acc, row) => acc + row.$3);
    return ArcticCard(
      margin: const EdgeInsets.only(bottom: ArcticSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.installationsByType, style: theme.textTheme.titleMedium),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            '${l.yourShare} / ${l.totalOnInvoice}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: ArcticTheme.arcticTextSecondary,
            ),
          ),
          const SizedBox(height: ArcticSpacing.md),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: ArcticSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(row.$1, style: theme.textTheme.bodyMedium),
                  ),
                  Text(
                    '${row.$2}/${row.$3}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: ArcticSpacing.lg),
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
