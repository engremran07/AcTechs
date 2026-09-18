import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/xlsx_reader.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/admin/data/device_intake_reconciler.dart';
import 'package:ac_techs/features/admin/data/device_intake_repository.dart';
import 'package:ac_techs/features/admin/providers/company_providers.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// One raw parsed intake row from the company Excel sheet. Serializable so it
/// can cross the [compute] isolate boundary.
class _ParsedIntakeRow {
  const _ParsedIntakeRow({
    required this.invoiceNumber,
    required this.customerName,
    required this.customerPhone,
    required this.deviceInfo,
  });

  final String invoiceNumber;
  final String customerName;
  final String customerPhone;
  final String deviceInfo;

  Map<String, String> toMap() => {
    'invoiceNumber': invoiceNumber,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'deviceInfo': deviceInfo,
  };

  static _ParsedIntakeRow fromMap(Map<String, String> map) => _ParsedIntakeRow(
    invoiceNumber: map['invoiceNumber'] ?? '',
    customerName: map['customerName'] ?? '',
    customerPhone: map['customerPhone'] ?? '',
    deviceInfo: map['deviceInfo'] ?? '',
  );
}

/// Parses a multi-column device-intake workbook into raw rows.
///
/// Uses raw `sheet.rows` (NOT `XlsxReader.resolvedRows`) because horizontal
/// merge fill would spill a value into adjacent typed columns (REG-023 note in
/// the numerals-and-excel rule). Eastern digits are westernized BEFORE any
/// parsing so Arabic-Indic numbers are never silently dropped (REG-022).
List<Map<String, String>> _parseDeviceIntakeSheet(Uint8List bytes) {
  final workbook = XlsxReader.tryDecode(bytes);
  if (workbook == null || workbook.tables.isEmpty) return const [];

  final rows = <Map<String, String>>[];
  for (final sheet in workbook.tables.values) {
    final sheetRows = sheet.rows;
    if (sheetRows.length < 2) continue;

    final header = sheetRows.first;
    var invoiceCol = -1;
    var nameCol = -1;
    var phoneCol = -1;
    var deviceCol = -1;
    for (var i = 0; i < header.length; i++) {
      final value = header[i]?.value?.toString().toLowerCase().trim() ?? '';
      if (value.isEmpty) continue;
      if (invoiceCol < 0 &&
          (value.contains('invoice') || value.contains('inv'))) {
        invoiceCol = i;
      } else if (nameCol < 0 &&
          (value.contains('name') ||
              value.contains('customer') ||
              value.contains('client'))) {
        nameCol = i;
      } else if (phoneCol < 0 &&
          (value.contains('phone') ||
              value.contains('mobile') ||
              value.contains('contact'))) {
        phoneCol = i;
      } else if (deviceCol < 0 &&
          (value.contains('device') ||
              value.contains('unit') ||
              value.contains('model') ||
              value.contains('item'))) {
        deviceCol = i;
      }
    }

    if (invoiceCol < 0) continue; // No invoice column → unusable sheet.

    String cell(List<dynamic> row, int col) {
      if (col < 0 || col >= row.length) return '';
      return NumeralNormalizer.normalizeForDisplay(
        row[col]?.value?.toString().trim() ?? '',
      );
    }

    for (final row in sheetRows.skip(1)) {
      final invoice = InvoiceUtils.normalize(cell(row, invoiceCol));
      if (invoice.isEmpty) continue;
      rows.add(
        _ParsedIntakeRow(
          invoiceNumber: invoice,
          customerName: cell(row, nameCol),
          customerPhone: cell(row, phoneCol),
          deviceInfo: cell(row, deviceCol),
        ).toMap(),
      );
    }
  }
  return rows;
}

class DeviceIntakeScreen extends ConsumerStatefulWidget {
  const DeviceIntakeScreen({super.key});

  @override
  ConsumerState<DeviceIntakeScreen> createState() => _DeviceIntakeScreenState();
}

