import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/app_exception.dart';

/// Domain-specific exceptions the shared ledger helper throws, so callers never
/// see raw Firebase errors.
class LedgerErrors {
  const LedgerErrors({
    required this.saveFailed,
    required this.updateFailed,
    required this.deleteFailed,
    required this.loadFailed,
    required this.permissionDenied,
  });

  final AppException Function() saveFailed;
  final AppException Function() updateFailed;
  final AppException Function() deleteFailed;
  final AppException Function() loadFailed;
  final AppException Function() permissionDenied;
}

/// Shared CRUD + day/month query logic for one owner-scoped dated collection
/// (`expenses`, `earnings`, `ac_installs`). Entries are archived (never hard
/// deleted) except through [deletePermanently]; archived entries are dropped
/// client-side so queries need no extra index.
class OwnerLedgerCollection<T> {
  const OwnerLedgerCollection({
    required this.collection,
    required this.fromDoc,
    required this.toMap,
    required this.idOf,
    required this.dateOf,
    required this.createdAtOf,
    required this.errors,
    required this.label,
  });

  static const int dayLimit = 200;

  final CollectionReference<Map<String, dynamic>> collection;
  final T Function(DocumentSnapshot<Map<String, dynamic>> doc) fromDoc;
  final Map<String, dynamic> Function(T entry) toMap;
  final String Function(T entry) idOf;
  final DateTime? Function(T entry) dateOf;
  final DateTime? Function(T entry) createdAtOf;
  final LedgerErrors errors;

  /// Used only for debug logging.
  final String label;

  Stream<List<T>> watchDay(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    return _rangeQuery(start, end, dayLimit)
        .snapshots()
        .map(_active)
        .transform(
          StreamTransformer<List<T>, List<T>>.fromHandlers(
            handleError: (error, stack, sink) {
              sink.addError(_map(error, 'watchDay', errors.loadFailed), stack);
            },
          ),
        );
  }

  Future<List<T>> fetchMonth(
    DateTime month, {
    int limit = AppConstants.maxListQueryLimit,
  }) async {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    final capped = limit.clamp(1, AppConstants.maxListQueryLimit);
    try {
      final snap = await _rangeQuery(start, end, capped).get();
      return _active(snap);
    } catch (e) {
      throw _map(e, 'fetchMonth', errors.loadFailed);
    }
  }

  /// Creates the entry and returns its new document id. A missing `date`
  /// defaults to now so the entry is always reachable by the day/month queries.
  Future<String> add(T entry) async {
    try {
      final data = toMap(entry)
        ..['date'] ??= Timestamp.now()
        ..['isDeleted'] = false
        ..['deletedAt'] = null
        ..['createdAt'] = FieldValue.serverTimestamp()
        ..['updatedAt'] = FieldValue.serverTimestamp();
      final ref = await collection.add(data);
      return ref.id;
    } catch (e) {
      throw _map(e, 'add', errors.saveFailed);
    }
  }

  /// Updates the editable fields. `createdAt` is immutable and archive state
  /// only changes through [archive]/[restore], so a stale model can neither
  /// rewrite the former nor resurrect/archive an entry.
  Future<void> update(T entry) async {
    try {
      final id = idOf(entry);
      if (id.isEmpty) throw errors.updateFailed();
      final data = toMap(entry)
        ..remove('createdAt')
        ..remove('isDeleted')
        ..remove('deletedAt')
        ..['updatedAt'] = FieldValue.serverTimestamp();
      await collection.doc(id).update(data);
    } catch (e) {
      throw _map(e, 'update', errors.updateFailed);
    }
  }

  Future<void> archive(String id) =>
      _patch(id, 'archive', errors.deleteFailed, {
        'isDeleted': true,
        'deletedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<void> restore(String id) =>
      _patch(id, 'restore', errors.updateFailed, {
        'isDeleted': false,
        'deletedAt': null,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// Hard delete — reserved for explicit permanent removal (account wipe).
  Future<void> deletePermanently(String id) async {
    try {
      if (id.isEmpty) throw errors.deleteFailed();
      await collection.doc(id).delete();
    } catch (e) {
      throw _map(e, 'deletePermanently', errors.deleteFailed);
    }
  }

  Future<void> _patch(
    String id,
    String operation,
    AppException Function() failure,
    Map<String, dynamic> fields,
  ) async {
    try {
      if (id.isEmpty) throw failure();
      await collection.doc(id).update(fields);
    } catch (e) {
      throw _map(e, operation, failure);
    }
  }

  Query<Map<String, dynamic>> _rangeQuery(
    DateTime start,
    DateTime end,
    int limit,
  ) {
    return collection
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .limit(limit);
  }

  List<T> _active(QuerySnapshot<Map<String, dynamic>> snap) {
    final entries = <T>[
      for (final doc in snap.docs)
        if (doc.data()['isDeleted'] != true) fromDoc(doc),
    ];
    // Server order is by date; break same-date ties by creation time.
    entries.sort((a, b) {
      final byDate = _compareDesc(dateOf(a), dateOf(b));
      return byDate != 0
          ? byDate
          : _compareDesc(createdAtOf(a), createdAtOf(b));
    });
    return entries;
  }

  static int _compareDesc(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return b.compareTo(a);
  }

  AppException _map(
    Object error,
    String operation,
    AppException Function() fallback,
  ) {
    if (error is AppException) return error;
    debugPrint('$label.$operation failed: $error');
    if (error is FirebaseException && error.code == 'permission-denied') {
      return errors.permissionDenied();
    }
    return fallback();
  }
}
