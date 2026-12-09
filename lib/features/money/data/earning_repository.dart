import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/money/data/ledger_collection.dart';

final earningRepositoryProvider = Provider<EarningRepository>(
  (ref) => EarningRepository(ref.watch(ownerPathsProvider)),
);

/// Owner earnings (In) under `users/{uid}/earnings`.
class EarningRepository {
  EarningRepository(OwnerPaths paths)
    : _ledger = OwnerLedgerCollection<EarningModel>(
        collection: paths.earnings,
        fromDoc: EarningModel.fromFirestore,
        toMap: (e) => e.toFirestore(),
        idOf: (e) => e.id,
        dateOf: (e) => e.date,
        createdAtOf: (e) => e.createdAt,
        errors: _errors,
        label: 'EarningRepository',
      );

  final OwnerLedgerCollection<EarningModel> _ledger;

  Stream<List<EarningModel>> watchDay(DateTime day) => _ledger.watchDay(day);

  Future<List<EarningModel>> fetchMonth(DateTime month, {int limit = 500}) =>
      _ledger.fetchMonth(month, limit: limit);

  Future<String> add(EarningModel earning) => _ledger.add(earning);

  Future<void> update(EarningModel earning) => _ledger.update(earning);

  Future<void> archive(String id) => _ledger.archive(id);

  Future<void> restore(String id) => _ledger.restore(id);

  Future<void> deletePermanently(String id) => _ledger.deletePermanently(id);

  static final LedgerErrors _errors = LedgerErrors(
    saveFailed: EarningException.saveFailed,
    updateFailed: EarningException.updateFailed,
    deleteFailed: EarningException.deleteFailed,
    permissionDenied: EarningException.permissionDenied,
    loadFailed: () => const EarningException(
      'earning_load_failed',
      "Couldn't load your earnings. Please check your connection and try again.",
      'آپ کی آمدنی لوڈ نہیں ہو سکی۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
      'تعذر تحميل الإيرادات. تحقق من اتصالك وحاول مرة أخرى.',
    ),
  );
}
