import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/models.dart';
import '../../../core/services/xlsx_reader.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/picked_file_bytes.dart';
import '../../../core/widgets/app_scaffold_body.dart';
import '../../../core/widgets/arctic_card.dart';
import '../../../core/widgets/snackbars.dart';
import '../../../core/widgets/shell_menu_button.dart';
import '../../../l10n/l10n.dart';
import '../../jobs/providers/job_providers.dart';
import '../data/receipt_matcher.dart';
import '../providers/payment_providers.dart';
import 'receipt_workbook.dart';

/// Company receipt reconciliation and explicitly separate per-technician payout.
class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});
  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  DateTime _month = AppFormatters.startOfMonth();
  String? _companyId;
  String? _companyAfter;
  DocumentSnapshot<Map<String, dynamic>>? _after;
  final _invoice = TextEditingController();
  final _reference = TextEditingController();
  List<String> _invoices = [];
  List<ReceiptMatch> _matches = [];
  int _batchOffset = 0;
  final Set<String> _selected = {};
  final Set<String> _confirmedReceiptIds = {};
  bool _busy = false;
  bool _matching = false;

  PaymentPageKey get _key =>
      (month: _month, companyId: _companyId!, after: _after);

  @override
  void dispose() {
    _invoice.dispose();
    _reference.dispose();
    super.dispose();
  }

  void _clearPreview() {
    _invoices = [];
    _matches = [];
    _batchOffset = 0;
    _selected.clear();
  }

  Future<void> _matchBatch(int offset, {List<String>? invoices}) async {
    if (_busy || _companyId == null) {
      return;
    }
    final inputs = invoices ?? _invoices;
    setState(() {
      _busy = true;
      _matching = true;
      _selected.clear();
      _matches = [];
      if (invoices != null) {
        _invoices = invoices;
      }
      _batchOffset = offset;
    });
    try {
      final matches = await ref
          .read(paymentRepositoryProvider)
          .fetchReceiptMatches(_companyId!, inputs, offset: offset);
      if (mounted) {
        setState(() => _matches = matches);
      }
    } on AppException catch (error) {
      if (mounted) {
        _error(error);
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _matching = false;
        });
      }
    }
  }

  void _error(AppException error) => AppFeedback.error(
    context,
    message: error.message(Localizations.localeOf(context).languageCode),
  );

  Future<void> _upload() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['xlsx'],
      );
      if (file == null) return;
      final bytes = await loadPickedFileBytes(
        file,
      ).whenComplete(() => cleanupPickedFile(file));
      if (!mounted) return;
      if (bytes == null || bytes.lengthInBytes > 5 * 1024 * 1024) {
        _error(JobException.loadFailed());
        return;
      }
      final names = XlsxReader.readSheetNames(bytes);
      if (names.isEmpty) {
        _error(JobException.loadFailed());
        return;
      }
      final invoices = await showDialog<List<String>>(
        context: context,
        builder: (_) => ReceiptWorkbookDialog(bytes: bytes),
      );
      if (!mounted || invoices == null) return;
      if (invoices.isEmpty) {
        _error(JobException.loadFailed());
        return;
      }
      await _matchBatch(0, invoices: invoices);
    } on XlsxReadException {
      if (mounted) _error(JobException.loadFailed());
    } on PlatformException {
      if (mounted) _error(JobException.loadFailed());
    }
  }

  Future<void> _write(
    Future<void> Function() action, {
    Set<String> confirmedReceiptIds = const {},
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      if (confirmedReceiptIds.isEmpty) {
        ref.invalidate(companyPaymentPageProvider);
      }
      ref.invalidate(jobRangeProvider);
      setState(() {
        _selected.clear();
        _confirmedReceiptIds.addAll(confirmedReceiptIds);
        _matches = [
          for (final match in _matches)
            if (match.job != null &&
                confirmedReceiptIds.contains(match.job!.id))
              ReceiptMatch(
                match.invoice,
                ReceiptMatchStatus.received,
                match.job,
              )
            else
              match,
        ];
      });
    } on AppException catch (error) {
      if (mounted) _error(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm(List<ReceiptMatch> matches) async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.companyPaymentsConfirmReceipt),
        content: Text(l.companyPaymentsReceiptOnly),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final expected = {
      for (final match in matches)
        if (match.status == ReceiptMatchStatus.ready &&
            _selected.contains(match.job!.id))
          match.job!.id: match.job!.invoiceNumber,
    };
    final company = _companyId!;
    final reference = _reference.text.trim();
    await _write(() async {
      await ref
          .read(paymentRepositoryProvider)
          .confirmReceipts(company, expected, reference: reference);
    }, confirmedReceiptIds: expected.keys.toSet());
  }

  String _matchLabel(ReceiptMatchStatus status) {
    final l = context.l10n;
    return switch (status) {
      ReceiptMatchStatus.ready => l.companyPaymentsMatched,
      ReceiptMatchStatus.duplicate => l.companyPaymentsDuplicate,
      ReceiptMatchStatus.ambiguous => l.companyPaymentsAmbiguous,
      ReceiptMatchStatus.unmatched => l.companyPaymentsUnmatched,
      ReceiptMatchStatus.unfinished => l.companyPaymentsUnfinished,
      ReceiptMatchStatus.received => l.companyPaymentsReceived,
    };
  }

  Widget _failure(Object error, VoidCallback retry) => Column(
    children: [
      Text(
        error is AppException
            ? error.message(Localizations.localeOf(context).languageCode)
            : context.l10n.companyPaymentsLoadError,
      ),
      TextButton(
        onPressed: retry,
        child: Text(context.l10n.companyPaymentsRetry),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final companies = ref.watch(companyPaymentCompaniesProvider(_companyAfter));
    final jobs = _companyId == null
        ? null
        : ref.watch(companyPaymentPageProvider(_key));
    return Scaffold(
      appBar: AppBar(
        leading: const ShellMenuButton(),
        title: Text(l.companyPaymentsTitle),
      ),
      body: ListView(
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.all(ArcticSpacing.lg),
        ),
        children: [
          Text(l.companyPaymentsReceiptOnly),
          companies.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => _failure(
              error,
              () => ref.invalidate(companyPaymentCompaniesProvider),
            ),
            data: (items) => Column(
              children: [
                if (items.isEmpty)
                  Text(l.companyPaymentsNoCompanies)
                else
                  DropdownButtonFormField<String>(
                    key: ValueKey(_companyAfter),
                    initialValue: _companyId,
                    decoration: InputDecoration(
                      labelText: l.companyPaymentsCompany,
                    ),
                    items: [
                      for (final company in items)
                        DropdownMenuItem(
                          value: company.id,
                          child: Text(company.name),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (id) => setState(() {
                            _companyId = id;
                            _after = null;
                            _reference.clear();
                            _clearPreview();
                          }),
                  ),
                if (items.length == PaymentRepository.pageSize)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _companyAfter = items.last.id;
                            _companyId = null;
                            _after = null;
                            _clearPreview();
                          }),
                    child: Text(l.companyPaymentsNextCompanies),
                  ),
                if (_companyAfter != null)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _companyAfter = null;
                            _companyId = null;
                            _after = null;
                            _clearPreview();
                          }),
                    child: Text(l.companyPaymentsFirstCompanies),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                tooltip: l.previousMonth,
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _month = DateTime(_month.year, _month.month - 1);
                        _after = null;
                      }),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  AppFormatters.monthLabel(l, _month),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: l.nextMonth,
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _month = DateTime(_month.year, _month.month + 1);
                        _after = null;
                      }),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          if (_busy) ...[
            const LinearProgressIndicator(),
            Text(
              _matching ? l.companyPaymentsLoading : l.companyPaymentsSaving,
            ),
          ],
          if (_companyId != null) _receiptSection(),
          if (jobs != null)
            jobs.when(
              loading: () => Column(
                children: [
                  const LinearProgressIndicator(),
                  Text(l.companyPaymentsLoading),
                ],
              ),
              error: (error, _) => _failure(
                error,
                () => ref.invalidate(companyPaymentPageProvider(_key)),
              ),
              data: _page,
            ),
        ],
      ),
    );
  }

  Widget _page(PaymentJobPage page) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ArcticSpacing.lg),
        Text(
          l.companyPaymentsPayouts,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(l.companyPaymentsPayoutHelp),
        if (page.jobs.isEmpty) Text(l.companyPaymentsEmpty),
        for (final job in page.jobs) _job(job),
        if (page.mayHaveMore)
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() => _after = page.cursor),
            child: Text(l.companyPaymentsNextPage),
          ),
        if (_after != null)
          TextButton(
            onPressed: _busy ? null : () => setState(() => _after = null),
            child: Text(l.companyPaymentsFirstPage),
          ),
      ],
    );
  }

  Widget _receiptSection() {
    final l = context.l10n;
    final end = (_batchOffset + PaymentRepository.receiptLookupBatchSize)
        .clamp(0, _invoices.length)
        .toInt();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.companyPaymentsPageScope),
        TextField(
          controller: _reference,
          maxLength: 200,
          enabled: !_busy,
          decoration: InputDecoration(labelText: l.companyPaymentsReference),
        ),
        FilledButton.tonalIcon(
          onPressed: _busy ? null : _upload,
          icon: const Icon(Icons.upload_file),
          label: Text(l.companyPaymentsUpload),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _invoice,
                enabled: !_busy,
                decoration: InputDecoration(labelText: l.invoiceLabel),
              ),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _matchBatch(0, invoices: [_invoice.text.trim()]),
              child: Text(l.companyPaymentsPreview),
            ),
          ],
        ),
        if (_invoices.isNotEmpty) ...[
          Text(
            '${l.companyPaymentsBatchRows} '
            '${_batchOffset + 1}–$end / ${_invoices.length}',
          ),
          Text(l.companyPaymentsPreviewHelp),
          if (_matches.isEmpty && !_busy)
            TextButton(
              onPressed: () => _matchBatch(_batchOffset),
              child: Text(l.companyPaymentsRetry),
            ),
          for (final match in _matches)
            CheckboxListTile(
              title: Text(match.invoice),
              subtitle: Text(_matchLabel(match.status)),
              value: match.job != null && _selected.contains(match.job!.id),
              onChanged: _busy || match.status != ReceiptMatchStatus.ready
                  ? null
                  : (checked) => setState(() {
                      if (checked == true &&
                          _selected.length < PaymentRepository.maxConfirmJobs) {
                        _selected.add(match.job!.id);
                      } else {
                        _selected.remove(match.job!.id);
                      }
                    }),
            ),
          FilledButton(
            onPressed: _busy || _selected.isEmpty
                ? null
                : () => _confirm(_matches),
            child: Text(l.companyPaymentsConfirmReceipt),
          ),
          if (_batchOffset > 0)
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _matchBatch(
                      _batchOffset - PaymentRepository.receiptLookupBatchSize,
                    ),
              child: Text(l.companyPaymentsPreviousBatch),
            ),
          if (end < _invoices.length)
            TextButton(
              onPressed: _busy ? null : () => _matchBatch(end),
              child: Text(l.companyPaymentsNextBatch),
            ),
        ],
      ],
    );
  }

  Widget _job(JobModel job) {
    final l = context.l10n;
    final received =
        job.companyReceivedAt != null || _confirmedReceiptIds.contains(job.id);
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            onPressed: () => context.push('/jobs/${job.id}'),
            child: Text('${job.invoiceNumber} · ${job.clientName}'),
          ),
          Text(
            !received
                ? l.companyPaymentsNotReceived
                : job.companyReceivedAt == null
                ? l.companyPaymentsReceived
                : '${l.companyPaymentsReceived} · ${AppFormatters.date(job.companyReceivedAt)}',
          ),
          if (!received &&
              job.isCompleted &&
              job.jobType == JobType.installation)
            TextButton(
              onPressed: _busy
                  ? null
                  : () async {
                      await _matchBatch(0, invoices: [job.invoiceNumber]);
                      if (!mounted) return;
                      if (_matches.any(
                        (m) =>
                            m.status == ReceiptMatchStatus.ready &&
                            m.job?.id == job.id,
                      )) {
                        setState(() => _selected.add(job.id));
                      }
                    },
              child: Text(l.companyPaymentsManualReceipt),
            ),
          for (final id in job.assignedTechnicianIds)
            SwitchListTile(
              title: Text(
                job.technicianShares.isEmpty
                    ? job.technicianName
                    : job.technicianShares
                          .firstWhere((s) => s.technicianId == id)
                          .technicianName,
              ),
              subtitle: Text(
                job.technicianIsPaid(id)
                    ? '${l.companyPaymentsTechPaid} · ${AppFormatters.date(job.technicianPaidAt(id))}'
                    : l.companyPaymentsTechUnpaid,
              ),
              value: job.technicianIsPaid(id),
              onChanged: _busy || (!received && !job.technicianIsPaid(id))
                  ? null
                  : (paid) => _write(
                      () => ref
                          .read(paymentRepositoryProvider)
                          .setTechnicianPaid(job.id, id, paid: paid),
                    ),
            ),
          if (job.assignedTechnicianIds.isEmpty)
            Text(l.companyPaymentsNoTechnicians),
          if (!job.payoutsVersioned && job.isPaid)
            Text(l.companyPaymentsLegacy),
          if (job.technicianPayouts.isNotEmpty ||
              job.activeTechnicianPayouts.isNotEmpty)
            ExpansionTile(
              title: Text(l.companyPaymentsRecordedPayouts),
              children: [
                for (final entry in {
                  ...job.technicianPayouts,
                  ...job.activeTechnicianPayouts,
                }.entries)
                  ListTile(
                    title: Text(_payoutName(job, entry.key)),
                    subtitle: Text(
                      AppFormatters.date(job.technicianPaidAt(entry.key)),
                    ),
                  ),
              ],
            ),
          _ArchivedPayoutHistory(job: job, payoutName: _payoutName),
        ],
      ),
    );
  }

  String _payoutName(JobModel job, String id) {
    if (job.technicianId == id && job.technicianName.isNotEmpty) {
      return job.technicianName;
    }
    for (final share in job.technicianShares) {
      if (share.technicianId == id && share.technicianName.isNotEmpty) {
        return share.technicianName;
      }
    }
    for (final entry in job.assignmentLog.reversed) {
      if (entry.fromTechnicianId == id && entry.fromTechnicianName.isNotEmpty) {
        return entry.fromTechnicianName;
      }
      if (entry.toTechnicianId == id && entry.toTechnicianName.isNotEmpty) {
        return entry.toTechnicianName;
      }
    }
    return id;
  }
}

