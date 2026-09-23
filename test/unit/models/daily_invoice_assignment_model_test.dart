import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/daily_invoice_assignment_model.dart';

void main() {
  test('legacy payloads receive safe defaults', () {
    final model = DailyInvoiceAssignmentModel.fromJson({});

    expect(model.requestType, DailyInvoiceRequestType.installation);
    expect(model.assignmentMode, DailyInvoiceAssignmentMode.unassigned);
    expect(model.status, DailyInvoiceAssignmentStatus.unassigned);
    expect(model.approvalStatus, DailyInvoiceApprovalStatus.pending);
    expect(model.splitInstallUnits, 0);
    expect(model.freestandingUninstallUnits, 0);
    expect(model.linkedJobIds, isEmpty);
    expect(model.schemaVersion, 2);
    expect(model.isDeleted, isFalse);
  });

  test('round trips request, assignment, status, and timestamps', () {
    final scheduled = DateTime(2026, 9, 15);
    final model = DailyInvoiceAssignmentModel(
      companyId: 'company-1',
      companyName: 'AC Co',
      invoiceNumber: 'INV-100',
      customerName: 'Client',
      splitInstallUnits: 2,
      splitUninstallUnits: 1,
      windowInstallUnits: 3,
      windowUninstallUnits: 1,
      freestandingInstallUnits: 1,
      freestandingUninstallUnits: 2,
      requestType: DailyInvoiceRequestType.servicing,
      scheduledDate: scheduled,
      assignmentMode: DailyInvoiceAssignmentMode.nameOnly,
      assignedTechName: 'Contractor',
      status: DailyInvoiceAssignmentStatus.inProgress,
      outcome: DailyInvoiceOutcome.unableToComplete,
      approvalStatus: DailyInvoiceApprovalStatus.needsCorrection,
      approvedBy: 'admin-1',
      assignedAt: scheduled,
      closedAt: scheduled,
      failureReason: DailyInvoiceFailureReason.technicalIssue,
      statusNote: 'Needs compressor inspection',
      linkedJobIds: const ['job-1', 'job-2'],
    );

    final decoded = DailyInvoiceAssignmentModel.fromJson(model.toJson());

    expect(decoded.companyName, 'AC Co');
    expect(decoded.requestType, DailyInvoiceRequestType.servicing);
    expect(decoded.assignmentMode, DailyInvoiceAssignmentMode.nameOnly);
    expect(decoded.status, DailyInvoiceAssignmentStatus.inProgress);
    expect(decoded.outcome, DailyInvoiceOutcome.unableToComplete);
    expect(decoded.approvalStatus, DailyInvoiceApprovalStatus.needsCorrection);
    expect(decoded.approvedBy, 'admin-1');
    expect(decoded.assignedAt, scheduled);
    expect(decoded.closedAt, scheduled);
    expect(decoded.failureReason, DailyInvoiceFailureReason.technicalIssue);
    expect(decoded.scheduledDate, scheduled);
    expect(decoded.splitInstallUnits, 2);
    expect(decoded.windowUninstallUnits, 1);
    expect(decoded.freestandingUninstallUnits, 2);
    expect(decoded.linkedJobIds, ['job-1', 'job-2']);
    expect(decoded.toFirestore(), isNot(contains('id')));
  });

  test('timestamp payloads decode from Firestore Timestamp', () {
    final date = DateTime(2026, 9, 15);
    final model = DailyInvoiceAssignmentModel.fromJson({
      'scheduledDate': Timestamp.fromDate(date),
    });

    expect(model.scheduledDate, date);
  });

  test('workflow enums expose stable Firestore values', () {
    expect(
      DailyInvoiceAssignmentStatus.values
          .map((value) => value.firestoreValue)
          .toSet(),
      containsAll(['awaiting_outcome', 'postponed', 'closed']),
    );
    expect(
      DailyInvoiceOutcome.values.map((value) => value.firestoreValue).toSet(),
      containsAll(['completed', 'customer_not_answered', 'customer_postponed']),
    );
    expect(
      DailyInvoiceApprovalStatus.values
          .map((value) => value.firestoreValue)
          .toSet(),
      containsAll(['pending', 'approved', 'needs_correction']),
    );
  });
}
