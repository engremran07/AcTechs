import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/daily_invoice_assignment_model.dart';

void main() {
  test('legacy payloads receive safe defaults', () {
    final model = DailyInvoiceAssignmentModel.fromJson({});

    expect(model.requestType, DailyInvoiceRequestType.installation);
    expect(model.assignmentMode, DailyInvoiceAssignmentMode.unassigned);
    expect(model.status, DailyInvoiceAssignmentStatus.unassigned);
    expect(model.isDeleted, isFalse);
  });

  test('round trips request, assignment, status, and timestamps', () {
    final scheduled = DateTime(2026, 9, 15);
    final model = DailyInvoiceAssignmentModel(
      companyId: 'company-1',
      companyName: 'AC Co',
      invoiceNumber: 'INV-100',
      customerName: 'Client',
      requestType: DailyInvoiceRequestType.servicing,
      scheduledDate: scheduled,
      assignmentMode: DailyInvoiceAssignmentMode.nameOnly,
      assignedTechName: 'Contractor',
      status: DailyInvoiceAssignmentStatus.inProgress,
      failureReason: DailyInvoiceFailureReason.technicalIssue,
      statusNote: 'Needs compressor inspection',
    );

    final decoded = DailyInvoiceAssignmentModel.fromJson(model.toJson());

    expect(decoded.companyName, 'AC Co');
    expect(decoded.requestType, DailyInvoiceRequestType.servicing);
    expect(decoded.assignmentMode, DailyInvoiceAssignmentMode.nameOnly);
    expect(decoded.status, DailyInvoiceAssignmentStatus.inProgress);
    expect(decoded.failureReason, DailyInvoiceFailureReason.technicalIssue);
    expect(decoded.scheduledDate, scheduled);
    expect(decoded.toFirestore(), isNot(contains('id')));
  });

  test('timestamp payloads decode from Firestore Timestamp', () {
    final date = DateTime(2026, 9, 15);
    final model = DailyInvoiceAssignmentModel.fromJson({
      'scheduledDate': Timestamp.fromDate(date),
    });

    expect(model.scheduledDate, date);
  });
}
