import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/shell_insets.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/invoices/domain/invoice_math.dart';
import 'package:ac_techs/features/invoices/domain/invoice_totals.dart';
import 'package:ac_techs/features/invoices/domain/vat_number_validator.dart';
import 'package:ac_techs/features/invoices/presentation/billing/customer_job_picker.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_line_editor.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_totals_panel.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/features/invoices/services/customer_invoice_draft.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Job-linked extra-service invoices. Legacy document kinds remain readable
/// through the view/repository, but are not new-document choices here.
class InvoiceEditorScreen extends ConsumerStatefulWidget {
  const InvoiceEditorScreen({
    super.key,
    this.kind,
    this.jobId,
    this.referenceInvoiceId,
    this.draftId,
  });

  final InvoiceKind? kind;
  final String? jobId;
  // Kept for router compatibility; historical notes are not edited here.
  final String? referenceInvoiceId;
  final String? draftId;

  @override
  ConsumerState<InvoiceEditorScreen> createState() =>
      _InvoiceEditorScreenState();
}

class _InvoiceEditorScreenState extends ConsumerState<InvoiceEditorScreen> {
  final _name = TextEditingController();
  final _nameAr = TextEditingController();
  final _vat = TextEditingController();
  final _note = TextEditingController();
  final List<DocLineControllers> _lines = [];
  InvoiceModel? _customer;
  JobModel? _job;
  String? _seededJobId;
  bool _seededProfile = false;
  bool _saving = false;
  bool _vatMode = true;
  double _defaultVatRate = 15;
  // Retain a saved draft if issuing fails, so a retry never creates duplicates.
  String _draftId = '';
  bool _seededDraft = false;

  @override
  void initState() {
    super.initState();
    _vatMode = widget.kind != InvoiceKind.nonVatInvoice;
  }

