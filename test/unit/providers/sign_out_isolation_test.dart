// Sign-out isolation: owner-scoped providers must follow the signed-in uid and
// never surface a previous owner's data after sign-out or a user switch.
import 'dart:async';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/data/auth_repository.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/money/providers/ledger_providers.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockUser extends Mock implements User {}

User _user(String uid) {
  final user = _MockUser();
  when(() => user.uid).thenReturn(uid);
  when(() => user.emailVerified).thenReturn(true);
  return user;
}

final _day = DateTime(2026, 4, 2);

void main() {
  late FakeFirebaseFirestore firestore;
  late _MockAuthRepository authRepository;
  late StreamController<User?> authEvents;
  User? signedIn;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    authRepository = _MockAuthRepository();
    authEvents = StreamController<User?>.broadcast();
    signedIn = null;
    when(() => authRepository.firestore).thenReturn(firestore);
    when(() => authRepository.currentUser).thenAnswer((_) => signedIn);
    // Mirrors FirebaseAuth.userChanges(): replays the current user on listen.
    when(() => authRepository.authStateChanges).thenAnswer((_) async* {
      yield signedIn;
      yield* authEvents.stream;
    });
    addTearDown(authEvents.close);
  });

  Future<void> seedExpense(String uid, String note) async {
    await OwnerPaths(firestore, uid).expenses.add(
      ExpenseModel(
        category: 'Fuel',
        amount: 10,
        note: note,
        date: _day.add(const Duration(hours: 9)),
        createdAt: _day,
      ).toFirestore(),
    );
  }

  ProviderContainer buildContainer() {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(authRepository)],
    );
    addTearDown(container.dispose);
    // The app keeps the auth chain alive; Riverpod 3 pauses unlistened streams.
    final sub = container.listen(ownerUidProvider, (_, _) {});
    addTearDown(sub.close);
    return container;
  }

  Future<void> switchTo(ProviderContainer container, String? uid) async {
    signedIn = uid == null ? null : _user(uid);
    authEvents.add(signedIn);
    container.read(authSessionResetProvider)();
    await container.read(authStateProvider.future);
    await pumpEventQueue();
  }

  Future<List<ExpenseModel>> dayExpenses(ProviderContainer container) async {
    final sub = container.listen(dayExpensesProvider(_day), (_, _) {});
    addTearDown(sub.close);
    return container.read(dayExpensesProvider(_day).future);
  }

  test('owner sees only their own subtree', () async {
    await seedExpense('owner-a', 'a1');
    await seedExpense('owner-a', 'a2');
    await seedExpense('owner-b', 'b1');

    final container = buildContainer();
    await switchTo(container, 'owner-a');

    final expenses = await dayExpenses(container);
    expect(expenses.map((e) => e.note), unorderedEquals(['a1', 'a2']));
  });

  test('sign-out empties owner-scoped providers and blocks paths', () async {
    await seedExpense('owner-a', 'a1');

    final container = buildContainer();
    await switchTo(container, 'owner-a');
    expect(await dayExpenses(container), hasLength(1));

    await switchTo(container, null);

    expect(container.read(ownerUidProvider), isNull);
    expect(await dayExpenses(container), isEmpty);
    expect(
      () => container.read(expenseRepositoryProvider),
      throwsA(
        predicate((Object? e) {
          var cause = e;
          while (cause is ProviderException) {
            cause = cause.exception;
          }
          return cause is NoOwnerSession;
        }, 'unwraps to NoOwnerSession'),
      ),
    );
  });

  test('switching owners never leaks the previous owner data', () async {
    await seedExpense('owner-a', 'a1');
    await seedExpense('owner-b', 'b1');

    final container = buildContainer();
    await switchTo(container, 'owner-a');
    final first = await dayExpenses(container);
    expect(first.single.note, 'a1');
    final repoA = container.read(expenseRepositoryProvider);

    await switchTo(container, 'owner-b');

    expect(container.read(ownerUidProvider), 'owner-b');
    expect(container.read(ownerPathsProvider).uid, 'owner-b');
    expect(
      identical(container.read(expenseRepositoryProvider), repoA),
      isFalse,
    );
    final second = await dayExpenses(container);
    expect(second.single.note, 'b1');
  });
}
