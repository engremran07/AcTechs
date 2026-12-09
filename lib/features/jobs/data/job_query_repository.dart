import 'dart:async';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';
import 'package:ac_techs/core/utils/job_search_filter.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const Object _unset = Object();

final jobQueryRepositoryProvider = Provider<JobQueryRepository>(
  (ref) => JobQueryRepository(ref.watch(ownerPathsProvider)),
);

/// Filters for job reads.
///
/// [from] is inclusive and [to] is **exclusive** (pass the first instant of the
/// next day or month). At most one equality filter runs on the server, in the
/// priority technicianId > companyId > payment > status; every other filter,
/// [search] and archived jobs are applied client-side after the fetch.
class JobQuery {
  const JobQuery({
    this.from,
    this.to,
    this.technicianId,
    this.companyId,
    this.status,
    this.payment,
    this.search = '',
    this.includeArchived = false,
  });

  final DateTime? from;
  final DateTime? to;
  final String? technicianId;
  final String? companyId;
  final JobStatus? status;
  final JobPaymentStatus? payment;
  final String search;
  final bool includeArchived;

  /// Passing `null` for a nullable field clears it; omitting keeps it.
  JobQuery copyWith({
    Object? from = _unset,
    Object? to = _unset,
    Object? technicianId = _unset,
    Object? companyId = _unset,
    Object? status = _unset,
    Object? payment = _unset,
    String? search,
    bool? includeArchived,
  }) {
    return JobQuery(
      from: identical(from, _unset) ? this.from : from as DateTime?,
      to: identical(to, _unset) ? this.to : to as DateTime?,
      technicianId: identical(technicianId, _unset)
          ? this.technicianId
          : technicianId as String?,
      companyId: identical(companyId, _unset)
          ? this.companyId
          : companyId as String?,
      status: identical(status, _unset) ? this.status : status as JobStatus?,
      payment: identical(payment, _unset)
          ? this.payment
          : payment as JobPaymentStatus?,
      search: search ?? this.search,
      includeArchived: includeArchived ?? this.includeArchived,
    );
  }

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// The single equality filter sent to Firestore, or null.
  MapEntry<String, Object>? get serverEquality {
    final tech = _clean(technicianId);
    if (tech != null) return MapEntry('technicianId', tech);
    final company = _clean(companyId);
    if (company != null) return MapEntry('companyId', company);
    final pay = payment;
    if (pay != null) return MapEntry('paymentStatus', pay.name);
    final stat = status;
    if (stat != null) return MapEntry('status', stat.name);
    return null;
  }

  /// Everything the server does not enforce, plus the defence-in-depth
  /// re-check of the server equality field. Date range is server-only.
  bool matches(JobModel job, [PreparedJobSearch? preparedSearch]) {
    if (!includeArchived && job.isDeleted) return false;
    final tech = _clean(technicianId);
    if (tech != null && job.technicianId != tech) return false;
    final company = _clean(companyId);
    if (company != null && job.companyId != company) return false;
    if (payment != null && job.paymentStatus != payment) return false;
    if (status != null && job.status != status) return false;
    final prepared = preparedSearch ?? JobSearchFilter.prepare(search);
    return prepared == null || JobSearchFilter.matchesPrepared(job, prepared);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobQuery &&
          other.from == from &&
          other.to == to &&
          other.technicianId == technicianId &&
          other.companyId == companyId &&
          other.status == status &&
          other.payment == payment &&
          other.search == search &&
          other.includeArchived == includeArchived;

  @override
  int get hashCode => Object.hash(
    from,
    to,
    technicianId,
    companyId,
    status,
    payment,
    search,
    includeArchived,
  );
}

/// One page of jobs. [cursor] is opaque: pass it back to
/// [JobQueryRepository.fetchPage] unchanged to get the next page.
class JobPage {
  const JobPage({
    this.jobs = const <JobModel>[],
    this.cursor,
    this.hasMore = false,
  });

  final List<JobModel> jobs;
  final Object? cursor;
  final bool hasMore;
}

/// Read-only job queries for the owner's `users/{uid}/jobs` collection.
///
/// Read budget: every query carries a `limit()`. A page costs at most
/// `maxScanRounds * pageSize` document reads (pageSize clamped to
/// [AppConstants.maxListQueryLimit]); a range read costs at most `limit`.
class JobQueryRepository {
  const JobQueryRepository(
    this.paths, {
    this.maxScanRounds = defaultScanRounds,
  });

  /// Server fetches per page when client-side filters drop rows.
  static const int defaultScanRounds = 4;

  /// Upper bound on documents returned by [findByInvoice].
  static const int invoiceLookupLimit = 20;

  final OwnerPaths paths;
  final int maxScanRounds;

  static const String _dateField = 'date';

  Query<Map<String, dynamic>> _base(JobQuery q) {
    Query<Map<String, dynamic>> query = paths.jobs;
    final from = q.from;
    final to = q.to;
    if (from != null) {
      query = query.where(
        _dateField,
        isGreaterThanOrEqualTo: Timestamp.fromDate(from),
      );
    }
    if (to != null) {
      query = query.where(_dateField, isLessThan: Timestamp.fromDate(to));
    }
    final equality = q.serverEquality;
    if (equality != null) {
      query = query.where(equality.key, isEqualTo: equality.value);
    }
    return query.orderBy(_dateField, descending: true);
  }

