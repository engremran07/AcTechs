import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/excel_export.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/services/xlsx_reader.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/admin/data/daily_invoice_assignment_repository.dart';
import 'package:ac_techs/features/admin/data/daily_invoice_reconciler.dart';
import 'package:ac_techs/features/admin/providers/admin_providers.dart';
import 'package:ac_techs/features/admin/providers/company_providers.dart';
import 'package:ac_techs/features/admin/providers/daily_invoice_assignment_providers.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

List<Map<String, String>> _parseDailyInvoiceWorkbook(Uint8List bytes) {
  final workbook = XlsxReader.tryDecode(bytes);
  if (workbook == null || workbook.tables.isEmpty) return const [];
  final rows = <Map<String, String>>[];
  for (final sheet in workbook.tables.values) {
    if (sheet.rows.length < 2) continue;
    final headers = sheet.rows.first.map((cell) {
      return cell?.value?.toString().trim().toLowerCase() ?? '';
    }).toList();
    int index(String key) =>
        headers.indexWhere((header) => header == key || header.contains(key));
    final invoiceIndex = index('invoice');
    if (invoiceIndex < 0) continue;
    String value(List<dynamic> row, String key) {
      final column = index(key);
      if (column < 0 || column >= row.length) return '';
      return NumeralNormalizer.normalizeForDisplay(
        row[column]?.value?.toString().trim() ?? '',
      );
    }

    for (final row in sheet.rows.skip(1)) {
      final invoice = InvoiceUtils.normalize(value(row, 'invoice'));
      if (invoice.isEmpty) continue;
      rows.add({
        'invoice': invoice,
        'customerName': value(row, 'customer'),
        'customerPhone': value(row, 'phone'),
        'location': value(row, 'location'),
        'description': value(row, 'description'),
        'splitInstall': value(row, 'split install'),
        'splitUninstall': value(row, 'split uninstall'),
        'windowInstall': value(row, 'window install'),
        'windowUninstall': value(row, 'window uninstall'),
        'freestandingInstall': value(row, 'freestanding install'),
        'freestandingUninstall': value(row, 'freestanding uninstall'),
        'techId': value(row, 'technician id'),
        'techName': value(row, 'technician name'),
        'techPhone': value(row, 'technician phone'),
      });
    }
  }
  return rows;
}

class DailyInvoiceAssignmentsScreen extends ConsumerStatefulWidget {
  const DailyInvoiceAssignmentsScreen({super.key});

  @override
  ConsumerState<DailyInvoiceAssignmentsScreen> createState() =>
      _DailyInvoiceAssignmentsScreenState();
}

