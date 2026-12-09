import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';

/// Committed import batches under `users/{uid}/import_batches`, so a whole
/// import can be rolled back.
class ImportBatchRepository {
  const ImportBatchRepository(this.paths);

  static const int recentLimit = 30;

  final OwnerPaths paths;

  CollectionReference<Map<String, dynamic>> get _col => paths.importBatches;

  /// Newest batches first (at most [limit], capped at [recentLimit]).
  Stream<List<ImportBatch>> watchRecent({int limit = recentLimit}) {
    final capped = limit < 1 ? 1 : (limit > recentLimit ? recentLimit : limit);
    return _col
        .orderBy('createdAt', descending: true)
        .limit(capped)
        .snapshots()
        .map((snap) => snap.docs.map(ImportBatch.fromFirestore).toList())
        .transform(
          StreamTransformer<List<ImportBatch>, List<ImportBatch>>.fromHandlers(
            handleError: (error, stack, sink) =>
                sink.addError(_loadFailed(), stack),
          ),
        );
  }

  Future<ImportBatch?> getById(String id) async {
    if (id.isEmpty) return null;
    try {
      final doc = await _col.doc(id).get();
      return doc.exists ? ImportBatch.fromFirestore(doc) : null;
    } on FirebaseException {
      throw _loadFailed();
    }
  }

  /// Creates (empty [ImportBatch.id]) or updates a batch and returns it.
  /// Updates never send `createdAt` (immutable in the rules; the local copy
  /// may differ from the server timestamp written on create).
  Future<ImportBatch> save(ImportBatch batch) async {
    if (batch.jobIds.length > AppConstants.maxImportBatchJobIds) {
      throw _saveFailed();
    }
    final isCreate = batch.id.isEmpty;
    final ref = isCreate ? _col.doc() : _col.doc(batch.id);
    final saved = batch.copyWith(
      id: ref.id,
      createdAt: isCreate ? DateTime.now() : batch.createdAt,
    );
    try {
      if (isCreate) {
        await ref.set({
          ...saved.toFirestore(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await ref.update(saved.toFirestore()..remove('createdAt'));
      }
      return saved;
    } on FirebaseException {
      throw _saveFailed();
    }
  }

  /// Flags the batch as rolled back (the caller deletes the jobs and releases
  /// their claims first).
  Future<void> markRolledBack(String id) async {
    if (id.isEmpty) throw ImportException.rollbackFailed();
    try {
      await _col.doc(id).update({
        'rolledBack': true,
        'rolledBackAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException {
      throw ImportException.rollbackFailed();
    }
  }

  static ImportException _loadFailed() => const ImportException(
    'import_batch_load_failed',
    "Couldn't load the import history. Please try again.",
    'امپورٹ کی تاریخ لوڈ نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر تحميل سجل الاستيراد. حاول مرة أخرى.',
  );

  static ImportException _saveFailed() => const ImportException(
    'import_batch_save_failed',
    "Couldn't record the import. Please try again.",
    'امپورٹ کا ریکارڈ محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
    'تعذر تسجيل الاستيراد. حاول مرة أخرى.',
  );
}
