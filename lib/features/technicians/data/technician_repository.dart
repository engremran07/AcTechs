import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';

/// Roster of technician profiles under `users/{uid}/technicians`.
class TechnicianRepository {
  const TechnicianRepository(this.paths);

  final OwnerPaths paths;

  CollectionReference<Map<String, dynamic>> get _col => paths.technicians;

  /// All profiles (archived included), ordered by name, capped.
  Stream<List<TechnicianProfile>> watchAll() {
    return _col
        .orderBy('name')
        .limit(AppConstants.maxTechniciansPerOwner)
        .snapshots()
        .map((snap) => snap.docs.map(TechnicianProfile.fromFirestore).toList())
        .transform(
          StreamTransformer<
            List<TechnicianProfile>,
            List<TechnicianProfile>
          >.fromHandlers(
            handleError: (error, stack, sink) =>
                sink.addError(TechnicianException.loadFailed(), stack),
          ),
        );
  }

  Future<TechnicianProfile?> getById(String id) async {
    if (id.isEmpty) return null;
    try {
      final doc = await _col.doc(id).get();
      if (!doc.exists) return null;
      return TechnicianProfile.fromFirestore(doc);
    } on FirebaseException {
      throw TechnicianException.loadFailed();
    }
  }

  /// Creates (empty [TechnicianProfile.id]) or updates a profile. Phones are
  /// normalized, exactly one is primary, and the returned profile reflects
  /// what was stored.
  Future<TechnicianProfile> save(
    TechnicianProfile profile, {
    bool allowDuplicatePhone = false,
  }) async {
    final name = profile.name.trim();
    if (name.isEmpty) throw TechnicianException.saveFailed();
    final phones = _normalizePhones(profile.phones);
    final isCreate = profile.id.isEmpty;

    try {
      if (isCreate || !allowDuplicatePhone) {
        final roster = await _readRoster();
        if (isCreate && roster.length >= AppConstants.maxTechniciansPerOwner) {
          throw TechnicianException.limitReached(
            max: AppConstants.maxTechniciansPerOwner,
          );
        }
        if (!allowDuplicatePhone) {
          _ensureNoDuplicate(roster, profile.id, phones);
        }
      }

      final now = DateTime.now();
      final note = profile.note.trim();
      if (isCreate) {
        final ref = _col.doc();
        final saved = profile.copyWith(
          id: ref.id,
          name: name,
          phones: phones,
          note: note,
          createdAt: now,
          updatedAt: now,
        );
        await ref.set({
          ...saved.toFirestore(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return saved;
      }

      final saved = profile.copyWith(
        name: name,
        phones: phones,
        note: note,
        updatedAt: now,
      );
      final data = saved.toFirestore()
        ..remove('createdAt')
        ..['updatedAt'] = FieldValue.serverTimestamp();
      await _col.doc(profile.id).update(data);
      return saved;
    } on TechnicianException {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapWriteError(e);
    }
  }

  Future<void> setArchived(String id, bool archived) async {
    try {
      await _col.doc(id).update({
        'archived': archived,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _mapWriteError(e);
    }
  }

  Future<List<TechnicianProfile>> _readRoster() async {
    final snap = await _col.limit(AppConstants.maxTechniciansPerOwner).get();
    return snap.docs.map(TechnicianProfile.fromFirestore).toList();
  }

  void _ensureNoDuplicate(
    List<TechnicianProfile> roster,
    String selfId,
    List<TechnicianPhone> phones,
  ) {
    final mine = phones.map((p) => p.e164).toSet();
    if (mine.isEmpty) return;
    for (final other in roster) {
      if (other.archived || other.id == selfId) continue;
      final theirs = other.phones.map(
        (p) => PhoneNormalizer.normalize(p.e164)?.e164 ?? p.e164,
      );
      if (theirs.any(mine.contains)) {
        throw TechnicianException.duplicatePhone();
      }
    }
  }

  /// Normalizes, drops blank rows and repeats, enforces the cap and keeps
  /// exactly one primary (the first marked one, else the first phone).
  List<TechnicianPhone> _normalizePhones(List<TechnicianPhone> input) {
    final seen = <String>{};
    final result = <TechnicianPhone>[];
    var primaryIndex = -1;
    for (final raw in input) {
      if (raw.e164.trim().isEmpty) continue;
      final parsed = PhoneNormalizer.normalize(
        raw.e164,
        defaultCountry: raw.country,
      );
      if (parsed == null) throw TechnicianException.saveFailed();
      if (!seen.add(parsed.e164)) continue;
      if (raw.isPrimary && primaryIndex < 0) primaryIndex = result.length;
      result.add(parsed);
    }
    if (result.length > AppConstants.maxTechnicianPhones) {
      throw TechnicianException.saveFailed();
    }
    if (result.isEmpty) return result;
    final primary = primaryIndex < 0 ? 0 : primaryIndex;
    return [
      for (var i = 0; i < result.length; i++)
        result[i].copyWith(isPrimary: i == primary),
    ];
  }

  AppException _mapWriteError(FirebaseException e) {
    return switch (e.code) {
      'not-found' => TechnicianException.notFound(),
      'unavailable' => NetworkException.offline(),
      _ => TechnicianException.saveFailed(),
    };
  }
}

final technicianRepositoryProvider = Provider<TechnicianRepository>(
  (ref) => TechnicianRepository(ref.watch(ownerPathsProvider)),
);
