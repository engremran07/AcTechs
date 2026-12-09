import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/money/data/ac_install_repository.dart';
import 'package:ac_techs/features/money/data/earning_repository.dart';
import 'package:ac_techs/features/money/data/expense_repository.dart';

export 'package:ac_techs/features/money/data/ac_install_repository.dart'
    show acInstallRepositoryProvider;
export 'package:ac_techs/features/money/data/earning_repository.dart'
    show earningRepositoryProvider;
export 'package:ac_techs/features/money/data/expense_repository.dart'
    show expenseRepositoryProvider;

/// Clock seam so the midnight rollover can be tested.
final ledgerClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Today's date (no time part). Invalidates itself at the next local midnight,
/// so everything watching it rolls over without an app restart.
final ledgerTodayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(ledgerClockProvider)();
  final nextMidnight = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(nextMidnight.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return DateTime(now.year, now.month, now.day);
});

/// The ledger day on screen. Defaults to today and resets to the new today at
/// midnight; a manual selection holds until then.
final ledgerDateProvider = StateProvider<DateTime>(
  (ref) => ref.watch(ledgerTodayProvider),
);

/// One bounded listener for the visible day (200-entry cap).
final dayExpensesProvider = StreamProvider.autoDispose
    .family<List<ExpenseModel>, DateTime>((ref, day) {
      if (ref.watch(ownerUidProvider) == null) {
        return Stream.value(const <ExpenseModel>[]);
      }
      return ref.watch(expenseRepositoryProvider).watchDay(day);
    });

final dayEarningsProvider = StreamProvider.autoDispose
    .family<List<EarningModel>, DateTime>((ref, day) {
      if (ref.watch(ownerUidProvider) == null) {
        return Stream.value(const <EarningModel>[]);
      }
      return ref.watch(earningRepositoryProvider).watchDay(day);
    });

final dayInstallsProvider = StreamProvider.autoDispose
    .family<List<AcInstallModel>, DateTime>((ref, day) {
      if (ref.watch(ownerUidProvider) == null) {
        return Stream.value(const <AcInstallModel>[]);
      }
      return ref.watch(acInstallRepositoryProvider).watchDay(day);
    });

/// One-shot month fetches (≤ 500 entries); any date in the month works as key.
final monthExpensesProvider = FutureProvider.autoDispose
    .family<List<ExpenseModel>, DateTime>((ref, month) async {
      if (ref.watch(ownerUidProvider) == null) return const <ExpenseModel>[];
      return ref.watch(expenseRepositoryProvider).fetchMonth(month);
    });

final monthEarningsProvider = FutureProvider.autoDispose
    .family<List<EarningModel>, DateTime>((ref, month) async {
      if (ref.watch(ownerUidProvider) == null) return const <EarningModel>[];
      return ref.watch(earningRepositoryProvider).fetchMonth(month);
    });

final monthInstallsProvider = FutureProvider.autoDispose
    .family<List<AcInstallModel>, DateTime>((ref, month) async {
      if (ref.watch(ownerUidProvider) == null) return const <AcInstallModel>[];
      return ref.watch(acInstallRepositoryProvider).fetchMonth(month);
    });
