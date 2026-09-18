import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';

final deviceIntakeRepositoryProvider = Provider<DeviceIntakeRepository>((ref) {
  return DeviceIntakeRepository(firestore: FirebaseFirestore.instance);
});

/// Data layer for the daily device-intake reconciliation feature.
///
/// Admins upload a company's daily expected jobs/devices in bulk; this
/// repository persists them under `device_intake/{companyId-normalizedInvoice}`
/// and reads them back for end-of-period reconciliation against technician
/// job submissions. Read-only for technicians; only admins write (enforced by
/// Firestore rules).
class DeviceIntakeRepository {
  DeviceIntakeRepository({required this.firestore});

  final FirebaseFirestore firestore;

  CollectionReference<Map<String, dynamic>> get _ref =>
      firestore.collection(AppConstants.deviceIntakeCollection);

  /// Deterministic doc id so re-uploading the same invoice updates the row
  /// in place instead of creating a duplicate.
  String _docId(String companyId, String invoiceNumber) =>
      InvoiceUtils.sharedInstallGroupKey(
        companyId: companyId,
        invoiceNumber: invoiceNumber,
      );

  /// Upserts a batch of intake records. Existing rows (same deterministic id)
  /// are merged so status/remarks set by an admin survive a re-upload.
  /// Returns the number of records written.
  Future<int> saveIntakeBatch(List<DeviceIntakeModel> records) async {
    if (records.isEmpty) return 0;
    try {
      const chunkSize = 400; // Firestore batch hard limit is 500.
      var written = 0;
      for (var i = 0; i < records.length; i += chunkSize) {
        final end = (i + chunkSize > records.length)
            ? records.length
            : i + chunkSize;
        final batch = firestore.batch();
        for (final record in records.sublist(i, end)) {
          final id = _docId(record.companyId, record.invoiceNumber);
          if (id.isEmpty) continue;
          final payload = record.toFirestore()
            ..['updatedAt'] = FieldValue.serverTimestamp();
          batch.set(_ref.doc(id), payload, SetOptions(merge: true));
          written++;
        }
        await batch.commit();
      }
      return written;
    } on FirebaseException catch (_) {
      throw DeviceIntakeException.saveFailed();
    }
  }

  /// Creates or updates one manually entered intake row using the same
  /// deterministic identity as Excel imports.
  Future<String> saveManualIntake(DeviceIntakeModel record) async {
    if (record.companyId.trim().isEmpty ||
        record.invoiceNumber.trim().isEmpty ||
        record.intakeDate == null) {
      throw DeviceIntakeException.saveFailed();
    }
    try {
      final id = _docId(record.companyId, record.invoiceNumber);
      final payload = record.toFirestore()
        ..['updatedAt'] = FieldValue.serverTimestamp();
      await _ref.doc(id).set(payload, SetOptions(merge: true));
      return id;
    } on FirebaseException catch (_) {
      throw DeviceIntakeException.saveFailed();
    }
  }

  /// Fetches non-deleted intake records for a company within an optional date
  /// range. Capped at 1000 to protect free-tier read budget.
  Future<List<DeviceIntakeModel>> fetchIntakeForCompany(
    String companyId, {
    DateTime? start,
    DateTime? end,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _ref.where(
        'companyId',
        isEqualTo: companyId,
      );
      if (start != null) {
        query = query.where(
          'intakeDate',
          isGreaterThanOrEqualTo: Timestamp.fromDate(start),
        );
      }
      if (end != null) {
        query = query.where(
          'intakeDate',
          isLessThanOrEqualTo: Timestamp.fromDate(end),
        );
      }
      final snap = await query.limit(1000).get();
      return snap.docs
          .map(DeviceIntakeModel.fromFirestore)
          .where((r) => !r.isDeleted)
          .toList();
    } on FirebaseException catch (_) {
      throw DeviceIntakeException.loadFailed();
    }
  }

  /// Admin updates the outcome (status / remarks / matched job) of one row.
  Future<void> updateIntakeOutcome({
    required String id,
    required DeviceIntakeStatus status,
    String? remarks,
    String? matchedJobId,
  }) async {
    try {
      await _ref.doc(id).update({
        'status': status.firestoreValue,
        'remarks': ?remarks,
        'matchedJobId': ?matchedJobId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (_) {
      throw DeviceIntakeException.updateFailed();
    }
  }

  /// Soft-archives an intake row (never hard-deletes).
  Future<void> archiveIntake(String id) async {
    try {
      await _ref.doc(id).update({
        'isDeleted': true,
        'deletedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (_) {
      throw DeviceIntakeException.updateFailed();
    }
  }
}
