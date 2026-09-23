import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/admin/data/daily_invoice_assignment_repository.dart';
import 'package:ac_techs/features/admin/providers/daily_invoice_assignment_providers.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

class AssignedDailyInvoicesScreen extends ConsumerWidget {
  const AssignedDailyInvoicesScreen({super.key});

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

  Future<void> _update(
    BuildContext context,
    WidgetRef ref,
    DailyInvoiceAssignmentModel item,
  ) async {
    final l = AppLocalizations.of(context)!;
    var status = item.status == DailyInvoiceAssignmentStatus.assigned
        ? DailyInvoiceAssignmentStatus.accepted
        : item.status;
    final note = TextEditingController(text: item.statusNote);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
        ),
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.updateStatus,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<DailyInvoiceAssignmentStatus>(
                initialValue: status,
                decoration: InputDecoration(labelText: l.status),
                items:
                    [
                          DailyInvoiceAssignmentStatus.accepted,
                          DailyInvoiceAssignmentStatus.inProgress,
                          DailyInvoiceAssignmentStatus.awaitingOutcome,
                          DailyInvoiceAssignmentStatus.completed,
                          DailyInvoiceAssignmentStatus.postponed,
                          DailyInvoiceAssignmentStatus.unableToComplete,
                          DailyInvoiceAssignmentStatus.disputed,
                        ]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(_statusLabel(l, value)),
                          ),
                        )
                        .toList(),
                onChanged: (value) => setState(() => status = value ?? status),
              ),
              TextField(
                controller: note,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.statusNote),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext, true),
                child: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
    if (saved != true || !context.mounted) return;
    DateTime? rescheduledDate;
    if (status == DailyInvoiceAssignmentStatus.postponed) {
      rescheduledDate = await showDatePicker(
        context: context,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        initialDate:
            item.rescheduledDate ?? DateTime.now().add(const Duration(days: 1)),
      );
      if (rescheduledDate == null || !context.mounted) return;
    }
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    try {
      await ref
          .read(dailyInvoiceAssignmentRepositoryProvider)
          .updateOutcome(
            id: item.id,
            status: status,
            failureReason:
                status == DailyInvoiceAssignmentStatus.unableToComplete
                ? DailyInvoiceFailureReason.other
                : null,
            statusNote: note.text,
            updatedBy: user.uid,
            updatedByName: user.name,
            outcome: switch (status) {
              DailyInvoiceAssignmentStatus.completed =>
                DailyInvoiceOutcome.completed,
              DailyInvoiceAssignmentStatus.postponed =>
                DailyInvoiceOutcome.customerPostponed,
              DailyInvoiceAssignmentStatus.unableToComplete =>
                DailyInvoiceOutcome.unableToComplete,
              _ => null,
            },
            rescheduledDate: rescheduledDate,
          );
      ref.invalidate(assignedDailyInvoiceAssignmentsProvider(user.uid));
    } on AppException catch (error) {
      if (context.mounted) {
        AppFeedback.error(
          context,
          message: error.message(Localizations.localeOf(context).languageCode),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final user = ref.watch(currentUserProvider).value;
    final assignments = user == null
        ? const AsyncValue<List<DailyInvoiceAssignmentModel>>.data([])
        : ref.watch(assignedDailyInvoiceAssignmentsProvider(user.uid));
    return Scaffold(
      appBar: AppBar(title: Text(l.assignedDailyInvoices)),
      body: assignments.when(
        data: (items) => items.isEmpty
            ? Center(child: Text(l.noDataForPeriod))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ArcticCard(
                    onTap: () => _update(context, ref, item),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${item.invoiceNumber} • ${item.customerName}',
                      ),
                      subtitle: Text('${item.companyName}\n${item.location}'),
                      isThreeLine: true,
                      trailing: Text(_statusLabel(l, item.status)),
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text(
            error is AppException
                ? error.message(Localizations.localeOf(context).languageCode)
                : l.loadingFailed,
          ),
        ),
      ),
    );
  }
}
