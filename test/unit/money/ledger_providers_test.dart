import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/money/providers/ledger_providers.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  final day = DateTime(2026, 3, 15);

  ProviderContainer containerFor(String? uid) {
    final container = ProviderContainer(
      overrides: [
        ownerUidProvider.overrideWithValue(uid),
        if (uid != null)
          ownerPathsProvider.overrideWithValue(OwnerPaths(firestore, uid)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() => firestore = FakeFirebaseFirestore());

  /// Riverpod 3 pauses unlistened autoDispose providers; hold a listener for
  /// the duration of the test before awaiting `.future`.
  void keepAlive(
    ProviderContainer container,
    Iterable<ProviderListenable<Object?>> providers,
  ) {
    for (final provider in providers) {
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
    }
  }

  test('day and month providers read the owner ledger', () async {
    final paths = OwnerPaths(firestore, 'owner-1');
    await paths.expenses.add({
      'category': 'Petrol',
      'amount': 20.0,
      'date': Timestamp.fromDate(day),
      'isDeleted': false,
    });
    await paths.earnings.add({
      'category': 'Bracket',
      'amount': 70.0,
      'date': Timestamp.fromDate(day),
      'isDeleted': false,
    });
    await paths.acInstalls.add({
      'splitTotal': 1,
      'date': Timestamp.fromDate(day),
      'isDeleted': false,
    });
    final container = containerFor('owner-1');
    keepAlive(container, [
      monthExpensesProvider(day),
      monthEarningsProvider(day),
      monthInstallsProvider(day),
      dayExpensesProvider(day),
      dayEarningsProvider(day),
      dayInstallsProvider(day),
    ]);

    expect(
      await container.read(monthExpensesProvider(day).future),
      hasLength(1),
    );
    expect(
      await container.read(monthEarningsProvider(day).future),
      hasLength(1),
    );
    expect(
      await container.read(monthInstallsProvider(day).future),
      hasLength(1),
    );
    expect(await container.read(dayExpensesProvider(day).future), hasLength(1));
    expect(await container.read(dayEarningsProvider(day).future), hasLength(1));
    expect(await container.read(dayInstallsProvider(day).future), hasLength(1));
  });

  test(
    'signed-out providers return empty without opening a repository',
    () async {
      final container = containerFor(null);
      keepAlive(container, [
        dayExpensesProvider(day),
        dayEarningsProvider(day),
        dayInstallsProvider(day),
        monthExpensesProvider(day),
        monthEarningsProvider(day),
        monthInstallsProvider(day),
      ]);

      expect(await container.read(dayExpensesProvider(day).future), isEmpty);
      expect(await container.read(dayEarningsProvider(day).future), isEmpty);
      expect(await container.read(dayInstallsProvider(day).future), isEmpty);
      expect(await container.read(monthExpensesProvider(day).future), isEmpty);
      expect(await container.read(monthEarningsProvider(day).future), isEmpty);
      expect(await container.read(monthInstallsProvider(day).future), isEmpty);
    },
  );

  test(
    'ledgerDateProvider defaults to today and rolls over at midnight',
    () async {
      var now = DateTime(2026, 3, 15, 23, 59, 59, 900);
      final container = ProviderContainer(
        overrides: [ledgerClockProvider.overrideWithValue(() => now)],
      );
      addTearDown(container.dispose);

      expect(container.read(ledgerDateProvider), DateTime(2026, 3, 15));
      container.read(ledgerDateProvider.notifier).state = DateTime(2026, 3, 1);
      expect(container.read(ledgerDateProvider), DateTime(2026, 3, 1));

      now = DateTime(2026, 3, 16);
      await Future<void>.delayed(const Duration(milliseconds: 250));

      expect(container.read(ledgerTodayProvider), DateTime(2026, 3, 16));
      expect(container.read(ledgerDateProvider), DateTime(2026, 3, 16));
    },
  );
}