class _DeviceIntakeScreenState extends ConsumerState<DeviceIntakeScreen> {
  CompanyModel? _selectedCompany;
  DateTime _selectedDate = DateTime.now();
  String? _fileName;
  bool _loading = false;
  DeviceIntakeReconciliation? _result;

  DateTime get _dayStart =>
      DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);

  DateTime get _dayEnd => DateTime(
    _selectedDate.year,
    _selectedDate.month,
    _selectedDate.day,
    23,
    59,
    59,
  );

  void _showError(String message) {
    if (!mounted) return;
    AppFeedback.error(context, message: message);
  }

  Future<void> _addManualIntake() async {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final company = _selectedCompany;
    if (company == null) {
      _showError(l.selectCompany);
      return;
    }
    final invoiceController = TextEditingController();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final locationController = TextEditingController();
    final deviceController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.deviceIntakeManualAdd),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: invoiceController,
              decoration: InputDecoration(labelText: l.invoiceNumber),
            ),
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: l.clientName),
            ),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l.clientContact),
            ),
            TextField(
              controller: locationController,
              decoration: InputDecoration(labelText: l.location),
            ),
            TextField(
              controller: deviceController,
              decoration: InputDecoration(labelText: l.descriptionLabel),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (invoiceController.text.trim().isEmpty) return;
              Navigator.pop(dialogContext, true);
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (saved != true || !mounted) {
      invoiceController.dispose();
      nameController.dispose();
      phoneController.dispose();
      locationController.dispose();
      deviceController.dispose();
      return;
    }

    try {
      final user = ref.read(currentUserProvider).value;
      await ref
          .read(deviceIntakeRepositoryProvider)
          .saveManualIntake(
            DeviceIntakeModel(
              companyId: company.id,
              companyName: company.name,
              invoiceNumber: InvoiceUtils.normalize(invoiceController.text),
              customerName: nameController.text.trim(),
              customerPhone: phoneController.text.trim(),
              location: locationController.text.trim(),
              deviceInfo: deviceController.text.trim(),
              intakeDate: _dayStart,
              createdBy: user?.uid ?? '',
              createdAt: DateTime.now(),
            ),
          );
      if (!mounted) return;
      AppFeedback.success(context, message: l.deviceIntakeManualSaved);
      await _runReconciliation();
    } on AppException catch (e) {
      _showError(e.message(locale));
    } finally {
      invoiceController.dispose();
      nameController.dispose();
      phoneController.dispose();
      locationController.dispose();
      deviceController.dispose();
    }
  }

  Future<void> _uploadIntake() async {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final company = _selectedCompany;
    if (company == null) {
      _showError(l.selectCompany);
      return;
    }

    final picked = await FilePicker.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: const ['xlsx', 'xls'],
    );
    if (picked == null ||
        picked.files.isEmpty ||
        picked.files.first.bytes == null) {
      _showError(l.importNoFileSelected);
      return;
    }

    setState(() {
      _loading = true;
      _fileName = picked.files.first.name;
      _result = null;
    });

    try {
      final parsedMaps = await compute(
        _parseDeviceIntakeSheet,
        picked.files.first.bytes!,
      );
      if (parsedMaps.isEmpty) {
        _showError(l.deviceIntakeNoRows);
        return;
      }

      final user = ref.read(currentUserProvider).value;
      final now = DateTime.now();
      final records = parsedMaps
          .map(_ParsedIntakeRow.fromMap)
          .map(
            (row) => DeviceIntakeModel(
              companyId: company.id,
              companyName: company.name,
              invoiceNumber: row.invoiceNumber,
              customerName: row.customerName,
              customerPhone: row.customerPhone,
              deviceInfo: row.deviceInfo,
              intakeDate: _dayStart,
              createdBy: user?.uid ?? '',
              createdAt: now,
            ),
          )
          .toList();

      final repo = ref.read(deviceIntakeRepositoryProvider);
      await repo.saveIntakeBatch(records);

      if (!mounted) return;
      AppFeedback.success(context, message: l.deviceIntakeUploaded);
      await _runReconciliation();
    } on AppException catch (e) {
      _showError(e.message(locale));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _runReconciliation() async {
    final l = AppLocalizations.of(context)!;
    final company = _selectedCompany;
    if (company == null) {
      _showError(l.selectCompany);
      return;
    }

    setState(() {
      _loading = true;
      _result = null;
    });

    try {
      final intakeRepo = ref.read(deviceIntakeRepositoryProvider);
      final jobRepo = ref.read(jobRepositoryProvider);

      final intake = await intakeRepo.fetchIntakeForCompany(
        company.id,
        start: _dayStart,
        end: _dayEnd,
      );
      final jobs = await jobRepo.jobsForPeriod(_dayStart, _dayEnd);
      final companyJobs = jobs
          .where((j) => j.companyId == company.id)
          .toList(growable: false);

      final reconciliation = DeviceIntakeReconciler.reconcile(
        intake: intake,
        jobs: companyJobs,
      );

      // Persist newly-matched rows so the installed status survives reloads.
      for (final row in reconciliation.rows) {
        if (row.matchedJob != null &&
            row.intake.status != DeviceIntakeStatus.installed) {
          await intakeRepo.updateIntakeOutcome(
            id: row.intake.id,
            status: DeviceIntakeStatus.installed,
            matchedJobId: row.matchedJob!.id,
          );
        }
      }

      if (!mounted) return;
      setState(() => _result = reconciliation);
    } on AppException catch (e) {
      _showError(e.message(Localizations.localeOf(context).languageCode));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editRow(DeviceIntakeReconciledRow row) async {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    if (row.matchedJob != null) {
      // Installed rows are derived from a real job — outcome is locked.
      _showError(l.deviceIntakeInstalledLocked);
      return;
    }

    final remarksController = TextEditingController(text: row.intake.remarks);
    var status = row.intake.status;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.intake.invoiceNumber,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                SegmentedButton<DeviceIntakeStatus>(
                  segments: [
                    ButtonSegment(
                      value: DeviceIntakeStatus.pending,
                      label: Text(l.deviceIntakePending),
                    ),
                    ButtonSegment(
                      value: DeviceIntakeStatus.unsuccessful,
                      label: Text(l.deviceIntakeUnsuccessful),
                    ),
                  ],
                  selected: {status},
                  onSelectionChanged: (s) =>
                      setSheetState(() => status = s.first),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: remarksController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l.deviceIntakeRemarks,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                  child: Text(l.save),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (saved != true) {
      remarksController.dispose();
      return;
    }

    try {
      final repo = ref.read(deviceIntakeRepositoryProvider);
      await repo.updateIntakeOutcome(
        id: row.intake.id,
        status: status,
        remarks: remarksController.text.trim(),
      );
      if (!mounted) return;
      AppFeedback.success(context, message: l.deviceIntakeUpdated);
      await _runReconciliation();
    } on AppException catch (e) {
      _showError(e.message(locale));
    } finally {
      remarksController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final companiesAsync = ref.watch(allCompaniesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.deviceIntakeTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l.deviceIntakeSubtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          companiesAsync.when(
            data: (companies) => DropdownButtonFormField<CompanyModel>(
              initialValue: _selectedCompany,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l.companyName,
                border: const OutlineInputBorder(),
              ),
              hint: Text(l.selectCompany),
              items: companies
                  .where((company) => company.isActive)
                  .map(
                    (company) => DropdownMenuItem(
                      value: company,
                      child: Text(company.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() {
                _selectedCompany = value;
                _result = null;
                _fileName = null;
              }),
            ),
            loading: () => const ArcticShimmer(height: 56, count: 1),
            error: (error, _) => ErrorCard(
              exception: error is AppException
                  ? error
                  : NetworkException.syncFailed(),
            ),
          ),
          const SizedBox(height: 16),
          ArcticCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.deviceIntakeDate,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(DateTime.now().year - 3, 1, 1),
                      lastDate: DateTime(DateTime.now().year + 1, 12, 31),
                    );
                    if (picked == null) return;
                    setState(() {
                      _selectedDate = picked;
                      _result = null;
                    });
                  },
                  icon: const Icon(Icons.calendar_today_rounded),
                  label: Text(AppFormatters.date(_selectedDate)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _loading ? null : _addManualIntake,
            icon: const Icon(Icons.add_task_outlined),
            label: Text(l.deviceIntakeManualAdd),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _loading ? null : _uploadIntake,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_file_outlined),
            label: Text(l.deviceIntakeUpload),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _loading ? null : _runReconciliation,
            icon: const Icon(Icons.sync_rounded),
            label: Text(l.deviceIntakeRefresh),
          ),
          if (_fileName != null) ...[
            const SizedBox(height: 8),
            Text(_fileName!, style: Theme.of(context).textTheme.bodySmall),
          ],
          if (_result != null) ...[
            const SizedBox(height: 16),
            _SummaryCard(result: _result!),
            const SizedBox(height: 16),
            ..._result!.rows.map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _IntakeRowCard(row: row, onTap: () => _editRow(row)),
              ),
            ),
            if (_result!.extraJobs.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '${l.deviceIntakeExtraJobs} (${_result!.extraJobs.length})',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: ArcticTheme.arcticWarning,
                ),
              ),
              const SizedBox(height: 8),
              ..._result!.extraJobs.map(
                (job) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ArcticCard(
                    child: Text('${job.invoiceNumber} • ${job.techName}'),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.result});

  final DeviceIntakeReconciliation result;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.deviceIntakeSummary,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text('${l.deviceIntakeExpected}: ${result.total}'),
          Text(
            '${l.deviceIntakeInstalled}: ${result.installed}',
            style: const TextStyle(color: ArcticTheme.arcticSuccess),
          ),
          Text(
            '${l.deviceIntakePending}: ${result.pending}',
            style: const TextStyle(color: ArcticTheme.arcticWarning),
          ),
          Text(
            '${l.deviceIntakeUnsuccessful}: ${result.unsuccessful}',
            style: const TextStyle(color: ArcticTheme.arcticError),
          ),
        ],
      ),
    );
  }
}

