import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/money/data/ledger_collection.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) => ExpenseRepository(ref.watch(ownerPathsProvider)),
);

/// Owner expenses (Out) under `users/{uid}/expenses`.
class ExpenseRepository {
  ExpenseRepository(OwnerPaths paths)
    : _ledger = OwnerLedgerCollection<ExpenseModel>(
        collection: paths.expenses,
        fromDoc: ExpenseModel.fromFirestore,
        toMap: (e) => e.toFirestore(),
        idOf: (e) => e.id,
        dateOf: (e) => e.date,
        createdAtOf: (e) => e.createdAt,
        errors: _errors,
        label: 'ExpenseRepository',
      );

  final OwnerLedgerCollection<ExpenseModel> _ledger;

  Stream<List<ExpenseModel>> watchDay(DateTime day) => _ledger.watchDay(day);

  Future<List<ExpenseModel>> fetchMonth(DateTime month, {int limit = 500}) =>
      _ledger.fetchMonth(month, limit: limit);

  Future<String> add(ExpenseModel expense) => _ledger.add(expense);

  Future<void> update(ExpenseModel expense) => _ledger.update(expense);

  Future<void> archive(String id) => _ledger.archive(id);

  Future<void> restore(String id) => _ledger.restore(id);

  Future<void> deletePermanently(String id) => _ledger.deletePermanently(id);

  static final LedgerErrors _errors = LedgerErrors(
    saveFailed: ExpenseException.saveFailed,
    updateFailed: ExpenseException.saveFailed,
    deleteFailed: ExpenseException.deleteFailed,
    permissionDenied: ExpenseException.permissionDenied,
    loadFailed: () => const ExpenseException(
      'expense_load_failed',
      "Couldn't load your entries. Please check your connection and try again.",
      'آپ کے اندراجات لوڈ نہیں ہو سکے۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
      'تعذر تحميل الإدخالات. تحقق من اتصالك وحاول مرة أخرى.',
    ),
  );
}
