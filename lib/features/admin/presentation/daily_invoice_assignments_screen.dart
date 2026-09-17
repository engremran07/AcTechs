import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/excel_export.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/admin/data/daily_invoice_assignment_repository.dart';
import 'package:ac_techs/features/admin/providers/admin_providers.dart';
import 'package:ac_techs/features/admin/providers/company_providers.dart';
import 'package:ac_techs/features/admin/providers/daily_invoice_assignment_providers.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: Text(l.dailyDispatchTitle),
        actions: [
          IconButton(
            onPressed: _pickDay,
            icon: const Icon(Icons.calendar_month),
            tooltip: l.selectDate,
          ),
          if (assignments.value case final items?)
            IconButton(
              onPressed: items.isEmpty
                  ? null
                  : () => ExcelExport.exportDailyAssignmentsToExcel(
                      assignments: items,
                    ),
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
                            onTap: () => _reassign(item),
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