  @override
  void dispose() {
    for (final controller in [_name, _nameAr, _vat, _note]) {
      controller.dispose();
    }
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  void _seedProfile(InvoiceProfile profile) {
    if (_seededProfile) return;
    _seededProfile = true;
    _defaultVatRate = profile.defaultVatRate;
    if (widget.kind == null && !_seededDraft) _vatMode = profile.vatRegistered;
    if (_lines.isEmpty) _lines.add(_newLine());
  }

  DocLineControllers _newLine() => DocLineControllers(
    vatRate: DocLineControllers.plainNumber(_defaultVatRate),
  );

  void _selectJob(JobModel job) {
    _customer = CustomerInvoiceDraft.fromJob(job);
    _job = job;
    _seededJobId = job.id;
    _name.text = _customer!.customerName;
    _nameAr.clear();
    _vat.clear();
    // Keep custom extra-service lines when changing the customer/job.
  }

  void _seedDraft(InvoiceModel draft) {
    if (_seededDraft || _customer == null) return;
    _seededDraft = true;
    _draftId = draft.id;
    _vatMode = draft.isVat;
    _customer = draft.copyWith(
      linkedJobId: _customer!.linkedJobId,
      linkedCompanyInvoiceNumber: _customer!.linkedCompanyInvoiceNumber,
    );
    _name.text = draft.customerName;
    _nameAr.text = draft.customerNameAr;
    _vat.text = draft.customerVat;
    _note.text = draft.note;
    final old = _lines.toList();
    _lines
      ..clear()
      ..addAll(draft.lines.map(DocLineControllers.fromLine));
    if (_lines.isEmpty) _lines.add(_newLine());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final line in old) {
        line.dispose();
      }
    });
  }

  Future<void> _pickJob() async {
    final job = await showCustomerJobPicker(context);
    if (!mounted || job == null) return;
    setState(() => _selectJob(job));
  }

  List<InvoiceLine> get _collectedLines => [
    for (final controllers in _lines)
      if (controllers.toLine(vat: _vatMode, defaultVatRate: _defaultVatRate)
          case final InvoiceLine line)
        line,
  ];

  InvoiceTotals? get _totals {
    try {
      final lines = _collectedLines;
      return lines.isEmpty ? null : InvoiceMath.compute(lines, vat: _vatMode);
    } on AppException {
      return null;
    }
  }

  bool _vatBlocked(InvoiceProfile profile) =>
      _vatMode &&
      !(profile.vatRegistered && VatNumberValidator.isValid(profile.vatNumber));

  Future<void> _save({required bool issueAfter}) async {
    if (_saving) return;
    final l10n = context.l10n;
    if (_customer == null || _job == null) {
      AppFeedback.warning(context, message: l10n.customerInvoiceJobRequired);
      return;
    }
    if (_name.text.trim().isEmpty) {
      AppFeedback.warning(context, message: l10n.billingCustomerNameRequired);
      return;
    }
    if (_totals == null) {
      AppFeedback.warning(context, message: l10n.billingItemsInvalid);
      return;
    }
    final locale = Localizations.localeOf(context).languageCode;
    final draft = _customer!.copyWith(
      id: _draftId,
      // Consumers need no VAT number. Providing one explicitly opts into
      // the full tax invoice's existing buyer-VAT validation.
      kind: !_vatMode
          ? InvoiceKind.nonVatInvoice
          : _vat.text.trim().isEmpty
          ? InvoiceKind.simplifiedInvoice
          : InvoiceKind.taxInvoice,
      vatMode: _vatMode ? 'vat' : 'nonVat',
      customerName: _name.text.trim(),
      customerNameAr: _nameAr.text.trim(),
      customerVat: _vatMode ? _vat.text.trim() : '',
      lines: _collectedLines,
      note: _note.text.trim(),
      language: 'ar',
    );
    setState(() => _saving = true);
    try {
      final repository = ref.read(invoiceRepositoryProvider);
      final saved = await repository.saveCustomerDraft(draft);
      _draftId = saved.id;
      final result = issueAfter ? await repository.issue(saved.id) : saved;
      if (!mounted) return;
      AppFeedback.success(
        context,
        message: issueAfter
            ? l10n.billingIssuedMessage
            : l10n.billingDraftSaved,
      );
      context.pushReplacement('/billing/${result.id}');
    } on AppException catch (error) {
      if (mounted) AppFeedback.error(context, message: error.message(locale));
    } on Object {
      if (mounted) {
        AppFeedback.error(
          context,
          message: InvoiceException.saveFailed().message(locale),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profileAsync = ref.watch(invoiceProfileProvider);
    final profile = profileAsync.value;
    if (profile != null) _seedProfile(profile);
    final draftId = widget.draftId?.trim() ?? '';
    final originalAsync = draftId.isEmpty
        ? null
        : ref.watch(invoiceByIdProvider(draftId));
    final originalError = originalAsync?.error;
    final original = originalAsync?.value;
    final editable = original == null
        ? draftId.isEmpty
        : original.isDraft &&
              !original.isDeleted &&
              !original.isCreditOrDebitNote &&
              original.kind != InvoiceKind.cashReceipt;
    final storedJobId = original?.linkedJobId ?? '';
    final jobId = storedJobId.isNotEmpty
        ? storedJobId
        : widget.jobId?.trim() ?? '';
    final routeJob = jobId.isEmpty ? null : ref.watch(jobDetailProvider(jobId));
    final routeError = routeJob?.error;
    final job = routeJob?.value;
    if (_seededJobId == null &&
        job != null &&
        CustomerInvoiceDraft.canSelect(job)) {
      _selectJob(job);
    }
    if (original != null && editable) _seedDraft(original);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.customerInvoicesTitle)),
      body: profileAsync.when(
        loading: () => const AppScaffoldBody(child: ArcticShimmer(count: 4)),
        error: (error, _) => AppScaffoldBody(
          child: ErrorCard(
            exception: error is AppException
                ? error
                : InvoiceException.loadFailed(),
            locale: Localizations.localeOf(context).languageCode,
            onRetry: () => ref.invalidate(invoiceProfileProvider),
          ),
        ),
        data: (profile) => originalAsync?.isLoading == true
            ? const AppScaffoldBody(child: ArcticShimmer(count: 3))
            : !editable
            ? AppScaffoldBody(
                child: ErrorCard(
                  exception: originalError is AppException
                      ? originalError
                      : InvoiceException.notFound(),
                  locale: Localizations.localeOf(context).languageCode,
                  onRetry: () => ref.invalidate(invoiceByIdProvider(draftId)),
                ),
              )
            : AbsorbPointer(
                absorbing: _saving,
                child: ListView(
                  padding: AppScaffoldBody.listPadding(
                    context,
                    padding: const EdgeInsets.all(ArcticSpacing.lg),
                  ),
                  children: [
                    Text(l10n.customerInvoiceExtraServicesHint),
                    const SizedBox(height: ArcticSpacing.md),
                    if (routeJob?.isLoading == true && _job == null)
                      const ArcticShimmer(count: 1),
                    if (routeError != null && _job == null)
                      ErrorCard(
                        exception: routeError is AppException
                            ? routeError
                            : JobException.loadFailed(),
                        locale: Localizations.localeOf(context).languageCode,
                        onRetry: () => ref.invalidate(jobDetailProvider(jobId)),
                      ),
                    _jobCard(context),
                    if (_customer != null) ..._invoiceForm(context, profile),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: profile == null
          ? null
          : Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                ArcticSpacing.lg,
                ArcticSpacing.sm,
                ArcticSpacing.lg,
                ShellInsets.of(context).bottomInset + ArcticSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                          editable &&
                              !_saving &&
                              _customer != null &&
                              _totals != null
                          ? () => _save(issueAfter: false)
                          : null,
                      child: Text(l10n.billingSaveDraft),
                    ),
                  ),
                  const SizedBox(width: ArcticSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed:
                          editable &&
                              !_saving &&
                              _customer != null &&
                              _totals != null &&
                              !_vatBlocked(profile)
                          ? () => _save(issueAfter: true)
                          : null,
                      child: Text(l10n.billingIssue),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _jobCard(BuildContext context) => ArcticCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: _saving ? null : _pickJob,
          icon: const Icon(Icons.work_outline_rounded),
          label: Text(context.l10n.customerInvoiceSelectJob),
        ),
        if (_job case final job?) ...[
          Text(
            NumeralNormalizer.normalizeForDisplay(
              '${job.invoiceNumber} • ${job.clientName}',
            ),
          ),
          Text(
            NumeralNormalizer.normalizeForDisplay(job.clientContact),
            textDirection: TextDirection.ltr,
          ),
          Text(
            NumeralNormalizer.normalizeForDisplay(
              _customer?.customerAddress ?? '',
            ),
          ),
          Text(
            NumeralNormalizer.normalizeForDisplay(
              [
                job.technicianName.trim().isEmpty
                    ? context.l10n.unassigned
                    : job.technicianName,
                job.technicianPhone.trim().isEmpty
                    ? context.l10n.techContactNoPhone
                    : job.technicianPhone,
              ].join(' • '),
            ),
          ),
        ] else
          Text(context.l10n.customerInvoiceJobRequired),
      ],
    ),
  );

  List<Widget> _invoiceForm(BuildContext context, InvoiceProfile profile) {
    final l10n = context.l10n;
    final totals = _totals;
    return [
      TextField(
        controller: _name,
        decoration: InputDecoration(labelText: l10n.billingCustomerNameLabel),
      ),
      const SizedBox(height: ArcticSpacing.md),
      TextField(
        controller: _nameAr,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          labelText: l10n.customerInvoiceCustomerArabic,
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.billingVatAmount),
        subtitle: Text(
          _vatMode
              ? l10n.billingKindSimplifiedInvoice
              : l10n.billingKindNonVatInvoice,
        ),
        value: _vatMode,
        onChanged: _saving ? null : (value) => setState(() => _vatMode = value),
      ),
      if (_vatMode)
        TextField(
          controller: _vat,
          keyboardType: TextInputType.number,
          inputFormatters: const [WesternDigitsInputFormatter()],
          decoration: InputDecoration(
            labelText: l10n.customerInvoiceBuyerVatOptional,
          ),
        ),
      if (_vatBlocked(profile)) ...[
        Text(l10n.billingVatProfileBody),
        TextButton(
          onPressed: () => context.push('/billing/setup'),
          child: Text(l10n.billingOpenInvoiceProfile),
        ),
      ],
      const SizedBox(height: ArcticSpacing.lg),
      Text(
        l10n.customerInvoiceExtraServices,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: ArcticSpacing.sm),
      Wrap(
        spacing: ArcticSpacing.sm,
        children: [
          _preset(l10n.brackets, 'AC brackets', 'حوامل المكيف'),
          _preset(l10n.catInstalledExtraPipe, 'Extra pipes', 'أنابيب إضافية'),
          _preset(l10n.catTape, 'Tape', 'شريط عازل'),
          _preset(l10n.customerInvoiceLabour, 'Labour', 'أجور العمل'),
        ],
      ),
      for (var index = 0; index < _lines.length; index++)
        DocLineEditor(
          key: ObjectKey(_lines[index]),
          index: index,
          controllers: _lines[index],
          showVat: _vatMode,
          onChanged: () => setState(() {}),
          onRemove: _saving
              ? null
              : () {
                  final removed = _lines.removeAt(index);
                  setState(() {});
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => removed.dispose(),
                  );
                },
        ),
      OutlinedButton.icon(
        onPressed: _saving
            ? null
            : () => setState(() => _lines.add(_newLine())),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.billingAddItem),
      ),
      const SizedBox(height: ArcticSpacing.md),
      TextField(
        controller: _note,
        maxLines: 2,
        decoration: InputDecoration(labelText: l10n.billingNoteLabel),
      ),
      const SizedBox(height: ArcticSpacing.lg),
      DocTotalsPanel(
        showVat: _vatMode,
        subtotal: totals?.subtotal ?? 0,
        discountTotal: totals?.discountTotal ?? 0,
        taxableAmount: totals?.taxableAmount ?? 0,
        vatAmount: totals?.vatAmount ?? 0,
        total: totals?.total ?? 0,
        errorText: _collectedLines.isNotEmpty && totals == null
            ? l10n.billingItemsInvalid
            : null,
      ),
    ];
  }

  // Descriptions are document content, not app-locale labels: always seed both
  // print languages even when the owner is using Urdu.
  Widget _preset(String label, String en, String ar) => ActionChip(
    label: Text(label),
    onPressed: _saving
        ? null
        : () => setState(() {
            final line = _lines.length == 1 && _lines.single.isEmpty
                ? _lines.single
                : _newLine();
            if (!_lines.contains(line)) _lines.add(line);
            line.description.text = en;
            line.descriptionAr.text = ar;
          }),
  );
}
