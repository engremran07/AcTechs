import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';

final dailyInvoiceAssignmentRepositoryProvider =
    Provider<DailyInvoiceAssignmentRepository>((ref) {
      return DailyInvoiceAssignmentRepository(
        firestore: FirebaseFirestore.instance,
      );
    });

class DailyInvoiceAssignmentRepository {
  DailyInvoiceAssignmentRepository({required this.firestore});

  final FirebaseFirestore firestore;

  CollectionReference<Map<String, dynamic>> get _ref =>
      firestore.collection(AppConstants.dailyInvoiceAssignmentsCollection);

  String documentId({
    required String companyId,
    required String invoiceNumber,
    required DateTime date,
  }) {
    final normalizedInvoice = InvoiceUtils.normalize(invoiceNumber);
    final day =
        '${date.year.toString().padLeft(4, '0')}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
    return '$companyId-$day-$normalizedInvoice';
  }

  Future<String> createAssignment(
    DailyInvoiceAssignmentModel assignment,
  ) async {
    try {
      final id = assignment.id.isNotEmpty
          ? assignment.id
          : documentId(
              companyId: assignment.companyId,
              invoiceNumber: assignment.invoiceNumber,
              date: assignment.scheduledDate ?? DateTime.now(),
            );
      final payload = assignment.toFirestore()
        ..['createdAt'] = FieldValue.serverTimestamp()
        ..['updatedAt'] = FieldValue.serverTimestamp();
      await _ref.doc(id).set(payload, SetOptions(merge: true));
      return id;
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.saveFailed();
    }
  }

  Future<List<DailyInvoiceAssignmentModel>> fetchForCompanyDay({
    required String companyId,
    required DateTime day,
  }) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    try {
      final snap = await _ref
          .where('companyId', isEqualTo: companyId)
          .where(
            'scheduledDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start),
          )
          .where('scheduledDate', isLessThan: Timestamp.fromDate(end))
          .limit(500)
          .get();
      return snap.docs
          .map(DailyInvoiceAssignmentModel.fromFirestore)
          .where((item) => !item.isDeleted)
          .toList();
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.loadFailed();
    }
  }

  Stream<List<DailyInvoiceAssignmentModel>> watchAssignedToTechnician(
    String technicianId,
  ) {
    return _ref
        .where('assignedTechId', isEqualTo: technicianId)
        .orderBy('scheduledDate', descending: true)
        .limit(500)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(DailyInvoiceAssignmentModel.fromFirestore)
              .where((item) => !item.isDeleted)
              .toList(),
        );
  }

  Future<void> updateAssignment({
    required String id,
    required DailyInvoiceAssignmentMode assignmentMode,
    required String assignedTechId,
    required String assignedTechName,
    required String assignedTechPhone,
    required String updatedBy,
    required String updatedByName,
  }) async {
    try {
      await _ref.doc(id).update({
        'assignmentMode': assignmentMode.firestoreValue,
        'assignedTechId': assignedTechId,
        'assignedTechName': assignedTechName,
        'assignedTechPhone': assignedTechPhone,
        'status': assignmentMode == DailyInvoiceAssignmentMode.unassigned
            ? DailyInvoiceAssignmentStatus.unassigned.firestoreValue
            : DailyInvoiceAssignmentStatus.assigned.firestoreValue,
        'updatedBy': updatedBy,
        'updatedByName': updatedByName,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.updateFailed();
    }
  }

  Future<void> updateOutcome({
    required String id,
    required DailyInvoiceAssignmentStatus status,
    DailyInvoiceFailureReason? failureReason,
    required String statusNote,
    required String updatedBy,
    required String updatedByName,
  }) async {
    try {
      final now = FieldValue.serverTimestamp();
      await _ref.doc(id).update({
        'status': status.firestoreValue,
        'failureReason': failureReason?.firestoreValue,
        'statusNote': statusNote.trim(),
        'updatedBy': updatedBy,
        'updatedByName': updatedByName,
        'updatedAt': now,
        if (status == DailyInvoiceAssignmentStatus.accepted) 'acceptedAt': now,
        if (status == DailyInvoiceAssignmentStatus.inProgress) 'startedAt': now,
        if (status == DailyInvoiceAssignmentStatus.completed)
          'completedAt': now,
      });
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.updateFailed();
    }
  }

  Future<void> archive(
    String id, {
    required String updatedBy,
    required String updatedByName,
  }) async {
    try {
      await _ref.doc(id).update({
        'isDeleted': true,
        'deletedAt': FieldValue.serverTimestamp(),
        'updatedBy': updatedBy,
        'updatedByName': updatedByName,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.updateFailed();
    }
  }
}
