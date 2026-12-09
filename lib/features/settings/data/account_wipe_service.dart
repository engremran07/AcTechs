import 'dart:async';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Progress of one owned collection while wiping. [deleted] is the running
/// total for [collection]; [done] is true once the collection is empty.
class WipeProgress {
  const WipeProgress({
    required this.collection,
    required this.deleted,
    required this.done,
  });

  final String collection;
  final int deleted;
  final bool done;
}

typedef WipeProgressCallback = void Function(WipeProgress progress);

/// Spark-only account reset/deletion (no Cloud Functions): re-authenticate,
/// mark `deletionState='wiping'`, delete every owned subcollection in
/// resumable batches, then clear the marker (reset) or delete the profile and
/// finally the Auth user (delete account).
class AccountWipeService {
  AccountWipeService(
    this.paths,
    this.auth, {
    this.commitTimeout = const Duration(seconds: 30),
  });

  /// Every subcollection under `users/{uid}`. `settings` goes last.
  static const List<String> collections = [
    AppConstants.jobsCollection,
    AppConstants.technicianPayoutHistoryCollection,
    AppConstants.techniciansCollection,
    AppConstants.companiesCollection,
    AppConstants.invoiceClaimsCollection,
    AppConstants.dailyInvoicesCollection,
    AppConstants.acInstallsCollection,
    AppConstants.expensesCollection,
    AppConstants.earningsCollection,
    AppConstants.invoicesCollection,
    AppConstants.importPresetsCollection,
    AppConstants.importBatchesCollection,
    AppConstants.settingsCollection,
  ];

  static const String _wiping = 'wiping';

  final OwnerPaths paths;
  final FirebaseAuth auth;

  /// Offline commits never complete; bound them so the caller can report
  /// [AccountWipeException.requiresInternet] and resume later.
  final Duration commitTimeout;

  Future<void> resetData({
    required String password,
    WipeProgressCallback? onProgress,
  }) async {
    await _reauthenticate(password);
    await _wipe(onProgress, clearState: true);
  }

  /// The profile keeps `deletionState='wiping'` until the Auth user is gone,
  /// so an interruption at any point resumes instead of leaving a half-erased
  /// account that looks healthy.
  Future<void> deleteAccount({
    required String password,
    WipeProgressCallback? onProgress,
  }) async {
    final user = await _reauthenticate(password);
    await _wipe(onProgress, clearState: false);
    await _guard(() => paths.userDoc.delete().timeout(commitTimeout));
    try {
      await user.delete();
    } on FirebaseAuthException catch (error) {
      debugPrint('delete auth user error: ${error.code}');
      if (error.code == 'requires-recent-login') {
        throw AccountWipeException.wrongPassword();
      }
      throw _isNetworkCode(error.code)
          ? AccountWipeException.requiresInternet()
          : AccountWipeException.failed();
    }
  }

  /// Continues an interrupted wipe when the profile still says `wiping`.
  /// Returns normally when there is nothing to resume.
  Future<void> resumeIfNeeded({WipeProgressCallback? onProgress}) async {
    final snapshot = await _guard(() => paths.userDoc.get());
    if (snapshot.data()?['deletionState'] != _wiping) return;
    await _wipe(onProgress, clearState: true);
  }

  Future<User> _reauthenticate(String password) async {
    final user = auth.currentUser;
    final email = user?.email;
    if (user == null || email == null || user.uid != paths.uid) {
      throw const NoOwnerSession();
    }
    if (password.isEmpty) throw AccountWipeException.wrongPassword();
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } on FirebaseAuthException catch (error) {
      debugPrint('wipe reauthenticate error: ${error.code}');
      if (_isNetworkCode(error.code)) {
        throw AccountWipeException.requiresInternet();
      }
      if (error.code == 'too-many-requests') {
        throw AuthException.tooManyAttempts();
      }
      throw AccountWipeException.wrongPassword();
    }
    return user;
  }

  Future<void> _wipe(
    WipeProgressCallback? onProgress, {
    required bool clearState,
  }) async {
    await _guard(_assertServerReachable);
    await _guard(() => _setDeletionState(_wiping));
    for (final name in collections) {
      await _guard(() => _deleteCollection(name, onProgress));
    }
    if (clearState) {
      await _guard(() => _setDeletionState(''));
    }
  }

  Future<void> _assertServerReachable() {
    return paths.userDoc.get(const GetOptions(source: Source.server));
  }

  Future<void> _setDeletionState(String state) {
    return paths.userDoc
        .set({'deletionState': state}, SetOptions(merge: true))
        .timeout(commitTimeout);
  }

  Future<void> _deleteCollection(
    String name,
    WipeProgressCallback? onProgress,
  ) async {
    final collection = paths.userDoc.collection(name);
    var deleted = 0;
    while (true) {
      final snapshot = await collection
          .limit(AppConstants.maxBatchOperations)
          .get(const GetOptions(source: Source.server));
      if (snapshot.docs.isEmpty) break;
      final batch = paths.firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit().timeout(commitTimeout);
      deleted += snapshot.docs.length;
      onProgress?.call(
        WipeProgress(collection: name, deleted: deleted, done: false),
      );
    }
    onProgress?.call(
      WipeProgress(collection: name, deleted: deleted, done: true),
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw AccountWipeException.requiresInternet();
    } on FirebaseException catch (error) {
      debugPrint('account wipe error: ${error.code}');
      throw _isNetworkCode(error.code)
          ? AccountWipeException.requiresInternet()
          : AccountWipeException.failed();
    }
  }

  static bool _isNetworkCode(String code) =>
      code == 'unavailable' ||
      code == 'deadline-exceeded' ||
      code == 'cancelled' ||
      code == 'network-request-failed';
}
