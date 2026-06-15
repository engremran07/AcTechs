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
  DateTime _monthFilter = DateTime(DateTime.now().year, DateTime.now().month);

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
          final matchesMonth =
              job.date != null &&
              job.date!.year == _monthFilter.year &&
              job.date!.month == _monthFilter.month;
          return matchesSearch &&
              matchesDate &&
              matchesCompany &&
              matchesTech &&
              matchesMonth;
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
  _promptSettlementPaymentDetails(BuildContext context) async {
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
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: const [WesternDigitsInputFormatter()],
                    decoration: InputDecoration(hintText: l.amountLabel),
                    validator: (value) {
                      final amount = double.tryParse(value?.trim() ?? '') ?? 0;
                      return amount > 0 ? null : l.amountMustBePositive;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: methodController,
                    decoration: InputDecoration(hintText: l.paymentMethod),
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

  Future<void> _pickRange() async {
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
    setState(() {
      _dateRange = DateTimeRange(
        start: DateTime(
          picked.start.year,
          picked.start.month,
          picked.start.day,
        ),
        end: DateTime(picked.end.year, picked.end.month, picked.end.day),
      );
    });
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

    final settlementDetails = await _promptSettlementPaymentDetails(context);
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
      appBar: AppBar(title: Text(l.invoiceSettlements)),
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: ArcticCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.monthlySummary,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${l.totalJobs}: ${filtered.length}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          '${l.totalLabel}: ${AppFormatters.currency(payoutBreakdown.totalAmount)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          '${l.totalLabel}: ${AppFormatters.currency(payoutBreakdown.dueAmount)} due • ${AppFormatters.currency(payoutBreakdown.paidAmount)} paid',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _SummaryChip(
                              label: l.splits,
                              value: payoutBreakdown.splitUnits,
                            ),
                            _SummaryChip(
                              label: l.windowAc,
                              value: payoutBreakdown.windowUnits,
                            ),
                            _SummaryChip(
                              label: l.standing,
                              value: payoutBreakdown.freestandingUnits,
                            ),
                            _SummaryChip(
                              label: l.acOutdoorBracket,
                              value: payoutBreakdown.bracketCount,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${l.deliveryCharge}: ${AppFormatters.currency(payoutBreakdown.deliveryAmount)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                // PER-001: warn when the 200-record cap was hit
                if (jobs.length >= 200)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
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
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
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
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
                  child: ArcticSearchBar(
                    hint: l.searchByTechClientInvoice,
                    onChanged: (value) => setState(() => _search = value),
                    trailing: IconButton(
                      onPressed: _pickRange,
                      icon: const Icon(Icons.date_range_rounded),
                      tooltip: l.filterByDateRange,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _companyFilter,
                          decoration: InputDecoration(
                            labelText: l.company,
                            isDense: true,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: '__all__',
                              child: Text(l.all),
                            ),
                            ...companies.map(
                              (company) => DropdownMenuItem(
                                value: company.id,
                                child: Text(company.name),
                              ),
                            ),
                          ],
                          onChanged: (value) => setState(
                            () => _companyFilter = value ?? '__all__',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _techFilter,
                          decoration: InputDecoration(
                            labelText: l.technician,
                            isDense: true,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: '__all__',
                              child: Text(l.all),
                            ),
                            ...technicians.map(
                              (tech) => DropdownMenuItem(
                                value: tech.uid,
                                child: Text(tech.name),
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _techFilter = value ?? '__all__'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: l.viewMonthlyStatement,
                        onPressed: _techFilter == '__all__'
                            ? null
                            : () {
                                final tech = technicians
                                    .where((t) => t.uid == _techFilter)
                                    .firstOrNull;
                                if (tech == null) return;
                                context.push(
                                  '/admin/statement',
                                  extra: MonthlyStatementArgs(
                                    techId: tech.uid,
                                    techName: tech.name,
                                    month: _monthFilter,
                                    isAdminView: true,
                                  ),
                                );
                              },
                        icon: const Icon(Icons.receipt_long_rounded),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 6),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l.selectCompanyMonthTech,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ArcticTheme.arcticTextSecondary,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _monthFilter,
                          firstDate: DateTime(DateTime.now().year - 2, 1, 1),
                          lastDate: DateTime(DateTime.now().year + 1, 12, 31),
                          initialDatePickerMode: DatePickerMode.year,
                        );
                        if (picked == null) return;
                        setState(
                          () => _monthFilter = DateTime(
                            picked.year,
                            picked.month,
                          ),
                        );
                      },
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: Text(AppFormatters.monthLabel(l, _monthFilter)),
                    ),
                  ),
                ),
                if (_dateRange != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => setState(() => _dateRange = null),
                        icon: const Icon(Icons.close_rounded),
                        label: Text(
                          '${AppFormatters.date(_dateRange!.start)} - ${AppFormatters.date(_dateRange!.end)}',
                        ),
                      ),
                    ),
                  ),
                if (_selected.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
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
                              const SizedBox(height: 80),
                              Center(
                                child: Text(
                                  l.noJobsForPeriod,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final job = filtered[index];
                              final selected = _selected.contains(job.id);
                              return ArcticCard(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: CheckboxListTile(
                                      value: selected,
                                      contentPadding: EdgeInsets.zero,
                                      controlAffinity:
                                          ListTileControlAffinity.leading,
                                      onChanged: (value) {
                                        setState(() {
                                          if (value ?? false) {
                                            _selected.add(job.id);
                                          } else {
                                            _selected.remove(job.id);
                                          }
                                        });
                                      },
                                      title: Text(job.invoiceNumber),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${job.techName} • ${job.clientName}',
                                          ),
                                          Text(
                                            '${AppFormatters.date(job.date)} • ${_statusLabel(l, job.settlementStatus)}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: ArcticTheme
                                                      .arcticTextSecondary,
                                                ),
                                          ),
                                          if (job.settlementTechnicianComment
                                              .trim()
                                              .isNotEmpty)
                                            Text(
                                              job.settlementTechnicianComment,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: ArcticTheme
                                                        .arcticWarning,
                                                  ),
                                            ),
                                        ],
                                      ),
                                      secondary: Builder(
                                        builder: (ctx) {
                                          final techPhone = technicians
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
                                          if (techPhone.trim().isEmpty) {
                                            return const SizedBox.shrink();
                                          }
                                          return IconButton(
                                            onPressed: () =>
                                                WhatsAppLauncher.showChooser(
                                                  ctx,
                                                  techPhone,
                                                ),
                                            icon: const FaIcon(
                                              FontAwesomeIcons.whatsapp,
                                              color: ArcticTheme.arcticSuccess,
                                              size: 18,
                                            ),
                                            visualDensity:
                                                VisualDensity.compact,
                                            tooltip: job.techName,
                                          );
                                        },
                                      ),
                                    ),
                                  )
                                  .animate(
                                    delay: Duration(milliseconds: index * 60),
                                  )
                                  .fadeIn(duration: 220.ms)
                                  .slideY(begin: 0.05);
                            },
                          ),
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
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text('$label: $value'));
  }
}