class _IntakeRowCard extends StatelessWidget {
  const _IntakeRowCard({required this.row, required this.onTap});

  final DeviceIntakeReconciledRow row;
  final VoidCallback onTap;

  Color _statusColor(DeviceIntakeStatus status) {
    switch (status) {
      case DeviceIntakeStatus.installed:
        return ArcticTheme.arcticSuccess;
      case DeviceIntakeStatus.unsuccessful:
        return ArcticTheme.arcticError;
      case DeviceIntakeStatus.pending:
        return ArcticTheme.arcticWarning;
    }
  }

  String _statusLabel(AppLocalizations l, DeviceIntakeStatus status) {
    switch (status) {
      case DeviceIntakeStatus.installed:
        return l.deviceIntakeInstalled;
      case DeviceIntakeStatus.unsuccessful:
        return l.deviceIntakeUnsuccessful;
      case DeviceIntakeStatus.pending:
        return l.deviceIntakePending;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final status = row.effectiveStatus;
    final color = _statusColor(status);
    final intake = row.intake;

    return ArcticCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  intake.invoiceNumber,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (intake.customerName.isNotEmpty)
                  Text(
                    intake.customerName,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (intake.customerPhone.isNotEmpty)
                  Text(
                    intake.customerPhone,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (intake.location.isNotEmpty)
                  Text(
                    intake.location,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (intake.deviceInfo.isNotEmpty)
                  Text(
                    intake.deviceInfo,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (intake.remarks.isNotEmpty)
                  Text(
                    intake.remarks,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            _statusLabel(l, status),
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
