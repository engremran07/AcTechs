import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/settings/data/account_wipe_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _FakeCredential extends Fake implements AuthCredential {}

class _MockUserCredential extends Mock implements UserCredential {}

/// Fails every batch commit after [failAfterCommits] successes, like an\n/// offline client.
class _FlakyFirestore extends FakeFirebaseFirestore {
  int? failAfterCommits;
  int commits = 0;
  final List<int> batchSizes = [];

  @override
  WriteBatch batch() => _CountingBatch(super.batch(), this);
}

class _CountingBatch implements WriteBatch {
  _CountingBatch(this._inner, this._owner);

  final WriteBatch _inner;
  final _FlakyFirestore _owner;
  int _operations = 0;

  @override
  void delete(DocumentReference document) {
    _operations++;
    _inner.delete(document);
  }

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    _operations++;
    _inner.set(document, data, options);
  }

  @override
  void update<T>(DocumentReference<T> document, T data) {
    _operations++;
    _inner.update(document, data);
  }

  @override
  Future<void> commit() async {
    final limit = _owner.failAfterCommits;
    if (limit != null && _owner.commits >= limit) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    _owner.commits++;
    _owner.batchSizes.add(_operations);
    await _inner.commit();
  }
}

void main() {
  const uid = 'owner-1';
  late _FlakyFirestore firestore;
  late OwnerPaths paths;
  late _MockAuth auth;
  late _MockUser user;
  late AccountWipeService service;

  setUpAll(() => registerFallbackValue(_FakeCredential()));

  Future<void> seed(String collection, int count) async {
    final col = paths.userDoc.collection(collection);
    for (var i = 0; i < count; i += 400) {
      final batch = firestore.batch();
      for (var j = i; j < i + 400 && j < count; j++) {
        batch.set(col.doc('d$j'), {'n': j});
      }
      await batch.commit();
    }
  }

  Future<int> countOf(String collection) async =>
      (await paths.userDoc.collection(collection).get()).docs.length;

  Future<void> expectEverythingGone() async {
    for (final name in AccountWipeService.collections) {
      expect(await countOf(name), 0, reason: name);
    }
  }

  setUp(() async {
    firestore = _FlakyFirestore();
    paths = OwnerPaths(firestore, uid);
    auth = _MockAuth();
    user = _MockUser();
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn(uid);
    when(() => user.email).thenReturn('owner@example.com');
    when(
      () => user.reauthenticateWithCredential(any()),
    ).thenAnswer((_) async => _MockUserCredential());
    when(() => user.delete()).thenAnswer((_) async {});
    await paths.userDoc.set({'name': 'Owner', 'deletionState': ''});
    service = AccountWipeService(paths, auth);
  });

  test(
    'resetData deletes >400 docs per collection in batches of ≤400',
    () async {
      await seed(AppConstants.jobsCollection, 950);
      await seed(AppConstants.settingsCollection, 2);
      firestore.batchSizes.clear();

      await service.resetData(password: 'secret1');

      await expectEverythingGone();
      expect(firestore.batchSizes.every((n) => n <= 400), isTrue);
      expect(firestore.batchSizes.where((n) => n == 400).length, 2);
      final profile = await paths.userDoc.get();
      expect(profile.data()?['deletionState'], '');
      expect(profile.data()?['name'], 'Owner');
    },
  );

  test('reports progress per batch and a done event per collection', () async {
    await seed(AppConstants.jobsCollection, 450);
    final events = <WipeProgress>[];

    await service.resetData(password: 'secret1', onProgress: events.add);

    final jobs = events
        .where((e) => e.collection == AppConstants.jobsCollection)
        .toList();
    expect(jobs.map((e) => e.deleted), [400, 450, 450]);
    expect(jobs.map((e) => e.done), [false, false, true]);
    expect(
      events.where((e) => e.done).map((e) => e.collection),
      AccountWipeService.collections,
    );
  });

  test('wrong password throws wrongPassword and touches no data', () async {
    await seed(AppConstants.jobsCollection, 5);
    when(
      () => user.reauthenticateWithCredential(any()),
    ).thenThrow(FirebaseAuthException(code: 'wrong-password'));

    await expectLater(
      service.resetData(password: 'nope'),
      throwsA(
        isA<AccountWipeException>().having(
          (e) => e.code,
          'code',
          AccountWipeException.wrongPassword().code,
        ),
      ),
    );

    expect(await countOf(AppConstants.jobsCollection), 5);
    expect((await paths.userDoc.get()).data()?['deletionState'], '');
  });

  test(
    'network failure keeps deletionState=wiping and resume finishes',
    () async {
      await seed(AppConstants.jobsCollection, 900);
      await seed(AppConstants.expensesCollection, 10);
      firestore.failAfterCommits = firestore.commits + 1;

      await expectLater(
        service.resetData(password: 'secret1'),
        throwsA(
          isA<AccountWipeException>().having(
            (e) => e.code,
            'code',
            AccountWipeException.requiresInternet().code,
          ),
        ),
      );

      expect((await paths.userDoc.get()).data()?['deletionState'], 'wiping');
      expect(await countOf(AppConstants.jobsCollection), 500);

      firestore.failAfterCommits = null;
      final profile = UserModel.fromFirestore(await paths.userDoc.get());
      expect(profile.isWiping, isTrue);

      await service.resumeIfNeeded();

      await expectEverythingGone();
      expect((await paths.userDoc.get()).data()?['deletionState'], '');
    },
  );

  test('resumeIfNeeded does nothing unless the profile says wiping', () async {
    await seed(AppConstants.jobsCollection, 3);

    await service.resumeIfNeeded();

    expect(await countOf(AppConstants.jobsCollection), 3);
    verifyNever(() => user.reauthenticateWithCredential(any()));
  });

  test(
    'deleteAccount removes data, profile, then the Auth user last',
    () async {
      await seed(AppConstants.jobsCollection, 450);
      await seed(AppConstants.settingsCollection, 1);
      final order = <String>[];
      when(() => user.delete()).thenAnswer((_) async {
        order.add('auth-delete');
        expect((await paths.userDoc.get()).exists, isFalse);
        await expectEverythingGone();
      });

      await service.deleteAccount(
        password: 'secret1',
        onProgress: (p) {
          if (p.done && p.collection == AppConstants.settingsCollection) {
            order.add('wiped');
          }
        },
      );

      expect(order, ['wiped', 'auth-delete']);
      verify(() => user.delete()).called(1);
    },
  );

  test('deleteAccount maps requires-recent-login to wrongPassword', () async {
    when(
      () => user.delete(),
    ).thenThrow(FirebaseAuthException(code: 'requires-recent-login'));

    await expectLater(
      service.deleteAccount(password: 'secret1'),
      throwsA(
        isA<AccountWipeException>().having(
          (e) => e.code,
          'code',
          AccountWipeException.wrongPassword().code,
        ),
      ),
    );
  });
}
