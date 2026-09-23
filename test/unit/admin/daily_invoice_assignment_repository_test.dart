import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/admin/data/daily_invoice_assignment_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late DailyInvoiceAssignmentRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = DailyInvoiceAssignmentRepository(firestore: firestore);
  });

  DailyInvoiceAssignmentModel buildAssignment() {
    return DailyInvoiceAssignmentModel(
      companyId: 'company-1',
      companyName: 'AC Co',
      invoiceNumber: 'INV-100',
      customerName: 'Client',
      scheduledDate: DateTime(2026, 9, 23),
      assignmentMode: DailyInvoiceAssignmentMode.registered,
      assignedTechId: 'tech-1',
      assignedTechName: 'Tech One',
      assignedTechPhone: '0500000001',
      status: DailyInvoiceAssignmentStatus.assigned,
      createdBy: 'admin-1',
      createdByName: 'Admin',
      updatedBy: 'admin-1',
      updatedByName: 'Admin',
    );
  }

  test('creates a deterministic assignment and history event', () async {
    final id = await repository.createAssignment(buildAssignment());

    expect(id, 'company-1-20260923-100');
    final assignment = await firestore
        .collection(AppConstants.dailyInvoiceAssignmentsCollection)
        .doc(id)
        .get();
    final history = await firestore
        .collection(AppConstants.dailyInvoiceAssignmentsCollection)
        .doc(id)
        .collection(AppConstants.historySubCollection)
        .get();

    expect(assignment.data()?['schemaVersion'], 2);
    expect(history.docs.single.data()['action'], 'create');
  });

  test('outcome submission sets pending approval and writes history', () async {
    final id = await repository.createAssignment(buildAssignment());

    await repository.updateOutcome(
      id: id,
      status: DailyInvoiceAssignmentStatus.completed,
      statusNote: 'Installed successfully',
      updatedBy: 'tech-1',
      updatedByName: 'Tech One',
    );

    final assignment = await firestore
        .collection(AppConstants.dailyInvoiceAssignmentsCollection)
        .doc(id)
        .get();
    final history = await repository.fetchHistory(id);

    expect(assignment.data()?['status'], 'completed');
    expect(assignment.data()?['outcome'], 'completed');
    expect(assignment.data()?['approvalStatus'], 'pending');
    expect(
      history.any((entry) => entry['action'] == 'outcome_submitted'),
      isTrue,
    );
  });

  test('reassignment changes ownership and supports postponement', () async {
    final id = await repository.createAssignment(buildAssignment());

    await repository.updateAssignment(
      id: id,
      assignmentMode: DailyInvoiceAssignmentMode.nameOnly,
      assignedTechId: '',
      assignedTechName: 'Contractor',
      assignedTechPhone: '0500000099',
      updatedBy: 'admin-1',
      updatedByName: 'Admin',
    );
    await repository.updateOutcome(
      id: id,
      status: DailyInvoiceAssignmentStatus.postponed,
      outcome: DailyInvoiceOutcome.customerPostponed,
      statusNote: 'Customer requested another day',
      rescheduledDate: DateTime(2026, 9, 24),
      updatedBy: 'admin-1',
      updatedByName: 'Admin',
    );

    final assignment = await firestore
        .collection(AppConstants.dailyInvoiceAssignmentsCollection)
        .doc(id)
        .get();
    expect(assignment.data()?['assignmentMode'], 'name_only');
    expect(assignment.data()?['status'], 'postponed');
    expect(assignment.data()?['outcome'], 'customer_postponed');
  });

  test('approval and closure preserve an auditable lifecycle', () async {
    final id = await repository.createAssignment(buildAssignment());

    await repository.updateApproval(
      id: id,
      approvalStatus: DailyInvoiceApprovalStatus.approved,
      updatedBy: 'admin-1',
      updatedByName: 'Admin',
    );
    await repository.closeAssignment(
      id: id,
      updatedBy: 'admin-1',
      updatedByName: 'Admin',
      closureNote: 'End of day reviewed',
    );

    final assignment = await firestore
        .collection(AppConstants.dailyInvoiceAssignmentsCollection)
        .doc(id)
        .get();
    final history = await repository.fetchHistory(id);

    expect(assignment.data()?['approvalStatus'], 'approved');
    expect(assignment.data()?['status'], 'closed');
    expect(
      history.map((entry) => entry['action']),
      containsAll(['approval_changed', 'closed']),
    );
  });

  test(
    'admin detail edits preserve the assignment identity and history',
    () async {
      final id = await repository.createAssignment(buildAssignment());

      await repository.updateDetails(
        id: id,
        customerName: 'Updated Client',
        customerPhone: '0500000099',
        location: 'Building 9',
        description: 'New service details',
        requestType: DailyInvoiceRequestType.maintenance,
        scheduledDate: DateTime(2026, 9, 24),
        updatedBy: 'admin-1',
        updatedByName: 'Admin',
      );

      final assignment = await firestore
          .collection(AppConstants.dailyInvoiceAssignmentsCollection)
          .doc(id)
          .get();
      final history = await repository.fetchHistory(id);

      expect(assignment.data()?['customerName'], 'Updated Client');
      expect(assignment.data()?['requestType'], 'maintenance');
      expect(
        history.any((entry) => entry['action'] == 'details_changed'),
        isTrue,
      );
    },
  );

  test('archive and restore are soft-delete operations', () async {
    final id = await repository.createAssignment(buildAssignment());

    await repository.archive(id, updatedBy: 'admin-1', updatedByName: 'Admin');
    expect(
      (await firestore
              .collection(AppConstants.dailyInvoiceAssignmentsCollection)
              .doc(id)
              .get())
          .data()?['isDeleted'],
      isTrue,
    );

    await repository.restore(
      id: id,
      updatedBy: 'admin-1',
      updatedByName: 'Admin',
    );
    expect(
      (await firestore
              .collection(AppConstants.dailyInvoiceAssignmentsCollection)
              .doc(id)
              .get())
          .data()?['isDeleted'],
      isFalse,
    );
  });

  test('company-day stream excludes archived records', () async {
    final id = await repository.createAssignment(buildAssignment());
    await repository.archive(id, updatedBy: 'admin-1', updatedByName: 'Admin');

    final records = await repository
        .watchForCompanyDay(companyId: 'company-1', day: DateTime(2026, 9, 23))
        .first;

    expect(records, isEmpty);
  });
}
