import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';

/// SharedPreferences keys shared with the locale/theme providers so a freshly
/// created profile starts with the choices made before sign-in.
const kLocalePrefsKey = 'app_locale';
const kThemePrefsKey = 'app_theme_mode';

const _supportedLanguages = {'en', 'ur', 'ar'};
const _supportedThemeModes = {'auto', 'dark', 'light', 'highContrast'};

/// Firebase Auth + `users/{uid}` profile operations for the signed-in owner.
///
/// Firebase failures are translated to [AppException]s with the original
/// stack trace preserved; any other error propagates untouched.
class AuthRepository {
  AuthRepository({required this.auth, required this.firestore});

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  /// Emits on sign-in/out, token refresh, and profile reloads (so
  /// `emailVerified` changes are observed).
  Stream<User?> get authStateChanges => auth.userChanges();

  User? get currentUser => auth.currentUser;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      firestore.collection(AppConstants.usersCollection).doc(uid);

  User _requireUser() {
    final user = auth.currentUser;
    if (user == null) throw AuthException.sessionExpired();
    return user;
  }

  /// Profile stream. Emits `null` while the profile document does not exist
  /// (verified email not yet onboarded); stream errors propagate.
  Stream<UserModel?> userStream(String uid) {
    return _userDoc(uid).snapshots().map(
      (doc) => doc.exists ? UserModel.fromFirestore(doc) : null,
    );
  }

  /// Creates the Auth user, sets the display name and sends the verification
  /// email. Writes nothing to Firestore: `users/{uid}` requires a verified
  /// email, so the profile is created later by [ensureProfile].
  Future<void> registerOwner({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty || password.isEmpty) {
      throw AuthException.registrationFailed();
    }
    if (!trimmedEmail.contains('@')) throw AuthException.invalidEmail();
    if (password.length < 6) throw AuthException.weakPassword();

    final UserCredential credential;
    try {
      credential = await auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
    } on FirebaseAuthException catch (e, st) {
      Error.throwWithStackTrace(AuthException.fromFirebase(e.code), st);
    }

    final user = credential.user;
    if (user == null) throw AuthException.registrationFailed();

    // The account exists from here on; a failure below leaves the user signed
    // in so the verify-email screen can resend and continue.
    try {
      await user.updateDisplayName(trimmedName);
    } on FirebaseAuthException catch (e, st) {
      debugPrint('registerOwner updateDisplayName failed: ${e.code}');
      Error.throwWithStackTrace(AuthException.registrationFailed(), st);
    }
    await _sendVerification(user);
  }

  /// Signs in. Unverified accounts are allowed: they get a transient (not
  /// persisted) model and the router sends them to `/verify-email`. Verified
  /// accounts get their profile created if missing via [ensureProfile].
  Future<UserModel> signIn(String email, String password) async {
    final User user;
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final signedIn = credential.user;
      if (signedIn == null) throw AuthException.sessionExpired();
      user = signedIn;
    } on FirebaseAuthException catch (e, st) {
      Error.throwWithStackTrace(AuthException.fromFirebase(e.code), st);
    }

