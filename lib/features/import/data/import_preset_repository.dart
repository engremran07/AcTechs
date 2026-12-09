import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';

/// Per-company column-mapping presets under `users/{uid}/import_presets`.
class ImportPresetRepository {
  const ImportPresetRepository(this.paths);

  /// Presets shown per company (one-shot cap; a company rarely has more).
  static const int companyLimit = 20;

  final OwnerPaths paths;

  CollectionReference<Map<String, dynamic>> get _col => paths.importPresets;

  /// Presets of [companyId], most recently used first. Empty id → empty list.
  Stream<List<ImportPreset>> watchForCompany(String companyId) {
    if (companyId.isEmpty) return Stream.value(const <ImportPreset>[]);
    return _col
        .where('companyId', isEqualTo: companyId)
        .limit(companyLimit)
        .snapshots()
        .map((snap) {
          final presets = snap.docs.map(ImportPreset.fromFirestore).toList()
            ..sort(_mostRecentFirst);
          return presets;
        })
        .transform(
          StreamTransformer<
            List<ImportPreset>,
            List<ImportPreset>
          >.fromHandlers(
            handleError: (error, stack, sink) =>
                sink.addError(_loadFailed(), stack),
          ),
        );
  }

  /// Creates (empty [ImportPreset.id]) or updates a preset and returns it.
  /// Updates never send `createdAt` (immutable in the rules); `update`
  /// replaces the `mappings`/`defaults` maps whole, so removed columns go.
  Future<ImportPreset> save(ImportPreset preset) async {
    if (preset.companyId.isEmpty ||
        preset.mappings.length > AppConstants.maxImportMappings ||
        preset.defaults.length > AppConstants.maxImportMappings) {
      throw _saveFailed();
    }
    final isCreate = preset.id.isEmpty;
    final ref = isCreate ? _col.doc() : _col.doc(preset.id);
    final now = DateTime.now();
    final saved = preset.copyWith(
      id: ref.id,
      name: preset.name.trim(),
      createdAt: isCreate ? now : preset.createdAt,
      updatedAt: now,
    );
    try {
      if (isCreate) {
        await ref.set({
          ...saved.toFirestore(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await ref.update({
          ...saved.toFirestore()..remove('createdAt'),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return saved;
    } on FirebaseException {
      throw _saveFailed();
    }
  }

  Future<void> delete(String id) async {
    if (id.isEmpty) return;
    try {
      await _col.doc(id).delete();
    } on FirebaseException {
      throw _saveFailed();
    }
  }

  /// Stamps `lastUsedAt` (one write) when a preset is applied to a file.
  Future<void> markUsed(String id) async {
    if (id.isEmpty) return;
    try {
      await _col.doc(id).update({'lastUsedAt': FieldValue.serverTimestamp()});
    } on FirebaseException {
      throw _saveFailed();
    }
  }

  static int _mostRecentFirst(ImportPreset a, ImportPreset b) {
    final aTime = a.lastUsedAt ?? a.updatedAt ?? a.createdAt;
    final bTime = b.lastUsedAt ?? b.updatedAt ?? b.createdAt;
    if (aTime == null && bTime == null) return a.name.compareTo(b.name);
    if (aTime == null) return 1;
    if (bTime == null) return -1;
    return bTime.compareTo(aTime);
  }

  static ImportException _loadFailed() => const ImportException(
    'import_preset_load_failed',
    "Couldn't load the saved column layouts. Please try again.",
    'محفوظ شدہ کالم ترتیب لوڈ نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر تحميل تخطيطات الأعمدة المحفوظة. حاول مرة أخرى.',
  );

  static ImportException _saveFailed() => const ImportException(
    'import_preset_save_failed',
    "Couldn't save the column layout. Please try again.",
    'کالم ترتیب محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر حفظ تخطيط الأعمدة. حاول مرة أخرى.',
  );
}