class _ArchivedPayoutHistory extends ConsumerStatefulWidget {
  const _ArchivedPayoutHistory({required this.job, required this.payoutName});

  final JobModel job;
  final String Function(JobModel, String) payoutName;

  @override
  ConsumerState<_ArchivedPayoutHistory> createState() =>
      _ArchivedPayoutHistoryState();
}

class _ArchivedPayoutHistoryState
    extends ConsumerState<_ArchivedPayoutHistory> {
  final List<TechnicianPayoutHistory> _records = [];
  DocumentSnapshot<Map<String, dynamic>>? _cursor;
  AppException? _error;
  bool _loaded = false;
  bool _loading = false;
  bool _mayHaveMore = false;
  bool _retryAppend = false;

  Future<void> _load({bool append = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      _retryAppend = append;
    });
    try {
      final page = await ref
          .read(paymentRepositoryProvider)
          .fetchPayoutHistory(widget.job.id, after: append ? _cursor : null);
      if (!mounted) return;
      setState(() {
        if (!append) _records.clear();
        _records.addAll(page.records);
        _cursor = page.cursor;
        _mayHaveMore = page.mayHaveMore;
        _loaded = true;
      });
    } on AppException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ExpansionTile(
      title: Text(l.companyPaymentsArchivedPayouts),
      onExpansionChanged: (expanded) {
        if (expanded && !_loaded && !_loading) _load();
      },
      children: [
        if (_loading)
          Padding(
            padding: const EdgeInsets.all(ArcticSpacing.md),
            child: Text(l.companyPaymentsLoadingPayoutHistory),
          ),
        if (_error case final error?)
          Column(
            children: [
              Text(error.message(Localizations.localeOf(context).languageCode)),
              TextButton(
                onPressed: _loading ? null : () => _load(append: _retryAppend),
                child: Text(l.companyPaymentsRetry),
              ),
            ],
          ),
        if (_loaded && _records.isEmpty && _error == null)
          Padding(
            padding: const EdgeInsets.all(ArcticSpacing.md),
            child: Text(l.companyPaymentsNoArchivedPayouts),
          ),
        for (final record in _records)
          ListTile(
            title: Text(widget.payoutName(widget.job, record.technicianId)),
            subtitle: Text(AppFormatters.date(record.paidAt)),
          ),
        if (_mayHaveMore && _error == null)
          TextButton(
            onPressed: _loading ? null : () => _load(append: true),
            child: Text(l.companyPaymentsLoadMorePayoutHistory),
          ),
      ],
    );
  }
}