    if (!user.emailVerified) {
      return UserModel(
        uid: user.uid,
        name: _displayNameOf(user),
        email: (user.email ?? '').trim(),
      );
    }
    return ensureProfile();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.rememberMeKey);
    await prefs.remove(AppConstants.rememberEmailKey);
    // Wiping the cache here would terminate the shared Firestore instance, so
    // the cache of the previous session is cleared on the next cold start.
    await prefs.setBool(AppConstants.clearFirestoreCacheOnLaunchKey, true);
    await auth.signOut();
  }

  Future<void> sendVerificationEmail() => _sendVerification(_requireUser());

  Future<void> _sendVerification(User user) async {
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e, st) {
      final error = switch (e.code) {
        'too-many-requests' ||
        'network-request-failed' => AuthException.fromFirebase(e.code),
        _ => AuthException.verificationSendFailed(),
      };
      Error.throwWithStackTrace(error, st);
    }
  }

  /// Reloads the user and forces a fresh ID token so security rules see the
  /// new `email_verified` claim. Returns the verified state.
  Future<bool> refreshEmailVerified() async {
    final user = _requireUser();
    try {
      await user.reload();
      await auth.currentUser?.getIdToken(true);
    } on FirebaseAuthException catch (e, st) {
      Error.throwWithStackTrace(AuthException.fromFirebase(e.code), st);
    }
    return auth.currentUser?.emailVerified ?? false;
  }

  /// Idempotently creates `users/{uid}` for a verified email. An existing
  /// profile is returned untouched, never overwritten.
  Future<UserModel> ensureProfile() async {
    final user = _requireUser();
    if (!user.emailVerified) throw AuthException.emailNotVerified();

    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString(kLocalePrefsKey);
    final savedTheme = prefs.getString(kThemePrefsKey);
    final language = _supportedLanguages.contains(savedLanguage)
        ? savedLanguage!
        : 'en';
    final themeMode = _supportedThemeModes.contains(savedTheme)
        ? savedTheme!
        : 'dark';
    final name = _displayNameOf(user);
    final email = (user.email ?? '').trim();
    final ref = _userDoc(user.uid);

    try {
      return await firestore.runTransaction<UserModel>((tx) async {
        final snapshot = await tx.get(ref);
        if (snapshot.exists) return UserModel.fromFirestore(snapshot);
        tx.set(ref, <String, dynamic>{
          'name': name,
          'email': email,
          'language': language,
          'themeMode': themeMode,
          'phone': '',
          'deletionState': '',
          'createdAt': FieldValue.serverTimestamp(),
        });
        return UserModel(
          uid: user.uid,
          name: name,
          email: email,
          language: language,
          themeMode: themeMode,
          createdAt: DateTime.now(),
        );
      });
    } on FirebaseException catch (e, st) {
      debugPrint('ensureProfile failed: ${e.code}');
      Error.throwWithStackTrace(
        _firestoreFailure(e, AuthException.accountNotProvisioned()),
        st,
      );
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await auth.sendPasswordResetEmail(
        email: email.trim(),
        actionCodeSettings: ActionCodeSettings(
          url: AppConstants.webAppUrl,
          handleCodeInApp: false,
          androidPackageName: AppConstants.androidPackageName,
          androidInstallApp: false,
          androidMinimumVersion: AppConstants.androidMinimumVersion,
        ),
      );
    } on FirebaseAuthException catch (e, st) {
      final error = switch (e.code) {
        'network-request-failed' => AuthException.resetNetworkError(),
        'too-many-requests' => AuthException.resetRateLimit(),
        'invalid-email' => AuthException.invalidEmail(),
        _ => AuthException.resetFailed(),
      };
      Error.throwWithStackTrace(error, st);
    }
  }

  Future<void> updateLanguage(String language) async {
    final normalized = language.trim().toLowerCase();
    if (!_supportedLanguages.contains(normalized)) {
      throw AuthException.updateFailed();
    }
    await _updateProfile(_requireUser().uid, {'language': normalized});
  }

  Future<void> updateThemeMode(String themeMode) async {
    final normalized = themeMode.trim();
    if (!_supportedThemeModes.contains(normalized)) {
      throw AuthException.updateFailed();
    }
    await _updateProfile(_requireUser().uid, {'themeMode': normalized});
  }

  Future<void> updateName(String name) async {
    final user = _requireUser();
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw AuthException.updateFailed();
    try {
      await user.updateDisplayName(trimmed);
    } on FirebaseAuthException catch (e, st) {
      Error.throwWithStackTrace(AuthException.fromFirebase(e.code), st);
    }
    await _updateProfile(user.uid, {'name': trimmed});
  }

  /// Re-authenticates with the current password before sensitive operations.
  Future<void> reauthenticate(String password) async {
    final user = _requireUser();
    final email = user.email;
    if (email == null || email.isEmpty) throw AuthException.sessionExpired();
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } on FirebaseAuthException catch (e, st) {
      Error.throwWithStackTrace(AuthException.fromFirebase(e.code), st);
    }
  }

  Future<void> _updateProfile(String uid, Map<String, Object?> fields) async {
    try {
      await _userDoc(uid).update(fields);
    } on FirebaseException catch (e, st) {
      debugPrint('profile update failed: ${e.code}');
      Error.throwWithStackTrace(
        _firestoreFailure(e, AuthException.updateFailed()),
        st,
      );
    }
  }

  AppException _firestoreFailure(FirebaseException e, AppException fallback) {
    return e.code == 'unavailable' ? NetworkException.offline() : fallback;
  }

  String _displayNameOf(User user) {
    final displayName = (user.displayName ?? '').trim();
    if (displayName.isNotEmpty) return displayName;
    final email = (user.email ?? '').trim();
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : email;
  }
}