  static int _clamp(int value) =>
      value.clamp(1, AppConstants.maxListQueryLimit).toInt();

  JobException _mapError(FirebaseException error) =>
      error.code == 'permission-denied'
      ? JobException.permissionDenied()
      : JobException.loadFailed();

  /// Live jobs of one calendar day (local time), newest first. Archived jobs
  /// are dropped client-side.
  Stream<List<JobModel>> watchDay(DateTime day, {int limit = 200}) {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    final query = _base(JobQuery(from: start, to: end)).limit(_clamp(limit));
    return query
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(JobModel.fromFirestore)
              .where((job) => !job.isDeleted)
              .toList(growable: false),
        )
        .transform(
          StreamTransformer<List<JobModel>, List<JobModel>>.fromHandlers(
            handleError: (error, stackTrace, sink) {
              sink.addError(
                error is FirebaseException ? _mapError(error) : error,
                stackTrace,
              );
            },
          ),
        );
  }

  /// One page of jobs matching [q], newest first.
  ///
  /// When client-side filtering leaves fewer than [pageSize] jobs and the
  /// server has more, further batches of [pageSize] documents are fetched, up
  /// to [maxScanRounds] reads in total. The page can therefore be short while
  /// [JobPage.hasMore] is still true; keep paging with [JobPage.cursor].
  Future<JobPage> fetchPage(
    JobQuery q, {
    Object? cursor,
    int pageSize = 30,
  }) async {
    if (cursor != null && cursor is! QueryDocumentSnapshot) {
      throw ArgumentError.value(cursor, 'cursor', 'not a JobPage cursor');
    }
    final size = _clamp(pageSize);
    final rounds = maxScanRounds < 1 ? 1 : maxScanRounds;
    final search = JobSearchFilter.prepare(q.search);
    final base = _base(q);

    final jobs = <JobModel>[];
    DocumentSnapshot? position = cursor as DocumentSnapshot?;
    var hasMore = false;

    try {
      for (var round = 0; round < rounds; round++) {
        // Cursor first, then limit: "the next `size` documents after the
        // cursor". fake_cloud_firestore applies query operations in call
        // order, so `limit(...).startAfterDocument(...)` would search the
        // cursor inside the first `size` rows only (empty or throwing pages).
        var query = base;
        final after = position;
        if (after != null) query = query.startAfterDocument(after);
        final docs = (await query.limit(size).get()).docs;
        final serverExhausted = docs.length < size;

        for (var i = 0; i < docs.length; i++) {
          final job = JobModel.fromFirestore(docs[i]);
          position = docs[i];
          if (!q.matches(job, search)) continue;
          jobs.add(job);
          if (jobs.length == size) {
            return JobPage(
              jobs: jobs,
              cursor: position,
              hasMore: i < docs.length - 1 || !serverExhausted,
            );
          }
        }

        if (serverExhausted) {
          return JobPage(jobs: jobs, cursor: position, hasMore: false);
        }
        hasMore = true;
      }
    } on FirebaseException catch (error) {
      throw _mapError(error);
    }
    return JobPage(jobs: jobs, cursor: position, hasMore: hasMore);
  }

  /// Jobs matching [q], newest first. Reads at most [limit] documents (one
  /// query); filtered results can be fewer than [limit]. Use [fetchRangePage]
  /// when the caller must know the read cap was hit.
  Future<List<JobModel>> fetchRange(JobQuery q, {int limit = 500}) async =>
      (await fetchRangePage(q, limit: limit)).jobs;

  /// Like [fetchRange], but [JobPage.hasMore] is true when the server returned
  /// a full [limit] documents, so more rows in the range may be unread.
  Future<JobPage> fetchRangePage(JobQuery q, {int limit = 500}) async {
    final cap = _clamp(limit);
    final search = JobSearchFilter.prepare(q.search);
    try {
      final docs = (await _base(q).limit(cap).get()).docs;
      final jobs = docs
          .map(JobModel.fromFirestore)
          .where((job) => q.matches(job, search))
          .toList(growable: false);
      return JobPage(
        jobs: jobs,
        cursor: docs.isEmpty ? null : docs.last,
        hasMore: docs.length >= cap,
      );
    } on FirebaseException catch (error) {
      throw _mapError(error);
    }
  }

  /// Non-archived jobs carrying [invoiceNumber] (frozen
  /// [InvoiceUtils.normalize], also matching the legacy `INV-` spelling),
  /// optionally within one company. At most [invoiceLookupLimit] documents.
  Future<List<JobModel>> findByInvoice(
    String invoiceNumber, {
    String? companyId,
  }) async {
    final normalized = InvoiceUtils.normalize(invoiceNumber);
    if (normalized.isEmpty) return const <JobModel>[];
    Query<Map<String, dynamic>> query = paths.jobs.where(
      'invoiceNumber',
      whereIn: <String>[normalized, 'INV-$normalized'],
    );
    final company = companyId?.trim() ?? '';
    if (company.isNotEmpty) {
      query = query.where('companyId', isEqualTo: company);
    }
    try {
      final snap = await query.limit(invoiceLookupLimit).get();
      return snap.docs
          .map(JobModel.fromFirestore)
          .where((job) => !job.isDeleted)
          .toList(growable: false);
    } on FirebaseException catch (error) {
      throw _mapError(error);
    }
  }
}
