import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ac_techs/core/widgets/shell_menu_button.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/category_translator.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/company_selector_field.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/phone_input_field.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/technician_picker.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/jobs/presentation/submit_job_shares_editor.dart';
import 'package:ac_techs/features/jobs/presentation/job_type_selector.dart';
import 'package:ac_techs/features/jobs/presentation/ingestion_period_selector.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

part 'submit_job_units.dart';

/// One-shot load of a daily invoice used to pre-fill the form when the screen
/// is opened as `/jobs/new?fromInvoice=<id>`. Null when the doc is gone.
final submitJobDailyInvoiceProvider = FutureProvider.autoDispose
    .family<DailyInvoiceModel?, String>((ref, id) async {
      final paths = ref.watch(ownerPathsProvider);
      try {
        final doc = await paths.dailyInvoices.doc(id).get();
        if (!doc.exists) return null;
        return DailyInvoiceModel.fromFirestore(doc);
      } on FirebaseException {
        throw DailyInvoiceException.loadFailed();
      }
    });

/// Ingest (`/invoices`) or edit (`/jobs/:id/edit`) a company job.
///
/// [fromDailyInvoiceId] pre-fills the form from a pending daily invoice and
/// is passed to [JobRepository.createJob] so the invoice is marked converted
/// and its claim linked in the same transaction.
class SubmitJobScreen extends ConsumerStatefulWidget {
  const SubmitJobScreen({super.key, this.jobId, this.fromDailyInvoiceId});

  final String? jobId;
  final String? fromDailyInvoiceId;

  @override
  ConsumerState<SubmitJobScreen> createState() => _SubmitJobScreenState();
}

