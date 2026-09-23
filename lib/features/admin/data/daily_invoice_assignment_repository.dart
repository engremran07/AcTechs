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

  DocumentReference<Map<String, dynamic>> _assignmentRef(String id) =>
      _ref.doc(id);

  void _writeHistory(
    Transaction tx,
    String id, {
    required String action,
    required String changedBy,
    required String changedByName,
    Map<String, dynamic> previousValues = const <String, dynamic>{},
    Map<String, dynamic> newValues = const <String, dynamic>{},
    String reason = '',
  }) {
    tx.set(
      _assignmentRef(id).collection(AppConstants.historySubCollection).doc(),
      {
        'action': action,
        'changedBy': changedBy,
        'changedByName': changedByName,
        'changedAt': FieldValue.serverTimestamp(),
        'changedFields': newValues.keys.toList(growable: false),
        'previousValues': previousValues,
        'newValues': newValues,
        'reason': reason,
      },
    );
  }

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
      await firestore.runTransaction((tx) async {
        final ref = _assignmentRef(id);
        final existing = await tx.get(ref);
        tx.set(ref, payload, SetOptions(merge: true));
        _writeHistory(
          tx,
          id,
          action: existing.exists ? 'upsert' : 'create',
          changedBy: assignment.updatedBy,
          changedByName: assignment.updatedByName,
          newValues: {
            'invoiceNumber': assignment.invoiceNumber,
            'assignmentMode': assignment.assignmentMode.firestoreValue,
            'status': assignment.status.firestoreValue,
          },
        );
      });
      return id;
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.saveFailed();
    }
  }

  Future<int> importAssignments(
    List<DailyInvoiceAssignmentModel> assignments,
  ) async {
    if (assignments.isEmpty) return 0;
    try {
      const chunkSize = 200;
      var written = 0;
      for (var start = 0; start < assignments.length; start += chunkSize) {
        final chunk = assignments.skip(start).take(chunkSize).toList();
        final batch = firestore.batch();
        for (final assignment in chunk) {
          final id = documentId(
            companyId: assignment.companyId,
            invoiceNumber: assignment.invoiceNumber,
            date: assignment.scheduledDate ?? DateTime.now(),
          );
          final ref = _assignmentRef(id);
          batch.set(
            ref,
            assignment.toFirestore()
              ..['updatedAt'] = FieldValue.serverTimestamp()
              ..['createdAt'] = FieldValue.serverTimestamp(),
            SetOptions(merge: true),
          );
          batch.set(ref.collection(AppConstants.historySubCollection).doc(), {
            'action': 'imported',
            'changedBy': assignment.updatedBy,
            'changedByName': assignment.updatedByName,
            'changedAt': FieldValue.serverTimestamp(),
            'changedFields': const ['invoiceNumber', 'unitCounts'],
            'previousValues': const <String, dynamic>{},
            'newValues': assignment.toFirestore(),
            'reason': 'Daily invoice Excel upload',
          });
          written++;
        }
        await batch.commit();
      }
      return written;
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.saveFailed();
    }
  }

  Stream<List<DailyInvoiceAssignmentModel>> watchForCompanyDay({
    required String companyId,
    required DateTime day,
  }) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return _ref
        .where('companyId', isEqualTo: companyId)
        .where(
          'scheduledDate',
          isGreaterThanOrEqualTo: Timestamp.fromDate(start),
        )
        .where('scheduledDate', isLessThan: Timestamp.fromDate(end))
        .orderBy('scheduledDate')
        .limit(500)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(DailyInvoiceAssignmentModel.fromFirestore)
              .where((item) => !item.isDeleted)
              .toList(),
        );
  }

  Future<List<Map<String, dynamic>>> fetchHistory(String id) async {
    try {
      final snap = await _assignmentRef(id)
          .collection(AppConstants.historySubCollection)
          .orderBy('changedAt', descending: true)
          .limit(100)
          .get();
      return snap.docs.map((doc) => doc.data()).toList(growable: false);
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
      await firestore.runTransaction((tx) async {
        final ref = _assignmentRef(id);
        final existingSnap = await tx.get(ref);
        if (!existingSnap.exists) throw FirebaseException(plugin: 'firestore');
        final previous = existingSnap.data() ?? <String, dynamic>{};
        final nextStatus =
            assignmentMode == DailyInvoiceAssignmentMode.unassigned
            ? DailyInvoiceAssignmentStatus.unassigned.firestoreValue
            : DailyInvoiceAssignmentStatus.assigned.firestoreValue;
        final changes = {
          'assignmentMode': assignmentMode.firestoreValue,
          'assignedTechId': assignedTechId,
          'assignedTechName': assignedTechName,
          'assignedTechPhone': assignedTechPhone,
          'status': nextStatus,
          'assignedBy': updatedBy,
          'assignedByName': updatedByName,
          'assignedAt': FieldValue.serverTimestamp(),
          'updatedBy': updatedBy,
          'updatedByName': updatedByName,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        tx.update(ref, changes);
        _writeHistory(
          tx,
          id,
          action: 'assignment_changed',
          changedBy: updatedBy,
          changedByName: updatedByName,
          previousValues: {
            'assignmentMode': previous['assignmentMode'],
            'assignedTechId': previous['assignedTechId'],
            'assignedTechName': previous['assignedTechName'],
          },
          newValues: {
            'assignmentMode': assignmentMode.firestoreValue,
            'assignedTechId': assignedTechId,
            'assignedTechName': assignedTechName,
          },
        );
      });
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.updateFailed();
    }
  }

  Future<void> updateDetails({
    required String id,
    required String customerName,
    required String customerPhone,
    required String location,
    required String description,
    required DailyInvoiceRequestType requestType,
    required DateTime scheduledDate,
    required String updatedBy,
    required String updatedByName,
  }) async {
    try {
      await firestore.runTransaction((tx) async {
        final ref = _assignmentRef(id);
        final existingSnap = await tx.get(ref);
        if (!existingSnap.exists) throw FirebaseException(plugin: 'firestore');
        final previous = existingSnap.data() ?? <String, dynamic>{};
        tx.update(ref, {
          'customerName': customerName.trim(),
          'customerPhone': customerPhone.trim(),
          'location': location.trim(),
          'description': description.trim(),
          'requestType': requestType.firestoreValue,
          'scheduledDate': Timestamp.fromDate(scheduledDate),
          'updatedBy': updatedBy,
          'updatedByName': updatedByName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        _writeHistory(
          tx,
          id,
          action: 'details_changed',
          changedBy: updatedBy,
          changedByName: updatedByName,
          previousValues: {
            'customerName': previous['customerName'],
            'customerPhone': previous['customerPhone'],
            'location': previous['location'],
            'requestType': previous['requestType'],
          },
          newValues: {
            'customerName': customerName.trim(),
            'customerPhone': customerPhone.trim(),
            'location': location.trim(),
            'requestType': requestType.firestoreValue,
          },
        );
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
    DailyInvoiceOutcome? outcome,
    DateTime? rescheduledDate,
  }) async {
    try {
      await firestore.runTransaction((tx) async {
        final ref = _assignmentRef(id);
        final existingSnap = await tx.get(ref);
        if (!existingSnap.exists) throw FirebaseException(plugin: 'firestore');
        final previous = existingSnap.data() ?? <String, dynamic>{};
        final now = FieldValue.serverTimestamp();
        final resolvedOutcome =
            outcome ??
            (status == DailyInvoiceAssignmentStatus.completed
                ? DailyInvoiceOutcome.completed
                : null);
        final changes = <String, dynamic>{
          'status': status.firestoreValue,
          'outcome': resolvedOutcome?.firestoreValue,
          'failureReason': failureReason?.firestoreValue,
          'statusNote': statusNote.trim(),
          'rescheduledDate': rescheduledDate == null
              ? null
              : Timestamp.fromDate(rescheduledDate),
          'approvalStatus': status == DailyInvoiceAssignmentStatus.completed
              ? DailyInvoiceApprovalStatus.pending.firestoreValue
              : previous['approvalStatus'] ??
                    DailyInvoiceApprovalStatus.pending.firestoreValue,
          'updatedBy': updatedBy,
          'updatedByName': updatedByName,
          'updatedAt': now,
          if (status == DailyInvoiceAssignmentStatus.accepted)
            'acceptedAt': now,
          if (status == DailyInvoiceAssignmentStatus.inProgress)
            'startedAt': now,
          if (status == DailyInvoiceAssignmentStatus.completed)
            'completedAt': now,
        };
        tx.update(ref, changes);
        _writeHistory(
          tx,
          id,
          action: 'outcome_submitted',
          changedBy: updatedBy,
          changedByName: updatedByName,
          previousValues: {
            'status': previous['status'],
            'outcome': previous['outcome'],
            'failureReason': previous['failureReason'],
          },
          newValues: {
            'status': status.firestoreValue,
            'outcome': resolvedOutcome?.firestoreValue,
            'failureReason': failureReason?.firestoreValue,
          },
        );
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
      await firestore.runTransaction((tx) async {
        final ref = _assignmentRef(id);
        final existingSnap = await tx.get(ref);
        if (!existingSnap.exists) throw FirebaseException(plugin: 'firestore');
        tx.update(ref, {
          'isDeleted': true,
          'deletedAt': FieldValue.serverTimestamp(),
          'updatedBy': updatedBy,
          'updatedByName': updatedByName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        _writeHistory(
          tx,
          id,
          action: 'archived',
          changedBy: updatedBy,
          changedByName: updatedByName,
          newValues: const {'isDeleted': true},
        );
      });
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.updateFailed();
    }
  }

  Future<void> restore({
    required String id,
    required String updatedBy,
    required String updatedByName,
  }) async {
    try {
      await firestore.runTransaction((tx) async {
        final ref = _assignmentRef(id);
        final existingSnap = await tx.get(ref);
        if (!existingSnap.exists) throw FirebaseException(plugin: 'firestore');
        tx.update(ref, {
          'isDeleted': false,
          'deletedAt': null,
          'updatedBy': updatedBy,
          'updatedByName': updatedByName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        _writeHistory(
          tx,
          id,
          action: 'restored',
          changedBy: updatedBy,
          changedByName: updatedByName,
          newValues: const {'isDeleted': false},
        );
      });
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.updateFailed();
    }
  }

  Future<void> updateApproval({
    required String id,
    required DailyInvoiceApprovalStatus approvalStatus,
    required String updatedBy,
    required String updatedByName,
    String approvalNote = '',
  }) async {
    try {
      await firestore.runTransaction((tx) async {
        final ref = _assignmentRef(id);
        final existingSnap = await tx.get(ref);
        if (!existingSnap.exists) throw FirebaseException(plugin: 'firestore');
        final existing = existingSnap.data() ?? <String, dynamic>{};
        tx.update(ref, {
          'approvalStatus': approvalStatus.firestoreValue,
          'approvedBy': updatedBy,
          'approvedByName': updatedByName,
          'approvedAt': FieldValue.serverTimestamp(),
          'approvalNote': approvalNote.trim(),
          'updatedBy': updatedBy,
          'updatedByName': updatedByName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        _writeHistory(
          tx,
          id,
          action: 'approval_changed',
          changedBy: updatedBy,
          changedByName: updatedByName,
          previousValues: {
            'approvalStatus': existing['approvalStatus'],
            'approvalNote': existing['approvalNote'],
          },
          newValues: {
            'approvalStatus': approvalStatus.firestoreValue,
            'approvalNote': approvalNote.trim(),
          },
          reason: approvalNote.trim(),
        );
      });
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.updateFailed();
    }
  }

  Future<void> closeAssignment({
    required String id,
    required String updatedBy,
    required String updatedByName,
    String closureNote = '',
  }) async {
    try {
      await firestore.runTransaction((tx) async {
        final ref = _assignmentRef(id);
        final existingSnap = await tx.get(ref);
        if (!existingSnap.exists) throw FirebaseException(plugin: 'firestore');
        tx.update(ref, {
          'status': DailyInvoiceAssignmentStatus.closed.firestoreValue,
          'closedBy': updatedBy,
          'closedByName': updatedByName,
          'closedAt': FieldValue.serverTimestamp(),
          'statusNote': closureNote.trim(),
          'updatedBy': updatedBy,
          'updatedByName': updatedByName,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        _writeHistory(
          tx,
          id,
          action: 'closed',
          changedBy: updatedBy,
          changedByName: updatedByName,
          newValues: const {'status': 'closed'},
          reason: closureNote.trim(),
        );
      });
    } on FirebaseException catch (_) {
      throw DailyInvoiceAssignmentException.updateFailed();
    }
  }
}
