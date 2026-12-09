import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/money/data/ledger_collection.dart';

final acInstallRepositoryProvider = Provider<AcInstallRepository>(
  (ref) => AcInstallRepository(ref.watch(ownerPathsProvider)),
);

/// Owner AC install records under `users/{uid}/ac_installs`.
class AcInstallRepository {
  AcInstallRepository(OwnerPaths paths)
    : _ledger = OwnerLedgerCollection<AcInstallModel>(
        collection: paths.acInstalls,
        fromDoc: AcInstallModel.fromFirestore,
        toMap: (e) => e.toFirestore(),
        idOf: (e) => e.id,
        dateOf: (e) => e.date,
        createdAtOf: (e) => e.createdAt,
        errors: _errors,
        label: 'AcInstallRepository',
      );

  final OwnerLedgerCollection<AcInstallModel> _ledger;

  Stream<List<AcInstallModel>> watchDay(DateTime day) => _ledger.watchDay(day);

  Future<List<AcInstallModel>> fetchMonth(DateTime month, {int limit = 500}) =>
      _ledger.fetchMonth(month, limit: limit);

  Future<String> add(AcInstallModel install) => _ledger.add(install);

  Future<void> update(AcInstallModel install) => _ledger.update(install);

  Future<void> archive(String id) => _ledger.archive(id);

  Future<void> restore(String id) => _ledger.restore(id);

  Future<void> deletePermanently(String id) => _ledger.deletePermanently(id);

  static final LedgerErrors _errors = LedgerErrors(
    saveFailed: AcInstallException.saveFailed,
    updateFailed: AcInstallException.updateFailed,
    deleteFailed: AcInstallException.deleteFailed,
    loadFailed: () => const AcInstallException(
      'ac_install_load_failed',
      "Couldn't load the installation records. Please check your connection and try again.",
      'تنصیب ریکارڈ لوڈ نہیں ہو سکے۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
      'تعذر تحميل سجلات التركيب. تحقق من اتصالك وحاول مرة أخرى.',
    ),
    permissionDenied: () => const AcInstallException(
      'ac_install_permission_denied',
      'Permission denied. Please sign in again and retry.',
      'اجازت نہیں۔ دوبارہ سائن ان کر کے کوشش کریں۔',
      'ليس لديك إذن. سجّل الدخول مرة أخرى وحاول.',
    ),
  );
}