class _DailyInvoiceAssignmentsScreenState
    extends ConsumerState<DailyInvoiceAssignmentsScreen> {
  CompanyModel? _company;
  DateTime _day = DateTime.now();

  String _requestTypeLabel(AppLocalizations l, DailyInvoiceRequestType type) =>
      switch (type) {
        DailyInvoiceRequestType.installation => l.requestInstallation,
        DailyInvoiceRequestType.servicing => l.requestServicing,
        DailyInvoiceRequestType.maintenance => l.requestMaintenance,
      };

  String _statusLabel(
    AppLocalizations l,
    DailyInvoiceAssignmentStatus status,
  ) => switch (status) {
    DailyInvoiceAssignmentStatus.unassigned => l.unassigned,
    DailyInvoiceAssignmentStatus.assigned => l.assigned,
    DailyInvoiceAssignmentStatus.accepted => l.accepted,
    DailyInvoiceAssignmentStatus.inProgress => l.inProgress,
    DailyInvoiceAssignmentStatus.awaitingOutcome => l.awaitingOutcome,
    DailyInvoiceAssignmentStatus.postponed => l.postponed,
    DailyInvoiceAssignmentStatus.completed => l.completed,
    DailyInvoiceAssignmentStatus.unableToComplete => l.unableToComplete,
    DailyInvoiceAssignmentStatus.cancelled => l.cancelled,
    DailyInvoiceAssignmentStatus.disputed => l.disputed,
    DailyInvoiceAssignmentStatus.closed => l.closed,
  };

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _day,
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _uploadExcel() async {
    final l = AppLocalizations.of(context)!;
    final company = _company;
    if (company == null) {
      AppFeedback.error(context, message: l.selectCompany);
      return;
    }
    final picked = await FilePicker.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: const ['xlsx', 'xls'],
    );
    final bytes = picked?.files.single.bytes;
    if (bytes == null) return;
    final user = ref.read(currentUserProvider).value;
    final parsed = await compute(_parseDailyInvoiceWorkbook, bytes);
    final day = DateTime(_day.year, _day.month, _day.day);
    final assignments = parsed
        .map((row) {
          int count(String key) => int.tryParse(row[key] ?? '') ?? 0;
          final techId = row['techId'] ?? '';
          final techName = row['techName'] ?? '';
          final mode = techId.isNotEmpty || techName.isNotEmpty
              ? (techId.isNotEmpty
                    ? DailyInvoiceAssignmentMode.registered
                    : DailyInvoiceAssignmentMode.nameOnly)
              : DailyInvoiceAssignmentMode.unassigned;
          return DailyInvoiceAssignmentModel(
            companyId: company.id,
            companyName: company.name,
            invoiceNumber: row['invoice'] ?? '',
            customerName: row['customerName'] ?? '',
            customerPhone: row['customerPhone'] ?? '',
            location: row['location'] ?? '',
            description: row['description'] ?? '',
            splitInstallUnits: count('splitInstall'),
            splitUninstallUnits: count('splitUninstall'),
            windowInstallUnits: count('windowInstall'),
            windowUninstallUnits: count('windowUninstall'),
            freestandingInstallUnits: count('freestandingInstall'),
            freestandingUninstallUnits: count('freestandingUninstall'),
            scheduledDate: day,
            assignmentMode: mode,
            assignedTechId: techId,
            assignedTechName: techName,
            assignedTechPhone: row['techPhone'] ?? '',
            status: mode == DailyInvoiceAssignmentMode.unassigned
                ? DailyInvoiceAssignmentStatus.unassigned
                : DailyInvoiceAssignmentStatus.assigned,
            createdBy: user?.uid ?? '',
            createdByName: user?.name ?? '',
            updatedBy: user?.uid ?? '',
            updatedByName: user?.name ?? '',
          );
        })
        .toList(growable: false);
    await ref
        .read(dailyInvoiceAssignmentRepositoryProvider)
        .importAssignments(assignments);
    if (!mounted) return;
    AppFeedback.success(context, message: l.dailyInvoiceUploaded);
  }

  Future<void> _createAssignment() async {
    final l = AppLocalizations.of(context)!;
    final company = _company;
    if (company == null) {
      AppFeedback.error(context, message: l.selectCompany);
      return;
    }
    final invoice = TextEditingController();
    final client = TextEditingController();
    final phone = TextEditingController();
    final location = TextEditingController();
    final description = TextEditingController();
    final splitInstall = TextEditingController();
    final splitUninstall = TextEditingController();
    final windowInstall = TextEditingController();
    final windowUninstall = TextEditingController();
    final freestandingInstall = TextEditingController();
    final freestandingUninstall = TextEditingController();
    final nameOnly = TextEditingController();
    final nameOnlyPhone = TextEditingController();
    var requestType = DailyInvoiceRequestType.installation;
    var mode = DailyInvoiceAssignmentMode.unassigned;
    UserModel? selectedTech;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l.dailyDispatchCreate),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: invoice,
                decoration: InputDecoration(labelText: l.invoiceNumber),
              ),
              TextField(
                controller: client,
                decoration: InputDecoration(labelText: l.clientName),
              ),
              TextField(
                controller: phone,
                decoration: InputDecoration(labelText: l.clientContact),
              ),
              TextField(
                controller: location,
                decoration: InputDecoration(labelText: l.location),
              ),
              TextField(
                controller: description,
                decoration: InputDecoration(labelText: l.descriptionLabel),
              ),
              ...[
                (l.splitInstallUnits, splitInstall),
                (l.splitUninstallUnits, splitUninstall),
                (l.windowInstallUnits, windowInstall),
                (l.windowUninstallUnits, windowUninstall),
                (l.freestandingInstallUnits, freestandingInstall),
                (l.freestandingUninstallUnits, freestandingUninstall),
              ].map(
                (entry) => TextField(
                  controller: entry.$2,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    const WesternDigitsInputFormatter(),
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(labelText: entry.$1),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<DailyInvoiceRequestType>(
                initialValue: requestType,
                decoration: InputDecoration(labelText: l.dailyRequestType),
                items: [
                  DropdownMenuItem(
                    value: DailyInvoiceRequestType.installation,
                    child: Text(l.requestInstallation),
                  ),
                  DropdownMenuItem(
                    value: DailyInvoiceRequestType.servicing,
                    child: Text(l.requestServicing),
                  ),
                  DropdownMenuItem(
                    value: DailyInvoiceRequestType.maintenance,
                    child: Text(l.requestMaintenance),
                  ),
                ],
                onChanged: (value) =>
                    setDialogState(() => requestType = value ?? requestType),
              ),
              DropdownButtonFormField<DailyInvoiceAssignmentMode>(
                initialValue: mode,
                decoration: InputDecoration(labelText: l.dailyAssignment),
                items: [
                  DropdownMenuItem(
                    value: DailyInvoiceAssignmentMode.unassigned,
                    child: Text(l.unassigned),
                  ),
                  DropdownMenuItem(
                    value: DailyInvoiceAssignmentMode.registered,
                    child: Text(l.registeredTechnician),
                  ),
                  DropdownMenuItem(
                    value: DailyInvoiceAssignmentMode.nameOnly,
                    child: Text(l.nameOnlyTechnician),
                  ),
                ],
                onChanged: (value) =>
                    setDialogState(() => mode = value ?? mode),
              ),
              if (mode == DailyInvoiceAssignmentMode.registered)
                Consumer(
                  builder: (context, ref, _) {
                    final users =
                        ref.watch(allTechniciansProvider).value ??
                        const <UserModel>[];
                    return DropdownButtonFormField<UserModel>(
                      initialValue: selectedTech,
                      decoration: InputDecoration(labelText: l.technician),
                      items: users
                          .where((user) => user.isActive)
                          .map(
                            (user) => DropdownMenuItem(
                              value: user,
                              child: Text(user.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setDialogState(() => selectedTech = value),
                    );
                  },
                ),
              if (mode == DailyInvoiceAssignmentMode.nameOnly)
                Column(
                  children: [
                    TextField(
                      controller: nameOnly,
                      decoration: InputDecoration(labelText: l.name),
                    ),
                    TextField(
                      controller: nameOnlyPhone,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(labelText: l.clientContact),
                    ),
                  ],
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    if (invoice.text.trim().isEmpty ||
        (mode == DailyInvoiceAssignmentMode.registered &&
            selectedTech == null) ||
        (mode == DailyInvoiceAssignmentMode.nameOnly &&
            nameOnly.text.trim().isEmpty)) {
      AppFeedback.error(context, message: l.required);
      return;
    }
    final user = ref.read(currentUserProvider).value;
    final assignedName = mode == DailyInvoiceAssignmentMode.registered
        ? selectedTech?.name ?? ''
        : nameOnly.text.trim();
    final assignedId = mode == DailyInvoiceAssignmentMode.registered
        ? selectedTech?.uid ?? ''
        : '';
    final assignedPhone = mode == DailyInvoiceAssignmentMode.registered
        ? selectedTech?.phone ?? ''
        : nameOnlyPhone.text.trim();
    final assignment = DailyInvoiceAssignmentModel(
      companyId: company.id,
      companyName: company.name,
      invoiceNumber: invoice.text.trim(),
      customerName: client.text.trim(),
      customerPhone: phone.text.trim(),
      location: location.text.trim(),
      description: description.text.trim(),
      splitInstallUnits: int.tryParse(splitInstall.text) ?? 0,
      splitUninstallUnits: int.tryParse(splitUninstall.text) ?? 0,
      windowInstallUnits: int.tryParse(windowInstall.text) ?? 0,
      windowUninstallUnits: int.tryParse(windowUninstall.text) ?? 0,
      freestandingInstallUnits: int.tryParse(freestandingInstall.text) ?? 0,
      freestandingUninstallUnits: int.tryParse(freestandingUninstall.text) ?? 0,
      requestType: requestType,
      scheduledDate: DateTime(_day.year, _day.month, _day.day),
      assignmentMode: mode,
      assignedTechId: assignedId,
      assignedTechName: assignedName,
      assignedTechPhone: assignedPhone,
      status: mode == DailyInvoiceAssignmentMode.unassigned
          ? DailyInvoiceAssignmentStatus.unassigned
          : DailyInvoiceAssignmentStatus.assigned,
      createdBy: user?.uid ?? '',
      createdByName: user?.name ?? '',
      updatedBy: user?.uid ?? '',
      updatedByName: user?.name ?? '',
    );
    try {
      await ref
          .read(dailyInvoiceAssignmentRepositoryProvider)
          .createAssignment(assignment);
      ref.invalidate(
        dailyInvoiceAssignmentsForDayProvider((
          companyId: company.id,
          day: _day,
        )),
      );
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(
          context,
          message: error.message(Localizations.localeOf(context).languageCode),
        );
      }
    }
  }

  Future<void> _reassign(DailyInvoiceAssignmentModel item) async {
    final l = AppLocalizations.of(context)!;
    final name = TextEditingController(text: item.assignedTechName);
    final phone = TextEditingController(text: item.assignedTechPhone);
    var mode = item.assignmentMode;
    UserModel? selectedTech;
    final users = ref.read(allTechniciansProvider).value ?? const <UserModel>[];
    if (item.assignedTechId.isNotEmpty) {
      selectedTech = users
          .where((user) => user.uid == item.assignedTechId)
          .firstOrNull;
    }
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.dailyAssignment),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<DailyInvoiceAssignmentMode>(
                initialValue: mode,
                items: [
                  DropdownMenuItem(
                    value: DailyInvoiceAssignmentMode.unassigned,
                    child: Text(l.unassigned),
                  ),
                  DropdownMenuItem(
                    value: DailyInvoiceAssignmentMode.registered,
                    child: Text(l.registeredTechnician),
                  ),
                  DropdownMenuItem(
                    value: DailyInvoiceAssignmentMode.nameOnly,
                    child: Text(l.nameOnlyTechnician),
                  ),
                ],
                onChanged: (value) => setState(() => mode = value ?? mode),
              ),
              if (mode == DailyInvoiceAssignmentMode.registered)
                DropdownButtonFormField<UserModel>(
                  initialValue: selectedTech,
                  decoration: InputDecoration(labelText: l.technician),
                  items: users
                      .where((user) => user.isActive)
                      .map(
                        (user) => DropdownMenuItem(
                          value: user,
                          child: Text(user.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => selectedTech = value),
                ),
              if (mode == DailyInvoiceAssignmentMode.nameOnly) ...[
                TextField(
                  controller: name,
                  decoration: InputDecoration(labelText: l.name),
                ),
                TextField(
                  controller: phone,
                  decoration: InputDecoration(labelText: l.clientContact),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final assignedName = mode == DailyInvoiceAssignmentMode.registered
        ? selectedTech?.name ?? ''
        : name.text.trim();
    final assignedId = mode == DailyInvoiceAssignmentMode.registered
        ? selectedTech?.uid ?? ''
        : '';
    final assignedPhone = mode == DailyInvoiceAssignmentMode.registered
        ? selectedTech?.phone ?? ''
        : phone.text.trim();
    try {
      await ref
          .read(dailyInvoiceAssignmentRepositoryProvider)
          .updateAssignment(
            id: item.id,
            assignmentMode: mode,
            assignedTechId: assignedId,
            assignedTechName: assignedName,
            assignedTechPhone: assignedPhone,
            updatedBy: user.uid,
            updatedByName: user.name,
          );
      ref.invalidate(
        dailyInvoiceAssignmentsForDayProvider((
          companyId: item.companyId,
          day: _day,
        )),
      );
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(
          context,
          message: error.message(Localizations.localeOf(context).languageCode),
        );
      }
    }
  }

  Future<void> _manage(DailyInvoiceAssignmentModel item) async {
    final l = AppLocalizations.of(context)!;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l.dailyEdit),
              onTap: () => Navigator.pop(sheetContext, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.assignment_ind_outlined),
              title: Text(l.dailyAssignment),
              onTap: () => Navigator.pop(sheetContext, 'assign'),
            ),
            if (item.assignmentMode == DailyInvoiceAssignmentMode.nameOnly &&
                !item.isTerminal)
              ListTile(
                leading: const Icon(Icons.fact_check_outlined),
                title: Text(l.dailyOutcomeUpdate),
                onTap: () => Navigator.pop(sheetContext, 'external_outcome'),
              ),
            ListTile(
              leading: const Icon(Icons.history_outlined),
              title: Text(l.dailyHistory),
              onTap: () => Navigator.pop(sheetContext, 'history'),
            ),
            if (item.approvalStatus != DailyInvoiceApprovalStatus.approved)
              ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: Text(l.dailyApprove),
                onTap: () => Navigator.pop(sheetContext, 'approve'),
              ),
            if (item.approvalStatus != DailyInvoiceApprovalStatus.approved)
              ListTile(
                leading: const Icon(Icons.undo_outlined),
                title: Text(l.reject),
                onTap: () => Navigator.pop(sheetContext, 'reject'),
              ),
            if (!item.isTerminal)
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(l.dailyClose),
                onTap: () => Navigator.pop(sheetContext, 'close'),
              ),
            if (!item.isDeleted)
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: Text(l.dailyArchive),
                onTap: () => Navigator.pop(sheetContext, 'archive'),
              ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (action == 'assign') {
      await _reassign(item);
      return;
    }
    if (action == 'edit') {
      await _editDetails(item);
      return;
    }
    if (action == 'history') {
      await _showHistory(item);
      return;
    }
    if (action == 'external_outcome') {
      await _recordExternalOutcome(item);
      return;
    }
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final repository = ref.read(dailyInvoiceAssignmentRepositoryProvider);
    try {
      switch (action) {
        case 'approve':
          await repository.updateApproval(
            id: item.id,
            approvalStatus: DailyInvoiceApprovalStatus.approved,
            updatedBy: user.uid,
            updatedByName: user.name,
          );
        case 'reject':
          final note = await _promptNote(l.rejectReason);
          if (note == null || !mounted) return;
          await repository.updateApproval(
            id: item.id,
            approvalStatus: DailyInvoiceApprovalStatus.needsCorrection,
            updatedBy: user.uid,
            updatedByName: user.name,
            approvalNote: note,
          );
        case 'close':
          await repository.closeAssignment(
            id: item.id,
            updatedBy: user.uid,
            updatedByName: user.name,
          );
        case 'archive':
          await repository.archive(
            item.id,
            updatedBy: user.uid,
            updatedByName: user.name,
          );
      }
      if (mounted) {
        ref.invalidate(
          dailyInvoiceAssignmentsForDayProvider((
            companyId: item.companyId,
            day: _day,
          )),
        );
        AppFeedback.success(context, message: l.jobSaved);
      }
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(
          context,
          message: error.message(Localizations.localeOf(context).languageCode),
        );
      }
    }
  }

  Future<String?> _promptNote(String title) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)!.statusNote,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: Text(AppLocalizations.of(context)!.save),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _recordExternalOutcome(DailyInvoiceAssignmentModel item) async {
    final l = AppLocalizations.of(context)!;
    final note = TextEditingController(text: item.statusNote);
    var status = item.status == DailyInvoiceAssignmentStatus.unassigned
        ? DailyInvoiceAssignmentStatus.completed
        : item.status;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.dailyOutcomeUpdate),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<DailyInvoiceAssignmentStatus>(
                initialValue: status,
                decoration: InputDecoration(labelText: l.updateStatus),
                items:
                    const [
                          DailyInvoiceAssignmentStatus.assigned,
                          DailyInvoiceAssignmentStatus.inProgress,
                          DailyInvoiceAssignmentStatus.completed,
                          DailyInvoiceAssignmentStatus.postponed,
                          DailyInvoiceAssignmentStatus.unableToComplete,
                          DailyInvoiceAssignmentStatus.cancelled,
                        ]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value.firestoreValue),
                          ),
                        )
                        .toList(),
                onChanged: (value) => setState(() => status = value ?? status),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: note,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.statusNote),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
    final statusNote = note.text.trim();
    note.dispose();
    if (saved != true || !mounted) return;
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    try {
      await ref
          .read(dailyInvoiceAssignmentRepositoryProvider)
          .updateOutcome(
            id: item.id,
            status: status,
            statusNote: statusNote,
            updatedBy: user.uid,
            updatedByName: user.name,
          );
      if (!mounted) return;
      ref.invalidate(
        dailyInvoiceAssignmentsForDayProvider((
          companyId: item.companyId,
          day: _day,
        )),
      );
      AppFeedback.success(context, message: l.jobSaved);
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(
          context,
          message: error.message(Localizations.localeOf(context).languageCode),
        );
      }
    }
  }

  Future<void> _editDetails(DailyInvoiceAssignmentModel item) async {
    final l = AppLocalizations.of(context)!;
    final customer = TextEditingController(text: item.customerName);
    final phone = TextEditingController(text: item.customerPhone);
    final location = TextEditingController(text: item.location);
    final description = TextEditingController(text: item.description);
    var requestType = item.requestType;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.dailyEdit),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: customer,
                decoration: InputDecoration(labelText: l.clientName),
              ),
              TextField(
                controller: phone,
                decoration: InputDecoration(labelText: l.clientContact),
              ),
              TextField(
                controller: location,
                decoration: InputDecoration(labelText: l.location),
              ),
              TextField(
                controller: description,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.descriptionLabel),
              ),
              DropdownButtonFormField<DailyInvoiceRequestType>(
                initialValue: requestType,
                decoration: InputDecoration(labelText: l.dailyRequestType),
                items: DailyInvoiceRequestType.values
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(_requestTypeLabel(l, value)),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => requestType = value ?? requestType),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    try {
      await ref
          .read(dailyInvoiceAssignmentRepositoryProvider)
          .updateDetails(
            id: item.id,
            customerName: customer.text,
            customerPhone: phone.text,
            location: location.text,
            description: description.text,
            requestType: requestType,
            scheduledDate: item.scheduledDate ?? _day,
            updatedBy: user.uid,
            updatedByName: user.name,
          );
      if (mounted) {
        ref.invalidate(
          dailyInvoiceAssignmentsForDayProvider((
            companyId: item.companyId,
            day: _day,
          )),
        );
        AppFeedback.success(context, message: l.jobSaved);
      }
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(
          context,
          message: error.message(Localizations.localeOf(context).languageCode),
        );
      }
    }
    customer.dispose();
    phone.dispose();
    location.dispose();
    description.dispose();
  }

  Future<void> _showHistory(DailyInvoiceAssignmentModel item) async {
    final l = AppLocalizations.of(context)!;
    try {
      final entries = await ref
          .read(dailyInvoiceAssignmentRepositoryProvider)
          .fetchHistory(item.id);
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.7,
            child: entries.isEmpty
                ? Center(child: Text(l.noDataForPeriod))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return ListTile(
                        title: Text(entry['action']?.toString() ?? ''),
                        subtitle: Text(
                          '${entry['changedByName'] ?? entry['changedBy'] ?? ''}\n${entry['reason'] ?? ''}',
                        ),
                        isThreeLine: true,
                      );
                    },
                  ),
          ),
        ),
      );
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(
          context,
          message: error.message(Localizations.localeOf(context).languageCode),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final companies =
        ref.watch(activeCompaniesProvider).value ?? const <CompanyModel>[];
    final query = _company == null
        ? null
        : (companyId: _company!.id, day: _day);
    final assignments = query == null
        ? const AsyncValue<List<DailyInvoiceAssignmentModel>>.data([])
        : ref.watch(dailyInvoiceAssignmentsForDayProvider(query));
    final reconciliation = query == null
        ? const AsyncValue<DailyInvoiceReconciliation>.data(
            DailyInvoiceReconciliation(rows: [], extraJobs: []),
          )
        : ref.watch(dailyInvoiceReconciliationProvider(query));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () => AppDrawerScope.of(context).toggle(),
        ),
        title: Text(l.dailyDispatchTitle),
        actions: [
          IconButton(
            onPressed: _uploadExcel,
            icon: const Icon(Icons.upload_file_outlined),
            tooltip: l.dailyInvoiceUpload,
          ),
          IconButton(
            onPressed: _pickDay,
            icon: const Icon(Icons.calendar_month),
            tooltip: l.selectDate,
          ),
          if (assignments.value case final items?)
            IconButton(
              onPressed: items.isEmpty
                  ? null
                  : () {
                      final linkedByInvoice = {
                        for (final row
                            in reconciliation.value?.rows ??
                                const <DailyInvoiceReconciledRow>[])
                          '${row.assignment.companyId}|${InvoiceUtils.normalize(row.assignment.invoiceNumber).toLowerCase()}':
                              row.linkedJobIds,
                      };
                      final reportItems = items
                          .map(
                            (item) => item.copyWith(
                              linkedJobIds:
                                  linkedByInvoice['${item.companyId}|${InvoiceUtils.normalize(item.invoiceNumber).toLowerCase()}'] ??
                                  const <String>[],
                            ),
                          )
                          .toList(growable: false);
                      ExcelExport.exportDailyAssignmentsToExcel(
                        assignments: reportItems,
                      );
                    },
              icon: const Icon(Icons.file_download_outlined),
              tooltip: l.exportToExcel,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createAssignment,
        icon: const Icon(Icons.add),
        label: Text(l.dailyDispatchCreate),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<CompanyModel>(
              initialValue: _company,
              decoration: InputDecoration(labelText: l.company),
              items: companies
                  .map(
                    (company) => DropdownMenuItem(
                      value: company,
                      child: Text(company.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _company = value),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                AppFormatters.date(_day),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: assignments.when(
                data: (items) => items.isEmpty
                    ? Center(child: Text(l.noDataForPeriod))
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return ArcticCard(
                            onTap: () => _manage(item),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                '${item.invoiceNumber} • ${item.customerName}',
                              ),
                              subtitle: Text(
                                '${_requestTypeLabel(l, item.requestType)} • ${item.assignedTechName.isEmpty ? l.unassigned : item.assignedTechName}\n${_statusLabel(l, item.status)}',
                              ),
                              isThreeLine: true,
                              trailing: const Icon(Icons.chevron_right),
                            ),
                          );
                        },
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Text(
                    error is AppException
                        ? error.message(
                            Localizations.localeOf(context).languageCode,
                          )
                        : l.loadingFailed,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
