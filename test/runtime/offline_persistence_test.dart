@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/company_model.dart';
import 'package:ac_techs/features/companies/data/company_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

@JS('offlineTestResult')
external set _result(JSString value);

@JS('offlineTestReconnect')
external bool get _reconnect;
@JS('offlineTestReconnect')
external set _reconnect(bool value);

const _options = FirebaseOptions(
  apiKey: 'fake-api-key',
  appId: '1:123:web:offline-test',
  messagingSenderId: '123',
  projectId: 'demo-actechs-offline-test',
);

// package:test's expect requires its browser-test zone. This standalone test
// entry uses the same matchers without depending on the broken Windows loader.
void expect(Object? actual, Object? expected, {String? reason}) {
  final matcher = wrapMatcher(expected);
  if (!matcher.matches(actual, <Object?, Object?>{})) {
    throw StateError(
      '${reason ?? 'Assertion failed'}: expected '
      '${matcher.describe(StringDescription())}, actual $actual',
    );
  }
}

Future<(FirebaseFirestore, User)> _connect({required bool restart}) async {
  final app = await Firebase.initializeApp(
    name: 'offline-runtime',
    options: _options,
  );
  final auth = FirebaseAuth.instanceFor(app: app);
  await auth.useAuthEmulator('127.0.0.1', 9198, automaticHostMapping: false);
  final firestore = FirebaseFirestore.instanceFor(app: app);
  firestore.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: 40 * 1024 * 1024,
  );
  firestore.useFirestoreEmulator(
    '127.0.0.1',
    8185,
    automaticHostMapping: false,
  );
  if (restart) {
    await firestore.disableNetwork();
    final user = await auth.authStateChanges().first;
    expect(user, isNotNull, reason: 'Auth must survive a browser restart');
    return (firestore, user!);
  }
  final credential = await auth.signInWithCredential(
    GoogleAuthProvider.credential(
      idToken: jsonEncode({
        'sub': 'offline-owner',
        'email': 'offline-owner@example.invalid',
        'email_verified': true,
      }),
    ),
  );
  return (firestore, credential.user!);
}

Future<void> _denyOtherOwner(
  FirebaseFirestore firestore,
  String companyId,
) async {
  final foreign = OwnerPaths(
    firestore,
    'another-owner',
  ).companies.doc(companyId);
  for (final operation in <Future<void> Function()>[
    () async {
      await foreign.get(const GetOptions(source: Source.server));
    },
    () => foreign.set({'name': 'Forbidden'}),
  ]) {
    try {
      await operation();
    } on FirebaseException catch (error) {
      expect(error.code, 'permission-denied');
      continue;
    }
    throw StateError('Cross-owner operation unexpectedly succeeded');
  }
}

Future<String> _scenario() async {
  final restart = Uri.base.queryParameters['phase'] == 'restart';
  final (firestore, user) = await _connect(restart: restart);
  expect(user.emailVerified, isTrue);
  final paths = OwnerPaths(firestore, user.uid);
  final repository = CompanyRepository(paths);
  if (restart) {
    final id = Uri.base.queryParameters['id']!;
    final ref = paths.companies.doc(id);
    final cached = await ref.get(const GetOptions(source: Source.cache));
    expect(cached.metadata.isFromCache, isTrue);
    expect(cached.data()?['name'], 'Offline test company');
    expect(cached.data()?['isActive'], isTrue);
    expect(cached.metadata.hasPendingWrites, isTrue);
    final companies = await repository.watchAll().first;
    expect(
      companies.singleWhere((company) => company.id == id).isActive,
      isTrue,
    );
    _reconnect = true;
    while (_reconnect) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await firestore.enableNetwork();
    await firestore.waitForPendingWrites();
    final synced = await ref.get(const GetOptions(source: Source.server));
    expect(synced.data()?['isActive'], isTrue);
    expect(synced.metadata.hasPendingWrites, isFalse);
    await _denyOtherOwner(firestore, id);
    await firestore.terminate();
    return id;
  }

  final company = await repository.save(
    const CompanyModel(name: 'Offline test company'),
  );
  final ref = paths.companies.doc(company.id);
  await ref.get(const GetOptions(source: Source.server));
  await _denyOtherOwner(firestore, company.id);
  await firestore.disableNetwork();
  final cached = await ref.get(const GetOptions(source: Source.cache));
  expect(cached.metadata.isFromCache, isTrue);
  expect(cached.data()?['name'], company.name);
  final companies = await repository.watchAll().first;
  expect(
    companies.singleWhere((item) => item.id == company.id).name,
    company.name,
  );

  var acknowledged = false;
  final acknowledgement = repository.setActive(company.id, false).then((_) {
    acknowledged = true;
  });
  final pending = await ref
      .snapshots(includeMetadataChanges: true)
      .firstWhere(
        (snapshot) =>
            snapshot.data()?['isActive'] == false &&
            snapshot.metadata.hasPendingWrites,
      );
  expect(pending.metadata.isFromCache, isTrue);
  expect(acknowledged, isFalse);
  await firestore.enableNetwork();
  await acknowledgement;
  await firestore.waitForPendingWrites();
  final synced = await ref.get(const GetOptions(source: Source.server));
  expect(synced.data()?['isActive'], isFalse);
  expect(synced.metadata.hasPendingWrites, isFalse);

  await firestore.disableNetwork();
  // This acknowledgement cannot finish until the next browser process reconnects.
  repository.setActive(company.id, true).catchError((Object error) {
    throw StateError('Queued restart write failed: $error');
  });
  await ref
      .snapshots(includeMetadataChanges: true)
      .firstWhere(
        (snapshot) =>
            snapshot.data()?['isActive'] == true &&
            snapshot.metadata.hasPendingWrites,
      );
  // Close the SDK cleanly to flush IndexedDB, then the runner exits Chrome.
  // No terminated FlutterFire instance is retrieved or reused.
  await firestore.terminate();
  return company.id;
}

Future<void> main() async {
  if (!const bool.fromEnvironment('OFFLINE_RUNTIME_HARNESS')) {
    test(
      'real offline persistence runs through npm --prefix scripts run test:offline',
      () => fail(
        'Use the offline runner: persistence requires two Chrome processes.',
      ),
    );
    return;
  }
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final id = await _scenario().timeout(const Duration(seconds: 75));
    _result = jsonEncode({'passed': true, 'id': id}).toJS;
  } catch (error, stack) {
    _result = jsonEncode({
      'passed': false,
      'error': '$error',
      'stack': '$stack',
    }).toJS;
  }
}
