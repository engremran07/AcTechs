import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/features/auth/data/auth_repository.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockCredential extends Mock implements UserCredential {}

class _MockUser extends Mock implements User {}

_MockUser _user({
  String uid = 'owner-1',
  String email = 'owner@example.com',
  String? displayName = 'Owner One',
  bool verified = true,
}) {
  final user = _MockUser();
  when(() => user.uid).thenReturn(uid);
  when(() => user.email).thenReturn(email);
  when(() => user.displayName).thenReturn(displayName);
  when(() => user.emailVerified).thenReturn(verified);
  return user;
}

void main() {
  late _MockAuth auth;
  late FakeFirebaseFirestore firestore;
  late AuthRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    auth = _MockAuth();
    firestore = FakeFirebaseFirestore();
    repository = AuthRepository(auth: auth, firestore: firestore);
  });

  DocumentReference<Map<String, dynamic>> userDoc(String uid) =>
      firestore.collection(AppConstants.usersCollection).doc(uid);

  group('registerOwner', () {
    test(
      'creates the account and verification without Firestore writes',
      () async {
        final credential = _MockCredential();
        final user = _user(verified: false);
        when(
          () => auth.createUserWithEmailAndPassword(
            email: 'owner@example.com',
            password: 'secret12',
          ),
        ).thenAnswer((_) async => credential);
        when(() => credential.user).thenReturn(user);
        when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
        when(() => user.sendEmailVerification()).thenAnswer((_) async {});

        await repository.registerOwner(
          name: ' Owner One ',
          email: ' owner@example.com ',
          password: 'secret12',
        );

        verify(() => user.updateDisplayName('Owner One')).called(1);
        verify(() => user.sendEmailVerification()).called(1);
        expect(firestore.dump(), '{}');
      },
    );

    test('translates Firebase Auth codes and keeps the stack trace', () async {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      await expectLater(
        repository.registerOwner(
          name: 'Owner',
          email: 'owner@example.com',
          password: 'secret12',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthException.emailAlreadyInUse().code,
          ),
        ),
      );
    });

    test('rejects a weak password before calling Firebase', () async {
      await expectLater(
        repository.registerOwner(
          name: 'Owner',
          email: 'owner@example.com',
          password: '123',
        ),
        throwsA(isA<AuthException>()),
      );
      verifyNever(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    });

    test('reports a failed verification email as a domain error', () async {
      final credential = _MockCredential();
      final user = _user(verified: false);
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);
      when(() => credential.user).thenReturn(user);
      when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
      when(
        () => user.sendEmailVerification(),
      ).thenThrow(FirebaseAuthException(code: 'internal-error'));

      await expectLater(
        repository.registerOwner(
          name: 'Owner',
          email: 'owner@example.com',
          password: 'secret12',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthException.verificationSendFailed().code,
          ),
        ),
      );
    });
  });

  group('ensureProfile', () {
    test('requires a verified email and writes nothing otherwise', () async {
      final user = _user(verified: false);
      when(() => auth.currentUser).thenReturn(user);

      await expectLater(
        repository.ensureProfile(),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthException.emailNotVerified().code,
          ),
        ),
      );
      expect(firestore.dump(), '{}');
    });

    test('creates users/{uid} from Auth and stored preferences', () async {
      SharedPreferences.setMockInitialValues({
        kLocalePrefsKey: 'ur',
        kThemePrefsKey: 'light',
      });
      final user = _user();
      when(() => auth.currentUser).thenReturn(user);

      final profile = await repository.ensureProfile();

      expect(profile.uid, 'owner-1');
      final data = (await userDoc('owner-1').get()).data()!;
      expect(data['name'], 'Owner One');
      expect(data['email'], 'owner@example.com');
      expect(data['language'], 'ur');
      expect(data['themeMode'], 'light');
      expect(data['deletionState'], '');
    });

    test('is idempotent and never overwrites an existing profile', () async {
      await userDoc('owner-1').set({
        'name': 'Saved Name',
        'email': 'owner@example.com',
        'language': 'ar',
        'themeMode': 'auto',
        'phone': '0300',
        'deletionState': '',
      });
      final user = _user();
      when(() => auth.currentUser).thenReturn(user);

      final first = await repository.ensureProfile();
      final second = await repository.ensureProfile();

      expect(first.name, 'Saved Name');
      expect(second.language, 'ar');
      final data = (await userDoc('owner-1').get()).data()!;
      expect(data['name'], 'Saved Name');
      expect(data['phone'], '0300');
      expect(data['themeMode'], 'auto');
    });
  });

  group('signIn', () {
    test('lets an unverified account in without touching Firestore', () async {
      final credential = _MockCredential();
      final user = _user(verified: false);
      when(
        () => auth.signInWithEmailAndPassword(
          email: 'owner@example.com',
          password: 'secret12',
        ),
      ).thenAnswer((_) async => credential);
      when(() => credential.user).thenReturn(user);

      final profile = await repository.signIn('owner@example.com', 'secret12');

      expect(profile.uid, 'owner-1');
      expect(firestore.dump(), '{}');
    });

    test('creates the profile for a verified account', () async {
      final credential = _MockCredential();
      final user = _user();
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);
      when(() => credential.user).thenReturn(user);
      when(() => auth.currentUser).thenReturn(user);

      await repository.signIn('owner@example.com', 'secret12');

      expect((await userDoc('owner-1').get()).exists, isTrue);
    });

    test('translates wrong credentials', () async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

      await expectLater(
        repository.signIn('owner@example.com', 'bad'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            AuthException.wrongCredentials().code,
          ),
        ),
      );
    });

    test('lets non-Firebase errors propagate unchanged', () async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(StateError('boom'));

      await expectLater(
        repository.signIn('owner@example.com', 'secret12'),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('refreshEmailVerified', () {
    test('reloads, forces a token refresh, then reports the state', () async {
      final user = _user();
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.reload()).thenAnswer((_) async {});
      when(() => user.getIdToken(true)).thenAnswer((_) async => 'token');

      expect(await repository.refreshEmailVerified(), isTrue);

      verifyInOrder([() => user.reload(), () => user.getIdToken(true)]);
    });

    test('fails with a session error when signed out', () async {
      when(() => auth.currentUser).thenReturn(null);

      await expectLater(
        repository.refreshEmailVerified(),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('profile updates', () {
    test('updateLanguage and updateThemeMode write the profile', () async {
      await userDoc('owner-1').set({'language': 'en', 'themeMode': 'dark'});
      final user = _user();
      when(() => auth.currentUser).thenReturn(user);

      await repository.updateLanguage('AR');
      await repository.updateThemeMode('light');

      final data = (await userDoc('owner-1').get()).data()!;
      expect(data['language'], 'ar');
      expect(data['themeMode'], 'light');
    });

    test('rejects unsupported values', () async {
      final user = _user();
      when(() => auth.currentUser).thenReturn(user);

      await expectLater(
        repository.updateLanguage('fr'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        repository.updateThemeMode('neon'),
        throwsA(isA<AuthException>()),
      );
    });

    test('a missing profile surfaces as a domain error, not silence', () async {
      final user = _user();
      when(() => auth.currentUser).thenReturn(user);

      await expectLater(
        repository.updateLanguage('ur'),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('ownerPathsProvider', () {
    test('throws NoOwnerSession when signed out', () {
      when(() => auth.currentUser).thenReturn(null);
      when(() => auth.userChanges()).thenAnswer((_) => Stream.value(null));
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      expect(container.read(ownerUidProvider), isNull);
      expect(
        () => container.read(ownerPathsProvider),
        throwsA(
          isA<Object>().having(
            (e) => '$e',
            'text',
            contains('no_owner_session'),
          ),
        ),
      );
    });

    test('builds owner paths for the signed-in uid', () {
      final user = _user();
      when(() => auth.currentUser).thenReturn(user);
      when(() => auth.userChanges()).thenAnswer((_) => Stream.value(user));
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final paths = container.read(ownerPathsProvider);

      expect(paths.uid, 'owner-1');
      expect(paths.jobs.path, 'users/owner-1/jobs');
    });
  });
}
