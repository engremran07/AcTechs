import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/data/auth_repository.dart';

/// Minimal [User] stand-in for auth screen tests (no Firebase).
class FakeUser extends Fake implements User {
  FakeUser({this.address = 'owner@actechs.pk', this.verified = false});

  final String address;
  final bool verified;

  @override
  String get uid => 'owner-1';

  @override
  String? get email => address;

  @override
  bool get emailVerified => verified;

  @override
  String? get displayName => 'Owner';
}

/// Records calls and lets tests script the next error / verification result.
class FakeAuthRepository extends Fake implements AuthRepository {
  FakeAuthRepository({User? user}) : _user = user ?? FakeUser();

  final User? _user;

  /// Thrown by the next repository call that supports failures.
  AppException? nextError;

  /// What [refreshEmailVerified] reports.
  bool verifiedResult = false;

  final signInCalls = <({String email, String password})>[];
  final registerCalls = <({String name, String email, String password})>[];
  final resetEmails = <String>[];
  int resendCount = 0;
  int ensureProfileCount = 0;
  int signOutCount = 0;

  @override
  Stream<User?> get authStateChanges => Stream<User?>.value(_user);

  @override
  User? get currentUser => _user;

  @override
  Stream<UserModel?> userStream(String uid) => Stream<UserModel?>.value(null);

  @override
  Future<UserModel> signIn(String email, String password) async {
    signInCalls.add((email: email, password: password));
    final error = nextError;
    if (error != null) throw error;
    return UserModel(uid: 'owner-1', email: email);
  }

  @override
  Future<void> registerOwner({
    required String name,
    required String email,
    required String password,
  }) async {
    registerCalls.add((name: name, email: email, password: password));
    final error = nextError;
    if (error != null) throw error;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    resetEmails.add(email);
    final error = nextError;
    if (error != null) throw error;
  }

  @override
  Future<void> sendVerificationEmail() async {
    resendCount += 1;
    final error = nextError;
    if (error != null) throw error;
  }

  @override
  Future<bool> refreshEmailVerified() async {
    final error = nextError;
    if (error != null) throw error;
    return verifiedResult;
  }

  @override
  Future<UserModel> ensureProfile() async {
    ensureProfileCount += 1;
    return const UserModel(uid: 'owner-1');
  }

  @override
  Future<void> signOut() async {
    signOutCount += 1;
  }
}
