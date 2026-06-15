import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/secure_screen.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/core/utils/whatsapp_launcher.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/admin/providers/admin_providers.dart';
import 'package:ac_techs/features/admin/providers/company_providers.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/jobs/presentation/monthly_statement_screen.dart';
import 'package:ac_techs/features/jobs/utils/settlement_breakdown.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

class InvoiceSettlementsScreen extends ConsumerStatefulWidget {
  const InvoiceSettlementsScreen({super.key});

  @override
  ConsumerState<InvoiceSettlementsScreen> createState() =>
      _InvoiceSettlementsScreenState();
}

class _InvoiceSettlementsScreenState
    extends ConsumerState<InvoiceSettlementsScreen> {
  static const String _scopePending = 'pending';
  static const String _scopeHistory = 'history';

  final Set<String> _selected = <String>{};
  String _search = '';
  String _scope = _scopePending;
  DateTimeRange? _dateRange;
  bool _isProcessing = false;
  String _companyFilter = '__all__';
  String _techFilter = '__all__';

  @override
  void initState() {
    super.initState();
    // STK-001: prevent screenshots of settlement data during screen sharing
    SecureScreen.enable();
  }

  @override
  void dispose() {
    SecureScreen.disable();
    super.dispose();
  }

  List<JobModel> _filterJobs(List<JobModel> jobs) {
    return jobs
        .where((job) {
          final matchesSearch = _search.trim().isEmpty
              ? true
              : [
                  job.invoiceNumber,
                  job.clientName,
                  job.techName,
                  job.companyName,
                ].join(' ').toLowerCase().contains(_search.toLowerCase());
          final matchesDate =
              _dateRange == null ||
              (job.date != null &&
                  !job.date!.isBefore(_dateRange!.start) &&
                  !job.date!.isAfter(
                    DateTime(
                      _dateRange!.end.year,
                      _dateRange!.end.month,
                      _dateRange!.end.day,
                      23,
                      59,
                      59,
                    ),
                  ));
          final matchesCompany =
              _companyFilter == '__all__' || job.companyId == _companyFilter;
          final matchesTech =
              _techFilter == '__all__' || job.techId == _techFilter;
          return matchesSearch && matchesDate && matchesCompany && matchesTech;
        })
        .toList(growable: false);
  }

  Future<String?> _promptNote(
    BuildContext context,
    String title,
    String hint,
  ) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(AppLocalizations.of(context)!.save),
          ),
        ],
      ),
    );
    controller.dispose();
    return value;
  }

  Future<({double amount, String paymentMethod, String note})?>
  _promptSettlementPaymentDetails(
    BuildContext context, {
    SettlementBreakdown? breakdown,
    String? techName,
    DateTime? month,
    int jobCount = 0,
  }) async {
    final l = AppLocalizations.of(context)!;
    final amountController = TextEditingController();
    final methodController = TextEditingController();
    final noteController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final value =
        await showDialog<({double amount, String paymentMethod, String note})>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l.markAsPaid),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (breakdown != null) ...[  
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (techName != null)
                            Text(
                              techName,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          if (month != null)
                            Text(
                              AppFormatters.monthLabel(l, month),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: ArcticTheme.arcticTextSecondary,
                                  ),
                            ),
                          const SizedBox(height: 6),
                          Text(
                            [
                              if (breakdown.splitUnits > 0)
                                '${l.splits}: ${breakdown.splitUnits}',
                              if (breakdown.windowUnits > 0)
                                '${l.windowAc}: ${breakdown.windowUnits}',
                              if (breakdown.freestandingUnits > 0)
                                '${l.standing}: ${breakdown.freestandingUnits}',
                              if (breakdown.bracketCount > 0)
                                '${l.acOutdoorBracket}: ${breakdown.bracketCount}',
                            ].join('  ·  '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (breakdown.deliveryAmount > 0)
                            Text(
                              '${l.deliveryCharge}: ${AppFormatters.currency(breakdown.deliveryAmount)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: ArcticTheme.arcticTextSecondary,
                                  ),
                            ),
                          const Divider(height: 12),
                          Text(
                            '${l.totalLabel}: ${AppFormatters.currency(breakdown.dueAmount)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: ArcticTheme.arcticSuccess,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: amountController,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: const [
                            WesternDigitsInputFormatter(),
                          ],
                          decoration:
                              InputDecoration(hintText: l.amountLabel),
                          validator: (value) {
                            final amount =
                                double.tryParse(value?.trim() ?? '') ?? 0;
                            return amount > 0 ? null : l.amountMustBePositive;
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: methodController,
                          decoration:
                              InputDecoration(hintText: l.paymentMethod),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? l.required
                              : null,
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: noteController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: l.settlementAdminNote,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l.cancel),
              ),
              FilledButton(
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  final amount =
                      double.tryParse(amountController.text.trim()) ?? 0;
                  Navigator.of(dialogContext).pop((
                    amount: amount,
                    paymentMethod: methodController.text.trim(),
                    note: noteController.text.trim(),
                  ));
                },
                child: Text(l.save),
              ),
            ],
          ),
        );

    amountController.dispose();
    methodController.dispose();
    noteController.dispose();
    return value;
  }

  Future<void> _markPaid(List<JobModel> selectedJobs) async {
    final l = AppLocalizations.of(context)!;
    if (selectedJobs.isEmpty) {
      AppFeedback.error(context, message: l.selectJobsFirst);
      return;
    }
    if (selectedJobs.map((job) => job.techId).toSet().length != 1) {
      AppFeedback.error(context, message: l.selectSameTechnicianJobs);
      return;
    }

    final breakdown = SettlementBreakdown.fromJobs(selectedJobs);
    final months = selectedJobs
        .where((j) => j.date != null)
        .map((j) => DateTime(j.date!.year, j.date!.month))
        .toSet();
    final settlementDetails = await _promptSettlementPaymentDetails(
      context,
      breakdown: breakdown,
      techName: selectedJobs.first.techName,
      month: months.length == 1 ? months.first : null,
      jobCount: selectedJobs.length,
    );
    if (!mounted) return;
    if (settlementDetails == null) return;
    final admin = ref.read(currentUserProvider).value;
    if (admin == null) return;

    setState(() => _isProcessing = true);
    try {
      await ref
          .read(jobRepositoryProvider)
          .markJobsAsPaid(
            selectedJobs.map((job) => job.id).toList(growable: false),
            admin.uid,
            adminNote: settlementDetails.note,
            amountPerJob: settlementDetails.amount,
            paymentMethod: settlementDetails.paymentMethod,
          );
      if (!mounted) return;
      AppFeedback.success(context, message: l.paymentMarkedForConfirmation);
      setState(() => _selected.clear());
    } on AppException catch (error) {
      if (!mounted) return;
      AppFeedback.error(
        context,
        message: error.message(Localizations.localeOf(context).languageCode),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _resubmit(List<JobModel> selectedJobs) async {
    final l = AppLocalizations.of(context)!;
    if (selectedJobs.isEmpty) {
      AppFeedback.error(context, message: l.selectJobsFirst);
      return;
    }
    final batchIds = selectedJobs
        .map((job) => job.settlementBatchId)
        .where((id) => id.trim().isNotEmpty)
        .toSet();
    if (batchIds.length != 1) {
      AppFeedback.error(context, message: l.selectSingleBatchToResubmit);
      return;
    }

    final note = await _promptNote(
      context,
      l.resubmitPayment,
      l.settlementAdminNote,
    );
    final admin = ref.read(currentUserProvider).value;
    if (admin == null) return;

    setState(() => _isProcessing = true);
    try {
      await ref
          .read(jobRepositoryProvider)
          .resubmitSettlementBatch(
            batchIds.first,
            admin.uid,
            adminNote: note ?? '',
          );
      if (!mounted) return;
      AppFeedback.success(context, message: l.paymentResubmitted);
      setState(() => _selected.clear());
    } on AppException catch (error) {
      if (!mounted) return;
      AppFeedback.error(
        context,
        message: error.message(Localizations.localeOf(context).languageCode),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _resolveDisputed(List<JobModel> selectedJobs) async {
    final l = AppLocalizations.of(context)!;
    if (selectedJobs.isEmpty) {
      AppFeedback.error(context, message: l.selectJobsFirst);
      return;
    }

    final batchIds = selectedJobs
        .map((job) => job.settlementBatchId)
        .where((id) => id.trim().isNotEmpty)
        .toSet();
    if (batchIds.length != 1) {
      AppFeedback.error(context, message: l.selectSingleBatchToResubmit);
      return;
    }

    final note = await _promptNote(
      context,
      l.paymentDisputed,
      l.settlementAdminNote,
    );
    final admin = ref.read(currentUserProvider).value;
    if (admin == null) return;

    setState(() => _isProcessing = true);
    try {
      await ref
          .read(jobRepositoryProvider)
          .resolveDisputedSettlement(
            batchIds.first,
            admin.uid,
            resolutionNote: note ?? '',
          );
      if (!mounted) return;
      AppFeedback.success(context, message: l.paymentConfirmedSuccess);
      setState(() => _selected.clear());
      ref.invalidate(adminSettlementHistoryProvider);
      ref.invalidate(settlementSummaryProvider);
    } on AppException catch (error) {
      if (!mounted) return;
      AppFeedback.error(
        context,
        message: error.message(Localizations.localeOf(context).languageCode),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  String _statusLabel(AppLocalizations l, JobSettlementStatus status) {
    switch (status) {
      case JobSettlementStatus.unpaid:
        return l.unpaid;
      case JobSettlementStatus.awaitingTechnician:
        return l.awaitingTechnicianConfirmation;
      case JobSettlementStatus.correctionRequired:
        return l.correctionRequired;
      case JobSettlementStatus.confirmed:
        return l.paymentConfirmed;
      case JobSettlementStatus.disputedFinal:
        return l.paymentDisputed;
    }
  }

  Color _statusColor(JobSettlementStatus status) {
    switch (status) {
      case JobSettlementStatus.unpaid:
        return ArcticTheme.arcticTextSecondary;
      case JobSettlementStatus.awaitingTechnician:
        return ArcticTheme.arcticWarning;
      case JobSettlementStatus.correctionRequired:
        return ArcticTheme.arcticError;
      case JobSettlementStatus.confirmed:
        return ArcticTheme.arcticSuccess;
      case JobSettlementStatus.disputedFinal:
        return ArcticTheme.arcticError;
    }
  }

  bool get _hasActiveFilters =>
      _companyFilter != '__all__' ||
      _techFilter != '__all__' ||
      _dateRange != null;

  List<_JobGroup> _groupJobs(List<JobModel> jobs) {
    final map = <String, _JobGroup>{};
    for (final job in jobs) {
      if (job.date == null) continue;
      final month = DateTime(job.date!.year, job.date!.month);
      final key = '${job.techId}|${month.year}-${month.month}';
      map.putIfAbsent(
        key,
        () => _JobGroup(techId: job.techId, techName: job.techName, month: month),
      ).jobs.add(job);
    }
    final groups = map.values.toList();
    groups.sort((a, b) {
      final mc = b.month.compareTo(a.month);
      return mc != 0 ? mc : a.techName.compareTo(b.techName);
    });
    return groups;
  }

  Future<void> _openFilterSheet(
    BuildContext context,
    List<CompanyModel> companies,
    List<UserModel> technicians,
    AppLocalizations l,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return _FilterSheet(
          initialCompany: _companyFilter,
          initialTech: _techFilter,
          initialDateRange: _dateRange,
          companies: companies,
          technicians: technicians,
          onApply: ({
            required String company,
            required String tech,
            required DateTimeRange? dateRange,
          }) {
            setState(() {
              _companyFilter = company;
              _techFilter = tech;
              _dateRange = dateRange;
              _selected.clear();
            });
          },
          onViewStatement: _techFilter == '__all__'
              ? null
              : () {
                  final tech = technicians
                      .where((t) => t.uid == _techFilter)
                      .firstOrNull;
                  if (tech == null) return;
                  Navigator.of(sheetContext).pop();
                  context.push(
                    '/admin/statement',
                    extra: MonthlyStatementArgs(
                      techId: tech.uid,
                      techName: tech.name,
                      month: DateTime.now(),
                      isAdminView: true,
                    ),
                  );
                },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final settlementsAsync = _scope == _scopeHistory
        ? ref.watch(adminSettlementHistoryProvider)
        : ref.watch(adminSettlementCandidatesProvider);
    final technicians = ref.watch(allTechniciansProvider).value ?? [];
    final companies =
        ref.watch(activeCompaniesProvider).value ?? const <CompanyModel>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.invoiceSettlements),
        actions: [
          settlementsAsync.whenOrNull(
                data: (_) => Badge(
                  isLabelVisible: _hasActiveFilters,
                  child: IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    tooltip: l.filter,
                    onPressed: () =>
                        _openFilterSheet(context, companies, technicians, l),
                  ),
                ),
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: SafeArea(
        child: settlementsAsync.when(
          data: (jobs) {
            final filtered = _filterJobs(jobs);
            final selectedJobs = filtered
                .where((job) => _selected.contains(job.id))
                .toList(growable: false);
            final payoutBreakdown = SettlementBreakdown.fromJobs(filtered);
            final canMarkPaid =
                selectedJobs.isNotEmpty &&
                selectedJobs.every((job) => job.isUnpaid);
            final canResubmit =
                selectedJobs.isNotEmpty &&
                selectedJobs.every((job) => job.isSettlementCorrectionRequired);
            final canResolveDisputed =
                selectedJobs.isNotEmpty &&
                selectedJobs.every((job) => job.isSettlementDisputedFinal);

            return Column(
              children: [
                // ── Scope tabs ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text(l.pending),
                        selected: _scope == _scopePending,
                        onSelected: (_) {
                          setState(() {
                            _scope = _scopePending;
                            _selected.clear();
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(l.history),
                        selected: _scope == _scopeHistory,
                        onSelected: (_) {
                          setState(() {
                            _scope = _scopeHistory;
                            _selected.clear();
                          });
                        },
                      ),
                      const Spacer(),
                      // Active-filter summary chips
                      if (_companyFilter != '__all__')
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 4),
                          child: InputChip(
                            label: Text(
                              companies
                                      .where((c) => c.id == _companyFilter)
                                      .firstOrNull
                                      ?.name ??
                                  '',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            visualDensity: VisualDensity.compact,
                            onDeleted: () => setState(() {
                              _companyFilter = '__all__';
                              _selected.clear();
                            }),
                          ),
                        ),
                      if (_techFilter != '__all__')
                        InputChip(
                          label: Text(
                            technicians
                                    .where((t) => t.uid == _techFilter)
                                    .firstOrNull
                                    ?.name
                                    .split(' ')
                                    .first ??
                                '',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          visualDensity: VisualDensity.compact,
                          onDeleted: () => setState(() {
                            _techFilter = '__all__';
                            _selected.clear();
                          }),
                        ),
                    ],
                  ),
                ),

                // ── Search bar ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 0),
                  child: ArcticSearchBar(
                    hint: l.searchByTechClientInvoice,
                    onChanged: (value) => setState(() => _search = value),
                  ),
                ),

                // ── Date range chip (if set) ──────────────────────────
                if (_dateRange != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 0),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: InputChip(
                        label: Text(
                          '${AppFormatters.date(_dateRange!.start)} – ${AppFormatters.date(_dateRange!.end)}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        onDeleted: () => setState(() => _dateRange = null),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),

                // ── Cap warning ────────────────────────────────────────
                if (jobs.length >= 200)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 14,
                          color: ArcticTheme.arcticWarning,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l.settlementCapWarning,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: ArcticTheme.arcticWarning),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ── Compact stat bar ───────────────────────────────────
                if (filtered.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      children: [
                        Text(
                          l.jobsDue(
                            filtered.length,
                            AppFormatters.currency(payoutBreakdown.dueAmount),
                          ),
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(
                            color: ArcticTheme.arcticTextSecondary,
                          ),
                        ),
                        const Spacer(),
                        if (_selected.isEmpty)
                          TextButton(
                            onPressed: () => setState(
                              () => _selected.addAll(
                                filtered.map((j) => j.id),
                              ),
                            ),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              l.selectAll,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                            ),
                          )
                        else
                          TextButton(
                            onPressed: () =>
                                setState(() => _selected.clear()),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              l.clearSelection,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                            ),
                          ),
                      ],
                    ),
                  ),

                // ── Bulk action bar ────────────────────────────────────
                if (_selected.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                    child: BulkActionBar(
                      selectedCount: _selected.length,
                      isProcessing: _isProcessing,
                      onClear: () => setState(() => _selected.clear()),
                      actions: [
                        if (canMarkPaid)
                          BulkAction(
                            label: l.markAsPaid,
                            icon: Icons.payments_outlined,
                            color: ArcticTheme.arcticSuccess,
                            onPressed: () => _markPaid(selectedJobs),
                          ),
                        if (canResubmit)
                          BulkAction(
                            label: l.resubmitPayment,
                            icon: Icons.refresh_rounded,
                            color: ArcticTheme.arcticWarning,
                            onPressed: () => _resubmit(selectedJobs),
                          ),
                        if (canResolveDisputed)
                          BulkAction(
                            label: l.paymentConfirmed,
                            icon: Icons.gavel_rounded,
                            color: ArcticTheme.arcticSuccess,
                            onPressed: () => _resolveDisputed(selectedJobs),
                          ),
                      ],
                    ).animate().fadeIn(duration: 180.ms).slideY(begin: -0.05),
                  ),

                // ── Jobs list ──────────────────────────────────────────
                Expanded(
                  child: ArcticRefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(adminSettlementCandidatesProvider);
                      ref.invalidate(adminSettlementHistoryProvider);
                      ref.invalidate(settlementSummaryProvider);
                    },
                    child: filtered.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 64),
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                  ),
                                  child: Text(
                                    l.noJobsForPeriod,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.copyWith(
                                      color: ArcticTheme.arcticTextSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : _scope == _scopePending
                            ? _buildGroupedPendingList(
                                filtered,
                                technicians,
                                l,
                              )
                            : _buildFlatList(filtered, technicians, l),
                  ),
                ),
              ],
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: ArcticShimmer(count: 6),
          ),
          error: (error, _) => Center(
            child: ErrorCard(
              exception: error is AppException
                  ? error
                  : JobException.saveFailed(),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildGroupedPendingList(
    List<JobModel> jobs,
    List<UserModel> technicians,
    AppLocalizations l,
  ) {
    final groups = _groupJobs(jobs);
    final items = <Object>[];
    for (final group in groups) {
      items.add(group);
      items.addAll(group.jobs);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      itemCount: items.length,
      itemBuilder: (ctx, i) {
        final item = items[i];
        if (item is _JobGroup) {
          return _buildGroupHeader(item, technicians, l);
        }
        return _buildJobCard(item as JobModel, l);
      },
    );
  }

  Widget _buildFlatList(
    List<JobModel> jobs,
    List<UserModel> technicians,
    AppLocalizations l,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: jobs.length,
      itemBuilder: (ctx, i) {
        final job = jobs[i];
        final phone = technicians
            .firstWhere(
              (u) => u.uid == job.techId,
              orElse: () => const UserModel(
                uid: '',
                email: '',
                name: '',
                role: 'technician',
              ),
            )
            .phone;
        return _buildJobCard(job, l, showTechName: true, phone: phone);
      },
    );
  }

  Widget _buildGroupHeader(
    _JobGroup group,
    List<UserModel> technicians,
    AppLocalizations l,
  ) {
    final allSelected = group.jobs.every((j) => _selected.contains(j.id));
    final anySelected = group.jobs.any((j) => _selected.contains(j.id));
    final bd = group.breakdown;
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 2),
      child: Row(
        children: [
          Checkbox(
            tristate: true,
            value: allSelected ? true : (anySelected ? null : false),
            onChanged: (_) {
              setState(() {
                if (allSelected) {
                  for (final j in group.jobs) {
                    _selected.remove(j.id);
                  }
                } else {
                  for (final j in group.jobs) {
                    _selected.add(j.id);
                  }
                }
              });
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.techName,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  '${AppFormatters.monthLabel(l, group.month)}  \u00b7  '
                  '${l.jobsDue(group.jobs.length, AppFormatters.currency(bd.dueAmount))}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: ArcticTheme.arcticTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          Builder(
            builder: (ctx) {
              final phone = technicians
                  .firstWhere(
                    (u) => u.uid == group.techId,
                    orElse: () => const UserModel(
                      uid: '',
                      email: '',
                      name: '',
                      role: 'technician',
                    ),
                  )
                  .phone;
              if (phone.trim().isEmpty) return const SizedBox.shrink();
              return IconButton(
                onPressed: () => WhatsAppLauncher.showChooser(ctx, phone),
                icon: const FaIcon(
                  FontAwesomeIcons.whatsapp,
                  color: ArcticTheme.arcticSuccess,
                  size: 18,
                ),
                visualDensity: VisualDensity.compact,
                tooltip: group.techName,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(
    JobModel job,
    AppLocalizations l, {
    bool showTechName = false,
    String phone = '',
  }) {
    final selected = _selected.contains(job.id);
    final statusColor = _statusColor(job.settlementStatus);
    return ArcticCard(
          margin: const EdgeInsets.only(bottom: 8),
          child: CheckboxListTile(
            value: selected,
            contentPadding: const EdgeInsetsDirectional.fromSTEB(4, 0, 8, 0),
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (v) {
              setState(() {
                if (v ?? false) {
                  _selected.add(job.id);
                } else {
                  _selected.remove(job.id);
                }
              });
            },
            title: Text(
              job.invoiceNumber,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showTechName
                      ? '${job.techName} \u00b7 ${job.clientName}'
                      : job.clientName,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Row(
                  children: [
                    Text(
                      AppFormatters.date(job.date),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: ArcticTheme.arcticTextSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _statusLabel(l, job.settlementStatus),
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
                if (job.settlementTechnicianComment.trim().isNotEmpty)
                  Text(
                    job.settlementTechnicianComment,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: ArcticTheme.arcticWarning,
                    ),
                  ),
              ],
            ),
            secondary: phone.trim().isEmpty
                ? null
                : Builder(
                    builder: (ctx) => IconButton(
                      onPressed: () =>
                          WhatsAppLauncher.showChooser(ctx, phone),
                      icon: const FaIcon(
                        FontAwesomeIcons.whatsapp,
                        color: ArcticTheme.arcticSuccess,
                        size: 18,
                      ),
                      visualDensity: VisualDensity.compact,
                      tooltip: job.techName,
                    ),
                  ),
          ),
        )
        .animate(delay: const Duration(milliseconds: 40))
        .fadeIn(duration: 200.ms)
        .slideY(begin: 0.04);
  }
}

// ── Filter bottom sheet ────────────────────────────────────────────────────
class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({
    required this.initialCompany,
    required this.initialTech,
    required this.initialDateRange,
    required this.companies,
    required this.technicians,
    required this.onApply,
    this.onViewStatement,
  });

  final String initialCompany;
  final String initialTech;
  final DateTimeRange? initialDateRange;
  final List<CompanyModel> companies;
  final List<UserModel> technicians;
  final void Function({
    required String company,
    required String tech,
    required DateTimeRange? dateRange,
  }) onApply;
  final VoidCallback? onViewStatement;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late String _company;
  late String _tech;
  late DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _company = widget.initialCompany;
    _tech = widget.initialTech;
    _dateRange = widget.initialDateRange;
  }

  Future<void> _pickDateRange() async {
    final l = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2, 1, 1),
      lastDate: now,
      initialDateRange: _dateRange,
      helpText: l.selectPdfDateRange,
    );
    if (picked == null) return;
    setState(
      () => _dateRange = DateTimeRange(
        start: DateTime(
          picked.start.year,
          picked.start.month,
          picked.start.day,
        ),
        end: DateTime(picked.end.year, picked.end.month, picked.end.day),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header ──────────────────────────────────────────────────
          Row(
            children: [
              Text(l.settlementFilters, style: theme.textTheme.titleMedium),
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() {
                    _company = '__all__';
                    _tech = '__all__';
                    _dateRange = null;
                  });
                },
                child: Text(l.clearFilters),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Company ──────────────────────────────────────────────────
          DropdownButtonFormField<String>(
            initialValue: _company,
            decoration: InputDecoration(
              labelText: l.company,
              isDense: true,
            ),
            items: [
              DropdownMenuItem(value: '__all__', child: Text(l.all)),
              ...widget.companies.map(
                (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
              ),
            ],
            onChanged: (v) => setState(() => _company = v ?? '__all__'),
          ),
          const SizedBox(height: 12),

          // ── Technician ───────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _tech,
                  decoration: InputDecoration(
                    labelText: l.technician,
                    isDense: true,
                  ),
                  items: [
                    DropdownMenuItem(value: '__all__', child: Text(l.all)),
                    ...widget.technicians.map(
                      (t) => DropdownMenuItem(
                        value: t.uid,
                        child: Text(t.name),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _tech = v ?? '__all__'),
                ),
              ),
              if (_tech != '__all__')
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: IconButton(
                    tooltip: l.viewMonthlyStatement,
                    onPressed: widget.onViewStatement,
                    icon: const Icon(Icons.receipt_long_rounded),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Date range ───────────────────────────────────────────────
          OutlinedButton.icon(
            onPressed: _pickDateRange,
            icon: const Icon(Icons.date_range_rounded),
            label: Text(
              _dateRange == null
                  ? l.filterByDateRange
                  : '${AppFormatters.date(_dateRange!.start)} – ${AppFormatters.date(_dateRange!.end)}',
            ),
          ),
          if (_dateRange != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _dateRange = null),
                icon: const Icon(Icons.close_rounded, size: 16),
                label: Text(l.clearFilters),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),

          // ── Apply ────────────────────────────────────────────────────
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onApply(
                company: _company,
                tech: _tech,
                dateRange: _dateRange,
              );
            },
            child: Text(l.apply),
          ),
        ],
      ),
    );
  }
}

// ── Data helpers ──────────────────────────────────────────────────────────────────
class _JobGroup {
  _JobGroup({
    required this.techId,
    required this.techName,
    required this.month,
  }) : jobs = [];

  final String techId;
  final String techName;
  final DateTime month;
  final List<JobModel> jobs;

  SettlementBreakdown get breakdown => SettlementBreakdown.fromJobs(jobs);
}
