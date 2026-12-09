import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/import/data/import_batch_repository.dart';
import 'package:ac_techs/features/import/data/import_preset_repository.dart';

final importPresetRepositoryProvider = Provider<ImportPresetRepository>(
  (ref) => ImportPresetRepository(ref.watch(ownerPathsProvider)),
);

final importBatchRepositoryProvider = Provider<ImportBatchRepository>(
  (ref) => ImportBatchRepository(ref.watch(ownerPathsProvider)),
);

/// Saved column layouts of one company, most recently used first. Empty while
/// signed out or when the company id is empty.
final importPresetsForCompanyProvider = StreamProvider.autoDispose
    .family<List<ImportPreset>, String>((ref, companyId) {
      final uid = ref.watch(ownerUidProvider);
      if (uid == null || companyId.isEmpty) {
        return Stream.value(const <ImportPreset>[]);
      }
      return ref
          .watch(importPresetRepositoryProvider)
          .watchForCompany(companyId);
    });

/// Newest committed imports (rollback candidates). Empty while signed out.
final recentImportBatchesProvider =
    StreamProvider.autoDispose<List<ImportBatch>>((ref) {
      final uid = ref.watch(ownerUidProvider);
      if (uid == null) return Stream.value(const <ImportBatch>[]);
      return ref.watch(importBatchRepositoryProvider).watchRecent();
    });