class _SubmitJobScreenState extends ConsumerState<SubmitJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _invoiceController = TextEditingController();
  final _clientNameController = TextEditingController();
  final _clientContactController = TextEditingController();
  final _cityController = TextEditingController();
  final _areaController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final List<_UnitRowData> _unitRows = [_UnitRowData()];
  final List<SubmitJobShareRowData> _shareRows = [];
  bool _sharedInstall = false;
  JobType _jobType = JobType.installation;
  bool _historical = false;

  DateTime _date = AppFormatters.startOfDay();
  String _companyId = '';
  String _companyName = '';
  String _technicianId = '';
  JobModel? _baseJob;
  bool _populated = false;
  bool _saving = false;
  bool _leaving = false;
  bool _sourceConsumed = false;
  int _formGeneration = 0;
  String _initialSignature = '';

  String? get _editJobId {
    final id = widget.jobId?.trim() ?? '';
    return id.isEmpty ? null : id;
  }

  String? get _sourceDailyInvoiceId {
    if (_sourceConsumed) return null;
    final id = widget.fromDailyInvoiceId?.trim() ?? '';
    return id.isEmpty ? null : id;
  }

  bool get _isEditing => _editJobId != null;

  @override
  void initState() {
    super.initState();
    _initialSignature = _signature();
  }

  @override
  void dispose() {
    _invoiceController.dispose();
    _clientNameController.dispose();
    _clientContactController.dispose();
    _cityController.dispose();
    _areaController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    for (final row in _unitRows) {
      row.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // Pre-fill
  // ---------------------------------------------------------------------

  void _populateFromJob(JobModel job) {
    _baseJob = job;
    _invoiceController.text = job.invoiceNumber;
    _clientNameController.text = job.clientName;
    _clientContactController.text = job.clientContact;
    _cityController.text = job.customerCity;
    _areaController.text = job.customerArea;
    _jobType = job.jobType;
    _noteController.text = job.note;
    final delivery = job.charges?.deliveryAmount ?? 0;
    _amountController.text = delivery > 0 ? _amountText(delivery) : '';
    _date = job.date ?? AppFormatters.startOfDay();
    _companyId = job.companyId;
    _companyName = job.companyName;
    _technicianId = job.technicianId;
    _replaceUnitRows(job.acUnits);
    _sharedInstall = job.technicianShares.isNotEmpty;
    _shareRows
      ..clear()
      ..addAll(job.technicianShares.map(SubmitJobShareRowData.fromShare));
    _populated = true;
    _initialSignature = _signature();
  }

  void _populateFromDailyInvoice(DailyInvoiceModel invoice) {
    _invoiceController.text = invoice.invoiceNumber;
    _clientNameController.text = invoice.clientName;
    _clientContactController.text = invoice.clientContact;
    _cityController.text = invoice.customerCity;
    _areaController.text = invoice.customerArea;
    _jobType = invoice.jobType;
    _date = invoice.date ?? AppFormatters.startOfDay();
    _historical = _date != AppFormatters.startOfDay();
    _companyId = invoice.companyId;
    _companyName = invoice.companyName;
    _technicianId = invoice.technicianId;
    if (invoice.acUnits.isNotEmpty) {
      _replaceUnitRows(invoice.acUnits);
    } else if (invoice.unitsExpected > 0) {
      _replaceUnitRows([
        AcUnit(
          type: AppConstants.unitTypeSplitAc,
          quantity: invoice.unitsExpected,
        ),
      ]);
    }
    _populated = true;
    _initialSignature = _signature();
  }

  void _replaceUnitRows(List<AcUnit> units) {
    final previous = List<_UnitRowData>.of(_unitRows);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final row in previous) {
        row.dispose();
      }
    });
    _unitRows
      ..clear()
      ..addAll([
        for (final unit in units)
          if (unit.quantity > 0)
            _UnitRowData(type: unit.type, quantity: unit.quantity),
      ]);
    if (_unitRows.isEmpty) _unitRows.add(_UnitRowData());
  }

  static String _amountText(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);

  // ---------------------------------------------------------------------
  // Unsaved-changes guard
  // ---------------------------------------------------------------------

  String _signature() => [
    _invoiceController.text.trim(),
    _clientNameController.text.trim(),
    _clientContactController.text.trim(),
    _cityController.text.trim(),
    _areaController.text.trim(),
    _jobType.name,
    _amountController.text.trim(),
    _noteController.text.trim(),
    _companyId,
    _technicianId,
    '${_date.year}-${_date.month}-${_date.day}',
    _unitRows.map((row) => row.signature).join(','),
    '$_sharedInstall:${_shareRows.map((row) => row.signature).join(';')}',
  ].join('|');

  bool get _dirty => _signature() != _initialSignature;

  Future<void> _onPopInvoked(bool didPop, Object? result) async {
    if (didPop) return;
    final l = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.discardChangesTitle),
        content: Text(l.discardChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.leavePage),
          ),
        ],
      ),
    );
    if (leave != true || !mounted) return;
    setState(() => _leaving = true);
    if (context.canPop()) context.pop();
  }

  // ---------------------------------------------------------------------
  // Submit
  // ---------------------------------------------------------------------

  double? get _parsedAmount {
    final raw = NumeralNormalizer.toWesternDigits(
      _amountController.text,
    ).trim();
    if (raw.isEmpty) return 0;
    final value = double.tryParse(raw);
    if (value == null || value < 0 || !value.isFinite) return null;
    return value;
  }

  String _normalizedContact() {
    final trimmed = NumeralNormalizer.toWesternDigits(
      _clientContactController.text,
    ).trim();
    final hasPlus = trimmed.startsWith('+');
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    return hasPlus ? '+$digits' : digits;
  }

  JobModel _buildJob(List<AcUnit> units) {
    final amount = _parsedAmount ?? 0;
    InvoiceCharges? charges = _baseJob?.charges;
    if (amount > 0) {
      charges = (charges ?? const InvoiceCharges()).copyWith(
        deliveryCharge: true,
        deliveryAmount: amount,
      );
    } else if (charges != null) {
      charges = charges.copyWith(deliveryCharge: false, deliveryAmount: 0);
    }
    final template =
        _baseJob ?? const JobModel(invoiceNumber: '', clientName: '');
    final shares = _sharedInstall
        ? buildTechnicianShares(_shareRows)
        : const <TechnicianShare>[];
    return template.copyWith(
      invoiceNumber: _invoiceController.text.trim(),
      clientName: _clientNameController.text.trim(),
      clientContact: _normalizedContact(),
      customerCity: _cityController.text.trim(),
      customerArea: _areaController.text.trim(),
      jobType: _jobType,
      companyId: _companyId,
      companyName: _companyName,
      acUnits: units,
      charges: charges,
      date: _date,
      technicianId: shares.isEmpty ? _technicianId : shares.first.technicianId,
      technicianName: shares.isEmpty
          ? (_baseJob?.technicianId == _technicianId
                ? _baseJob!.technicianName
                : '')
          : shares.first.technicianName,
      technicianPhone: shares.isEmpty
          ? (_baseJob?.technicianId == _technicianId
                ? _baseJob!.technicianPhone
                : '')
          : shares.first.technicianPhone,
      technicianShares: shares,
      note: _noteController.text.trim(),
    );
  }

  Future<void> _submit() async {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final units = _jobType == JobType.maintenance
        ? const <AcUnit>[]
        : _unitRows
              .map((row) => row.toUnit())
              .whereType<AcUnit>()
              .toList(growable: false);
    if (_jobType == JobType.installation && units.isEmpty) {
      AppFeedback.error(context, message: l.addServiceFirst);
      return;
    }
    final sharesHint = _sharedInstall
        ? sharesValidationHint(
            l,
            rows: _shareRows,
            unitsByType: unitsByTypeOf(units),
          )
        : null;
    if (sharesHint != null) {
      AppFeedback.error(context, message: sharesHint);
      return;
    }
    setState(() => _saving = true);
    final job = _buildJob(units);
    try {
      final repository = ref.read(jobRepositoryProvider);
      if (_isEditing) {
        await repository.updateJob(job);
      } else {
        await repository.createJob(
          job,
          dailyInvoiceId: _sourceDailyInvoiceId,
          recordIntake: true,
        );
      }
      if (!mounted) return;
      _leaving = true;
      AppFeedback.success(
        context,
        message: _isEditing ? l.entryUpdated : l.jobSaved,
      );
      if (context.canPop()) {
        context.pop();
      } else {
        setState(() {
          _formKey.currentState?.reset();
          _sourceConsumed = true;
          _invoiceController.clear();
          _clientNameController.clear();
          _clientContactController.clear();
          _cityController.clear();
          _areaController.clear();
          _amountController.clear();
          _noteController.clear();
          _replaceUnitRows(const [AcUnit(type: AppConstants.unitTypeSplitAc)]);
          _shareRows.clear();
          _sharedInstall = false;
          if (!_historical) {
            _date = AppFormatters.startOfDay();
          }
          _saving = false;
          _formGeneration++;
          _initialSignature = _signature();
          _leaving = false;
        });
        context.go('/today');
      }
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppFeedback.error(context, message: error.message(locale));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2018),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (picked != null && mounted) {
      setState(() {
        _date = AppFormatters.startOfDay(picked);
        if (_date != AppFormatters.startOfDay()) {
          _historical = true;
        }
      });
    }
  }

  // ---------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final editId = _editJobId;
    if (editId != null && !_populated) {
      final jobAsync = ref.watch(jobDetailProvider(editId));
      return jobAsync.when(
        loading: () => _messageScaffold(const ArcticShimmer(count: 4)),
        error: (error, _) => _messageScaffold(
          _errorBody(
            error,
            onRetry: () => ref.invalidate(jobDetailProvider(editId)),
          ),
        ),
        data: (job) {
          if (job == null) {
            return _messageScaffold(_errorBody(JobException.notFound()));
          }
          _populateFromJob(job);
          return _buildForm(context);
        },
      );
    }
    final dailyId = _sourceDailyInvoiceId;
    if (dailyId != null && !_populated) {
      final dailyAsync = ref.watch(submitJobDailyInvoiceProvider(dailyId));
      return dailyAsync.when(
        loading: () => _messageScaffold(const ArcticShimmer(count: 4)),
        error: (error, _) => _messageScaffold(
          _errorBody(
            error,
            onRetry: () =>
                ref.invalidate(submitJobDailyInvoiceProvider(dailyId)),
          ),
        ),
        data: (invoice) {
          if (invoice == null) {
            return _messageScaffold(_errorBody(JobException.notFound()));
          }
          _populateFromDailyInvoice(invoice);
          return _buildForm(context);
        },
      );
    }
    return _buildForm(context);
  }

  Widget _messageScaffold(Widget child) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: _isEditing ? null : const ShellMenuButton(),
        title: Text(_isEditing ? l.editJob : l.ingestTodayJobs),
      ),
      body: AppScaffoldBody(
        padding: const EdgeInsets.all(ArcticSpacing.lg),
        child: child,
      ),
    );
  }

  Widget _errorBody(Object error, {VoidCallback? onRetry}) {
    final exception = error is AppException ? error : JobException.loadFailed();
    return Center(
      child: SingleChildScrollView(
        child: ErrorCard(
          exception: exception,
          locale: Localizations.localeOf(context).languageCode,
          onRetry: onRetry,
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final l = context.l10n;
    final phoneCountry = ref.watch(defaultPhoneCountryProvider);
    final defaultPhoneCountry = phoneCountry.value ?? PhoneNormalizer.pakistan;
    final phoneCountryError = phoneCountry.error;
    return PopScope(
      canPop: _leaving || !_dirty,
      onPopInvokedWithResult: _onPopInvoked,
      child: Scaffold(
        appBar: AppBar(
          leading: _isEditing ? null : const ShellMenuButton(),
          title: Text(_isEditing ? l.editJob : l.ingestTodayJobs),
          actions: [
            if (!_isEditing)
              IconButton(
                key: const Key('ingest-upload-excel'),
                tooltip: l.intakeUploadExcel,
                onPressed: _saving
                    ? null
                    : () => context.push(
                        Uri(
                          path: '/invoices/import',
                          queryParameters: {
                            'today': _historical ? '0' : '1',
                            'type': _jobType.name,
                          },
                        ).toString(),
                      ),
                icon: const Icon(Icons.upload_file_outlined),
              ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: AppScaffoldBody(
            key: ValueKey(_formGeneration),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(ArcticSpacing.lg),
                    children: [
                      if (!_isEditing)
                        IngestionPeriodSelector(
                          historical: _historical,
                          enabled: !_saving,
                          onChanged: (historical) => setState(() {
                            _historical = historical;
                            if (!historical) {
                              _date = AppFormatters.startOfDay();
                            }
                          }),
                        ),
                      JobTypeSelector(
                        value: _jobType,
                        onChanged: _saving
                            ? null
                            : (value) => setState(() {
                                _jobType = value;
                                if (value == JobType.maintenance) {
                                  _sharedInstall = false;
                                  _shareRows.clear();
                                }
                              }),
                      ),
                      _sectionHeader(l.invoiceDetails),
                      CompanySelectorField(
                        labelText: l.company,
                        selectedCompanyId: _companyId.isEmpty
                            ? null
                            : _companyId,
                        enabled: !_saving,
                        onChanged: (company) => setState(() {
                          _companyId = company?.id ?? '';
                          _companyName = company?.name ?? '';
                        }),
                        validator: (value) {
                          final companies =
                              ref.read(activeCompaniesProvider).value ??
                              const <CompanyModel>[];
                          final selected = value ?? '';
                          if (companies.isNotEmpty && selected.isEmpty) {
                            return l.required;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: ArcticSpacing.md),
                      TextFormField(
                        key: const Key('submit-job-invoice'),
                        controller: _invoiceController,
                        enabled: !_saving,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          const WesternDigitsInputFormatter(),
                          LengthLimitingTextInputFormatter(40),
                        ],
                        decoration: InputDecoration(
                          labelText: l.invoiceNumber,
                          prefixIcon: const Icon(Icons.receipt_long_outlined),
                        ),
                        validator: (value) =>
                            (value ?? '').trim().isEmpty ? l.required : null,
                      ),
                      const SizedBox(height: ArcticSpacing.md),
                      _dateField(context),
                      _sectionHeader(l.client),
                      TextFormField(
                        key: const Key('submit-job-client-name'),
                        controller: _clientNameController,
                        enabled: !_saving,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [LengthLimitingTextInputFormatter(80)],
                        decoration: InputDecoration(
                          labelText: l.clientName,
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                        ),
                        validator: (value) =>
                            (value ?? '').trim().isEmpty ? l.required : null,
                      ),
                      const SizedBox(height: ArcticSpacing.md),
                      if (phoneCountry.hasError)
                        ErrorCard(
                          exception: phoneCountryError is AppException
                              ? phoneCountryError
                              : NetworkException.syncFailed(),
                          locale: Localizations.localeOf(context).languageCode,
                          onRetry: () =>
                              ref.invalidate(defaultPhoneCountryProvider),
                        ),
                      PhoneInputField(
                        key: const Key('submit-job-client-contact'),
                        defaultCountry: defaultPhoneCountry,
                        initialValue: _clientContactController.text.isEmpty
                            ? null
                            : TechnicianPhone(
                                e164: _clientContactController.text,
                              ),
                        labelText: l.clientContact,
                        onChanged: (phone) =>
                            _clientContactController.text = phone?.e164 ?? '',
                      ),
                      const SizedBox(height: ArcticSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              key: const Key('ingest-customer-city'),
                              controller: _cityController,
                              enabled: !_saving,
                              decoration: InputDecoration(
                                labelText: l.intakeCustomerCity,
                              ),
                              maxLength: 120,
                            ),
                          ),
                          const SizedBox(width: ArcticSpacing.sm),
                          Expanded(
                            child: TextFormField(
                              key: const Key('ingest-customer-area'),
                              controller: _areaController,
                              enabled: !_saving,
                              decoration: InputDecoration(
                                labelText: l.intakeCustomerArea,
                              ),
                              maxLength: 120,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: ArcticSpacing.md),
                      TechnicianPicker(
                        key: const Key('submit-job-technician'),
                        selectedId: _technicianId.isEmpty
                            ? null
                            : _technicianId,
                        enabled: !_saving,
                        allowNone: true,
                        onChanged: (technician) => setState(() {
                          _technicianId = technician?.id ?? '';
                        }),
                      ),
                      if (_jobType == JobType.installation) ...[
                        _sectionHeader(l.units),
                        _UnitRows(
                          rows: _unitRows,
                          enabled: !_saving,
                          onAdd: () =>
                              setState(() => _unitRows.add(_UnitRowData())),
                          onRemove: _removeUnitRow,
                          onTypeChanged: (index, type) =>
                              setState(() => _unitRows[index].type = type),
                        ),
                        SubmitJobSharesEditor(
                          shared: _sharedInstall,
                          rows: _shareRows,
                          unitsByType: unitsByTypeOf(
                            _unitRows
                                .map((row) => row.toUnit())
                                .whereType<AcUnit>()
                                .toList(growable: false),
                          ),
                          enabled: !_saving,
                          onSharedChanged: _setSharedInstall,
                          onChanged: () => setState(() {}),
                        ),
                      ],
                      _sectionHeader(l.additionalCharges),
                      TextFormField(
                        key: const Key('submit-job-amount'),
                        controller: _amountController,
                        enabled: !_saving,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          const WesternDigitsInputFormatter(),
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: InputDecoration(
                          labelText: l.amountSar,
                          prefixIcon: const Icon(Icons.payments_outlined),
                        ),
                        validator: (_) =>
                            _parsedAmount == null ? l.enterValidAmount : null,
                      ),
                      const SizedBox(height: ArcticSpacing.md),
                      TextFormField(
                        key: const Key('submit-job-notes'),
                        controller: _noteController,
                        enabled: !_saving,
                        maxLines: 3,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(500),
                        ],
                        decoration: InputDecoration(
                          labelText: l.notesLabel,
                          prefixIcon: const Icon(Icons.notes_rounded),
                        ),
                      ),
                      const SizedBox(height: ArcticSpacing.xl),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    ArcticSpacing.lg,
                    ArcticSpacing.sm,
                    ArcticSpacing.lg,
                    ArcticSpacing.md,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('submit-job-save'),
                      onPressed: _saving ? null : _submit,
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(l.save),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Toggles shared install. The first time it turns on, seeds the editor
  /// with the lead technician plus one empty row (minimum team of two).
  void _setSharedInstall(bool value) {
    setState(() {
      _sharedInstall = value;
      if (!value || _shareRows.isNotEmpty) return;
      final lead = _technicianId.isEmpty
          ? null
          : ref.read(technicianByIdProvider(_technicianId));
      _shareRows.addAll([
        SubmitJobShareRowData(
          technicianId: lead?.id ?? '',
          technicianName: lead?.displayName ?? '',
          technicianPhone: lead?.primaryPhone ?? '',
        ),
        SubmitJobShareRowData(),
      ]);
    });
  }

  void _removeUnitRow(int index) {
    final row = _unitRows.removeAt(index);
    setState(() {});
    // Dispose after the frame so the removed field detaches first.
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  Widget _sectionHeader(String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: ArcticSpacing.lg,
        bottom: ArcticSpacing.sm,
      ),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _dateField(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      button: true,
      label: '${l.date}: ${AppFormatters.date(_date)}',
      child: ExcludeSemantics(
        child: InkWell(
          key: const Key('submit-job-date'),
          borderRadius: ArcticRadius.mdAll,
          onTap: _saving ? null : _pickDate,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l.date,
              prefixIcon: const Icon(Icons.event_rounded),
              suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
            ),
            child: Text(AppFormatters.date(_date)),
          ),
        ),
      ),
    );
  }
}
