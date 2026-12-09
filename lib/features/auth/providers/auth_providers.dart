import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
  );
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// The owner's profile. `null` means the profile document does not exist yet
/// (signed out, or email not yet verified/onboarded); read errors propagate.
final currentUserProvider = StreamProvider<UserModel?>((ref) async* {
  // Await the first auth emission and re-run only when the uid changes, so
  // token refreshes do not resubscribe the profile listener.
  final uid = await ref.watch(
    authStateProvider.selectAsync((user) => user?.uid),
  );
  if (uid == null) {
    yield null;
    return;
  }
  yield* ref.watch(authRepositoryProvider).userStream(uid);
});

/// The signed-in uid. While the first auth emission is pending it falls back
/// to the synchronously restored Firebase session.
final ownerUidProvider = Provider<String?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user?.uid,
    loading: () => ref.read(authRepositoryProvider).currentUser?.uid,
    error: (_, _) => null,
  );
});

/// Firestore references for the signed-in owner. Throws [NoOwnerSession]
/// when signed out; stream providers must check [ownerUidProvider] first.
final ownerPathsProvider = Provider<OwnerPaths>((ref) {
  final uid = ref.watch(ownerUidProvider);
  if (uid == null) throw const NoOwnerSession();
  return OwnerPaths(ref.watch(authRepositoryProvider).firestore, uid);
});

final emailVerifiedProvider = StreamProvider<bool>((ref) async* {
  yield await ref.watch(
    authStateProvider.selectAsync((user) => user?.emailVerified ?? false),
  );
});

/// Call on sign-out. Owner-scoped providers watch [ownerUidProvider] (directly
/// or through [ownerPathsProvider]) or are autoDispose, so invalidating the
/// auth roots rebuilds them for the next session.
final authSessionResetProvider = Provider<void Function()>((ref) {
  return () {
    ref
      ..invalidate(currentUserProvider)
      ..invalidate(emailVerifiedProvider)
      ..invalidate(ownerPathsProvider)
      ..invalidate(ownerUidProvider)
      ..invalidate(authStateProvider)
      ..invalidate(authRepositoryProvider);
  };
});

final signInProvider = AsyncNotifierProvider<SignInNotifier, void>(
  SignInNotifier.new,
);

class SignInNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<UserModel> signIn(String email, String password) async {
    state = const AsyncLoading();
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .signIn(email, password);
      state = const AsyncData(null);
      return user;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    try {
      await ref.read(authRepositoryProvider).signOut();
      ref.read(authSessionResetProvider)();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final registerProvider = AsyncNotifierProvider<RegisterNotifier, void>(
  RegisterNotifier.new,
);

class RegisterNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(authRepositoryProvider)
          .registerOwner(name: name, email: email, password: password);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
