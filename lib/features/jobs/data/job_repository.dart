import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:collection';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';
import 'package:ac_techs/features/settings/data/period_lock_guard.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  return JobRepository(firestore: FirebaseFirestore.instance);
});

class JobRepository {
  JobRepository({required this.firestore, String? Function()? currentUid})
    : _currentUid =
          currentUid ?? (() => FirebaseAuth.instance.currentUser?.uid);

  final FirebaseFirestore firestore;
  final String? Function() _currentUid;
  static const String _sharedBracketType = 'Bracket';
  static const String _invoiceReuseModeShared = 'shared';
  static const String _invoiceReuseModeSolo = 'solo';
  static const Set<String> _unsupportedSharedUnitTypes = {
    AppConstants.unitTypeCassetteAc,
    AppConstants.unitTypeUninstallOld,
  };

  CollectionReference<Map<String, dynamic>> get _jobsRef =>
      firestore.collection(AppConstants.jobsCollection);

  CollectionReference<Map<String, dynamic>> get _sharedAggregatesRef =>
      firestore.collection(AppConstants.sharedInstallAggregatesCollection);

  CollectionReference<Map<String, dynamic>> get _invoiceClaimsRef =>
      firestore.collection(AppConstants.invoiceClaimsCollection);

  PeriodLockGuard get _periodLockGuard => PeriodLockGuard(firestore: firestore);

  Future<
    ({
      List<JobModel> jobs,
      DocumentSnapshot<Map<String, dynamic>>? cursor,
      bool hasMore,
    })
  >
  fetchAdminJobsPage({
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
    int limit = 50,
  }) async {
    Query<Map<String, dynamic>> query = _jobsRef
        .orderBy('submittedAt', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snap = await query.get();
    return (
      jobs: snap.docs.map((doc) => JobModel.fromFirestore(doc)).toList(),
      cursor: snap.docs.isEmpty ? startAfter : snap.docs.last,
      hasMore: snap.docs.length == limit,
    );
  }

  Future<List<JobModel>> _fetchAdminJobsPaged({int pageSize = 200}) async {
    final jobs = <JobModel>[];
    DocumentSnapshot<Map<String, dynamic>>? cursor;
    var hasMore = true;

    while (hasMore) {
      final page = await fetchAdminJobsPage(
        startAfter: cursor,
        limit: pageSize,
      );
      jobs.addAll(page.jobs);
      cursor = page.cursor;
      hasMore = page.hasMore && page.jobs.isNotEmpty;
    }

    return jobs;
  }

  Future<List<JobModel>> fetchAllAdminJobs() async {
    return _fetchAdminJobsPaged();
  }

  Future<AdminJobSummary> fetchAdminJobSummary() async {
    final jobs = await _fetchAdminJobsPaged();
    return AdminJobSummary.fromJobs(jobs);
  }

  Future<List<ApprovalHistoryEntry>> fetchJobHistory(
    String jobId, {
    int limit = 10,
  }) async {
    final snap = await _jobsRef
        .doc(jobId)
        .collection(AppConstants.historySubCollection)
        .orderBy('changedAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs
        .map((doc) => ApprovalHistoryEntry.fromMap(doc.data()))
        .toList(growable: false);
  }

  /// Returns true if [techId] has already submitted a job for [groupKey].
  ///
  /// Used by the dashboard to differentiate the creator (who already submitted)
  /// from non-creators who still need to add their share.
  Future<bool> hasUserSubmittedForGroup(String techId, String groupKey) async {
    final key = groupKey.trim();
    if (key.isEmpty || techId.isEmpty) return false;
    final snap = await _jobsRef
        .where('techId', isEqualTo: techId)
        .where('sharedInstallGroupKey', isEqualTo: key)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  /// Returns the first job belonging to [groupKey] — used to pre-fill client
  /// name and contact when a tech joins an existing shared install from the
  /// dashboard. Returns null if no job exists yet for that group.
  Future<JobModel?> fetchFirstJobForGroup(String groupKey) async {
    final key = groupKey.trim();
    if (key.isEmpty) return null;
    final snap = await _jobsRef
        .where('sharedInstallGroupKey', isEqualTo: key)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return JobModel.fromFirestore(snap.docs.first);
  }

  Future<Map<String, List<String>>> fetchSharedInstallerNamesByGroup(
    Iterable<String> groupKeys,
  ) async {
    final normalizedKeys = groupKeys
        .map((key) => key.trim())
        .where((key) => key.isNotEmpty)
        .toSet()
        .toList(growable: false);

    if (normalizedKeys.isEmpty) {
      return const <String, List<String>>{};
    }

    try {
      final namesByGroup = <String, LinkedHashSet<String>>{};

      for (var start = 0; start < normalizedKeys.length; start += 10) {
        final end = (start + 10 < normalizedKeys.length)
            ? start + 10
            : normalizedKeys.length;
        final chunk = normalizedKeys.sublist(start, end);
        final aggregateSnap = await _sharedAggregatesRef
            .where('groupKey', whereIn: chunk)
            .get();

        for (final doc in aggregateSnap.docs) {
          final aggregate = SharedInstallAggregate.fromFirestore(doc);
          final groupKey = aggregate.groupKey.trim();
          if (groupKey.isEmpty) continue;
          final bucket = namesByGroup[groupKey] ??= LinkedHashSet<String>();
          for (final name in aggregate.teamMemberNames) {
            final trimmed = name.trim();
            if (trimmed.isNotEmpty) {
              bucket.add(trimmed);
            }
          }
        }

        final missingKeys = chunk
            .where((key) => !(namesByGroup[key]?.isNotEmpty ?? false))
            .toList(growable: false);
        if (missingKeys.isEmpty) continue;

        final jobsSnap = await _jobsRef
            .where('sharedInstallGroupKey', whereIn: missingKeys)
            .get();

        for (final doc in jobsSnap.docs) {
          final job = JobModel.fromFirestore(doc);
          final groupKey = job.sharedInstallGroupKey.trim();
          final techName = job.techName.trim();
          if (groupKey.isEmpty || techName.isEmpty) continue;
          (namesByGroup[groupKey] ??= LinkedHashSet<String>()).add(techName);
        }
      }

      return namesByGroup.map(
        (groupKey, names) => MapEntry(groupKey, names.toList(growable: false)),
      );
    } on FirebaseException catch (error, stackTrace) {
      debugPrint(
        'fetchSharedInstallerNamesByGroup failed: ${error.code} ${error.message}',
      );
      Error.throwWithStackTrace(
        error.code == 'permission-denied'
            ? JobException.permissionDenied()
            : JobException.saveFailed(),
        stackTrace,
      );
    }
  }

  int _unitsForType(JobModel job, String type) => job.acUnits
      .where((unit) => unit.type == type)
      .fold(0, (total, unit) => total + unit.quantity);

  void _validateSupportedSharedInstallUnits(JobModel job) {
    if (!job.isSharedInstall) return;

    for (final unit in job.acUnits) {
      if (unit.quantity <= 0) continue;
      if (_unsupportedSharedUnitTypes.contains(unit.type)) {
        throw JobException.sharedUnsupportedUnitType(unitType: unit.type);
      }
    }
  }

  int _bracketCount(JobModel job) => job.isSharedInstall
      ? (job.techBracketShare > 0
            ? job.techBracketShare
            : job.effectiveBracketCount)
      : job.effectiveBracketCount;

  String _safeImportDocId(JobModel job) {
    final techId = job.techId.trim().toLowerCase();
    final companyId = job.companyId.trim().toLowerCase();
    final invoice = InvoiceUtils.normalize(job.invoiceNumber).toLowerCase();
    final safeInvoice = invoice.replaceAll(RegExp(r'[^a-z0-9_-]'), '_');
    final safeTechId = techId.replaceAll(RegExp(r'[^a-z0-9_-]'), '_');
    final safeCompanyId = companyId.replaceAll(RegExp(r'[^a-z0-9_-]'), '_');
    final invoiceToken = safeInvoice.isEmpty
        ? DateTime.now().millisecondsSinceEpoch.toString()
        : safeInvoice;
    final scoped = 'inv_${safeTechId}_${safeCompanyId}_$invoiceToken';
    return scoped.length > 140 ? scoped.substring(0, 140) : scoped;
  }

  String _sharedAggregateDocId(String groupKey) {
    final safe = groupKey.replaceAll(RegExp(r'[^a-z0-9_-]'), '_');
    final scoped =
        'shared_${safe.isEmpty ? DateTime.now().millisecondsSinceEpoch : safe}';
    return scoped.length > 140 ? scoped.substring(0, 140) : scoped;
  }

  int _readAggregateInt(Map<String, dynamic> data, String key) {
    return (data[key] as num?)?.toInt() ?? 0;
  }

  /// Restores [key] from [existingData] into [data]. If the existing value is
  /// null (or the field is absent), the key is removed from [data] instead of
  /// setting it to null. This prevents Firestore from recording a "missing →
  /// null" change that would appear in affectedKeys() and fail the hasOnly
  /// check in adminApprovedJobUpdate().
  void _restoreNullableSnapshotField(
    Map<String, dynamic> data,
    Map<String, dynamic> existingData,
    String key,
  ) {
    final value = existingData[key];
    if (value != null) {
      data[key] = value;
    } else {
      data.remove(key);
    }
  }

  String _invoiceClaimDocId(String normalizedInvoice) {
    return InvoiceUtils.invoiceClaimDocumentId(normalizedInvoice);
  }

  String _invoiceReuseModeFor(JobModel job) =>
      job.isSharedInstall ? _invoiceReuseModeShared : _invoiceReuseModeSolo;

  Future<Map<String, dynamic>?> _fetchInvoiceClaim(
    String normalizedInvoice,
  ) async {
    try {
      final claimSnap = await _invoiceClaimsRef
          .doc(_invoiceClaimDocId(normalizedInvoice))
          .get();
      return claimSnap.data();
    } on FirebaseException catch (_) {
      throw JobException.saveFailed();
    }
  }

  /// Fetches invoice claims for [companyId], optionally filtered to claims
  /// CREATED during [month].
  ///
  /// NOTE: filtering is by claim `createdAt` (submission month), not by the
  /// invoice's billing-period date — claims don't carry a period field. For
  /// company sheets that list invoices by billing period, late-submitted jobs
  /// may appear in the next month's intake run; admins reconcile those via the
  /// historical reconciliation screen instead.
  Future<List<InvoiceClaimModel>> fetchInvoiceClaimsForCompany(
    String companyId, {
    DateTime? month,
  }) async {
    final trimmedCompanyId = companyId.trim();
    if (trimmedCompanyId.isEmpty) return const <InvoiceClaimModel>[];

    Query<Map<String, dynamic>> query = _invoiceClaimsRef
        .where('companyId', isEqualTo: trimmedCompanyId)
        .orderBy('createdAt', descending: true)
        .limit(1000);

    if (month != null) {
      final start = DateTime(month.year, month.month, 1);
      final end = DateTime(month.year, month.month + 1, 1);
      query = query
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('createdAt', isLessThan: Timestamp.fromDate(end));
    }

    try {
      final snap = await query.get();
      return snap.docs
          .map(InvoiceClaimModel.fromFirestore)
          .toList(growable: false);
    } on FirebaseException catch (_) {
      throw JobException.saveFailed();
    }
  }

  void _validateInvoiceClaimReuse(
    JobModel submittedJob,
    Map<String, dynamic>? existingClaim, {
    bool allowOrphanedClaim = false,
  }) {
    if (existingClaim == null || allowOrphanedClaim) {
      return;
    }

    final claimedCompanyId = (existingClaim['companyId'] as String? ?? '')
        .trim();
    final reuseMode = (existingClaim['reuseMode'] as String? ?? '').trim();

    if (claimedCompanyId.isNotEmpty &&
        claimedCompanyId != submittedJob.companyId) {
      throw JobException.duplicateInvoice();
    }

    if (!submittedJob.isSharedInstall || reuseMode != _invoiceReuseModeShared) {
      throw JobException.duplicateInvoice();
    }
  }

  int _readInvoiceClaimCount(Map<String, dynamic> data) {
    return (data['activeJobCount'] as num?)?.toInt() ?? 0;
  }

  Future<void> _reserveInvoiceClaim(
    Transaction tx,
    JobModel job,
    String normalizedInvoice, {
    bool resetStaleCount = false,
  }) async {
    final claimRef = _invoiceClaimsRef.doc(
      _invoiceClaimDocId(normalizedInvoice),
    );
    final claimSnap = await tx.get(claimRef);
    final requestedMode = _invoiceReuseModeFor(job);

    if (!claimSnap.exists) {
      tx.set(claimRef, {
        'invoiceNumber': normalizedInvoice,
        'companyId': job.companyId,
        'companyName': job.companyName,
        'reuseMode': requestedMode,
        'activeJobCount': 1,
        'createdBy': job.techId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    final claim = claimSnap.data() ?? <String, dynamic>{};
    final claimedCompanyId = (claim['companyId'] as String? ?? '').trim();
    final reuseMode = (claim['reuseMode'] as String? ?? '').trim();

    debugPrint(
      'invoice_claim reserve invoice=$normalizedInvoice claimId=${claimRef.id} '
      'company=${job.companyId} claimedCompany=$claimedCompanyId '
      'mode=$reuseMode requestedMode=$requestedMode '
      'activeCount=${_readInvoiceClaimCount(claim)} '
      'resetStaleCount=$resetStaleCount',
    );

    if (claimedCompanyId != job.companyId) {
      throw JobException.duplicateInvoice();
    }
    if (!resetStaleCount &&
        (requestedMode != _invoiceReuseModeShared ||
            reuseMode != _invoiceReuseModeShared)) {
      throw JobException.duplicateInvoice();
    }

    tx.update(claimRef, {
      'activeJobCount':
          (resetStaleCount ? 0 : _readInvoiceClaimCount(claim)) + 1,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> _canRepairOwnOrphanedClaim(
    String normalizedInvoice,
    Map<String, dynamic>? existingClaim,
  ) async {
    if (existingClaim == null ||
        existingClaim['reuseMode'] != _invoiceReuseModeSolo ||
        _currentUid() != existingClaim['createdBy']) {
      return false;
    }

    final ownJobs = await _jobsRef
        .where('techId', isEqualTo: _currentUid())
        .where('invoiceNumber', isEqualTo: normalizedInvoice)
        .limit(10)
        .get();
    final hasActiveJob = ownJobs.docs.any(
      (doc) => doc.data()['isDeleted'] != true,
    );
    if (hasActiveJob) return false;

    debugPrint(
      'invoice_claim orphan detected invoice=$normalizedInvoice '
      'claimId=${_invoiceClaimDocId(normalizedInvoice)} '
      'createdBy=${existingClaim['createdBy']} '
      'activeCount=${_readInvoiceClaimCount(existingClaim)}',
    );
    return true;
  }

  Future<void> _reconcileInvoiceClaimForEdit(
    Transaction tx,
    JobModel existingJob,
    JobModel updatedJob,
    String normalizedInvoice,
  ) async {
    await _reconcileInvoiceClaimsForEdit(
      tx,
      existingJob,
      updatedJob,
      normalizedInvoice,
      affectedJobCount: 1,
    );
  }

  Future<void> _reconcileInvoiceClaimsForEdit(
    Transaction tx,
    JobModel existingJob,
    JobModel updatedJob,
    String normalizedInvoice, {
    required int affectedJobCount,
  }) async {
    final previousInvoice = InvoiceUtils.normalize(existingJob.invoiceNumber);
    if (previousInvoice.isEmpty || previousInvoice == normalizedInvoice) {
      return;
    }

    final previousClaimRef = _invoiceClaimsRef.doc(
      _invoiceClaimDocId(previousInvoice),
    );
    final nextClaimRef = _invoiceClaimsRef.doc(
      _invoiceClaimDocId(normalizedInvoice),
    );

    final previousClaimSnap = await tx.get(previousClaimRef);
    final nextClaimSnap = await tx.get(nextClaimRef);

    if (previousClaimSnap.exists) {
      final claim = previousClaimSnap.data() ?? <String, dynamic>{};
      final nextCount = _readInvoiceClaimCount(claim) - affectedJobCount;
      if (nextCount <= 0) {
        tx.delete(previousClaimRef);
      } else {
        tx.update(previousClaimRef, {
          'activeJobCount': nextCount,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    }

    if (!nextClaimSnap.exists) {
      tx.set(nextClaimRef, {
        'invoiceNumber': normalizedInvoice,
        'companyId': updatedJob.companyId,
        'companyName': updatedJob.companyName,
        'reuseMode': _invoiceReuseModeFor(updatedJob),
        'activeJobCount': affectedJobCount,
        'createdBy': updatedJob.techId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    final claim = nextClaimSnap.data() ?? <String, dynamic>{};
    final claimedCompanyId = (claim['companyId'] as String? ?? '').trim();
    final reuseMode = (claim['reuseMode'] as String? ?? '').trim();
    final requestedMode = _invoiceReuseModeFor(updatedJob);

    if (claimedCompanyId != updatedJob.companyId) {
      throw JobException.duplicateInvoice();
    }
    if (requestedMode != _invoiceReuseModeShared ||
        reuseMode != _invoiceReuseModeShared) {
      throw JobException.duplicateInvoice();
    }

    tx.update(nextClaimRef, {
      'activeJobCount': _readInvoiceClaimCount(claim) + affectedJobCount,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void _releaseInvoiceClaimFromSnapshot(
    Transaction tx,
    DocumentReference<Map<String, dynamic>> claimRef,
    DocumentSnapshot<Map<String, dynamic>> claimSnap,
  ) {
    if (!claimSnap.exists) return;

    final claim = claimSnap.data() ?? <String, dynamic>{};
    final nextCount = _readInvoiceClaimCount(claim) - 1;
    if (nextCount <= 0) {
      tx.delete(claimRef);
      return;
    }

    tx.update(claimRef, {
      'activeJobCount': nextCount,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void _ensureMutableJobStatus(String status) {
    if (status == JobStatus.approved.name) {
      throw JobException.approvedRecordLocked();
    }
  }

  double _readAggregateDouble(Map<String, dynamic> data, String key) {
    return (data[key] as num?)?.toDouble() ?? 0;
  }

  void _validateSharedAggregateTotals(
    Map<String, dynamic> aggregate,
    JobModel job,
    String groupKey,
  ) {
    if (aggregate['groupKey'] != groupKey ||
        _readAggregateInt(aggregate, 'sharedInvoiceSplitUnits') !=
            job.sharedInvoiceSplitUnits ||
        _readAggregateInt(aggregate, 'sharedInvoiceWindowUnits') !=
            job.sharedInvoiceWindowUnits ||
        _readAggregateInt(aggregate, 'sharedInvoiceFreestandingUnits') !=
            job.sharedInvoiceFreestandingUnits ||
        _readAggregateInt(aggregate, 'sharedInvoiceUninstallSplitUnits') !=
            job.sharedInvoiceUninstallSplitUnits ||
        _readAggregateInt(aggregate, 'sharedInvoiceUninstallWindowUnits') !=
            job.sharedInvoiceUninstallWindowUnits ||
        _readAggregateInt(
              aggregate,
              'sharedInvoiceUninstallFreestandingUnits',
            ) !=
            job.sharedInvoiceUninstallFreestandingUnits ||
        _readAggregateInt(aggregate, 'sharedInvoiceBracketCount') !=
            job.sharedInvoiceBracketCount ||
        _readAggregateInt(aggregate, 'sharedDeliveryTeamCount') !=
            job.sharedDeliveryTeamCount ||
        (_readAggregateDouble(aggregate, 'sharedInvoiceDeliveryAmount') -
                    job.sharedInvoiceDeliveryAmount)
                .abs() >
            0.01) {
      throw JobException.sharedGroupMismatch();
    }
  }

  Map<String, dynamic> _sharedAggregateCreateData(
    JobModel job,
    String groupKey,
    int splitContribution,
    int windowContribution,
    int freestandingContribution,
    int uninstallSplitContribution,
    int uninstallWindowContribution,
    int uninstallFreestandingContribution,
    int bracketContribution,
    double deliveryContribution, {
    List<String> teamMemberIds = const [],
    List<String> teamMemberNames = const [],
  }) {
    // Team size is the count of all members including creator.
    // Falls back to job.sharedDeliveryTeamCount for legacy submits without a team roster.
    final teamCount = teamMemberIds.isNotEmpty
        ? teamMemberIds.length
        : job.sharedDeliveryTeamCount;
    return {
      'groupKey': groupKey,
      'companyId': job.companyId,
      'companyName': job.companyName,
      'clientName': job.clientName,
      'clientContact': job.clientContact,
      'sharedInvoiceSplitUnits': job.sharedInvoiceSplitUnits,
      'sharedInvoiceWindowUnits': job.sharedInvoiceWindowUnits,
      'sharedInvoiceFreestandingUnits': job.sharedInvoiceFreestandingUnits,
      'sharedInvoiceUninstallSplitUnits': job.sharedInvoiceUninstallSplitUnits,
      'sharedInvoiceUninstallWindowUnits':
          job.sharedInvoiceUninstallWindowUnits,
      'sharedInvoiceUninstallFreestandingUnits':
          job.sharedInvoiceUninstallFreestandingUnits,
      'sharedInvoiceBracketCount': job.sharedInvoiceBracketCount,
      'sharedDeliveryTeamCount': teamCount,
      'sharedInvoiceDeliveryAmount': job.sharedInvoiceDeliveryAmount,
      'consumedSplitUnits': splitContribution,
      'consumedWindowUnits': windowContribution,
      'consumedFreestandingUnits': freestandingContribution,
      'consumedUninstallSplitUnits': uninstallSplitContribution,
      'consumedUninstallWindowUnits': uninstallWindowContribution,
      'consumedUninstallFreestandingUnits': uninstallFreestandingContribution,
      'consumedBracketCount': bracketContribution,
      'consumedDeliveryAmount': deliveryContribution,
      'teamMemberIds': teamMemberIds.isEmpty ? [job.techId] : teamMemberIds,
      'teamMemberNames': teamMemberNames,
      'createdBy': job.techId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Future<void> _releaseSharedAggregateReservation(
    Transaction tx,
    JobModel job, {
    DocumentSnapshot<Map<String, dynamic>>? aggregateSnap,
  }) async {
    if (!job.isSharedInstall || job.sharedInstallGroupKey.isEmpty) return;

    final aggregateRef = _sharedAggregatesRef.doc(
      _sharedAggregateDocId(job.sharedInstallGroupKey),
    );
    final resolvedAggregateSnap = aggregateSnap ?? await tx.get(aggregateRef);
    if (!resolvedAggregateSnap.exists) return;

    final aggregate = resolvedAggregateSnap.data() ?? <String, dynamic>{};
    final nextConsumedSplitUnits =
        (_readAggregateInt(aggregate, 'consumedSplitUnits') -
                _unitsForType(job, AppConstants.unitTypeSplitAc))
            .clamp(0, 0x7FFFFFFF);
    final nextConsumedWindowUnits =
        (_readAggregateInt(aggregate, 'consumedWindowUnits') -
                _unitsForType(job, AppConstants.unitTypeWindowAc))
            .clamp(0, 0x7FFFFFFF);
    final nextConsumedFreestandingUnits =
        (_readAggregateInt(aggregate, 'consumedFreestandingUnits') -
                _unitsForType(job, AppConstants.unitTypeFreestandingAc))
            .clamp(0, 0x7FFFFFFF);
    final nextConsumedUninstallSplitUnits =
        (_readAggregateInt(aggregate, 'consumedUninstallSplitUnits') -
                _unitsForType(job, AppConstants.unitTypeUninstallSplit))
            .clamp(0, 0x7FFFFFFF);
    final nextConsumedUninstallWindowUnits =
        (_readAggregateInt(aggregate, 'consumedUninstallWindowUnits') -
                _unitsForType(job, AppConstants.unitTypeUninstallWindow))
            .clamp(0, 0x7FFFFFFF);
    final nextConsumedUninstallFreestandingUnits =
        (_readAggregateInt(aggregate, 'consumedUninstallFreestandingUnits') -
                _unitsForType(job, AppConstants.unitTypeUninstallFreestanding))
            .clamp(0, 0x7FFFFFFF);
    final nextConsumedBracketCount =
        (_readAggregateInt(aggregate, 'consumedBracketCount') -
                _bracketCount(job))
            .clamp(0, 0x7FFFFFFF);
    final nextConsumedDeliveryAmount =
        (_readAggregateDouble(aggregate, 'consumedDeliveryAmount') -
                (job.charges?.deliveryAmount ?? 0))
            .clamp(0, double.infinity);

    tx.update(aggregateRef, {
      'consumedSplitUnits': nextConsumedSplitUnits,
      'consumedWindowUnits': nextConsumedWindowUnits,
      'consumedFreestandingUnits': nextConsumedFreestandingUnits,
      'consumedUninstallSplitUnits': nextConsumedUninstallSplitUnits,
      'consumedUninstallWindowUnits': nextConsumedUninstallWindowUnits,
      'consumedUninstallFreestandingUnits':
          nextConsumedUninstallFreestandingUnits,
      'consumedBracketCount': nextConsumedBracketCount,
      'consumedDeliveryAmount': nextConsumedDeliveryAmount,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Re-reserve shared aggregate capacity when re-approving a previously
  /// rejected shared install job. This is the inverse of
  /// [_releaseSharedAggregateReservation] — it increments consumed counters
  /// that were decremented during rejection. (Finding #7 fix)
  Future<void> _reReserveSharedAggregateCapacity(
    Transaction tx,
    JobModel job,
  ) async {
    if (!job.isSharedInstall || job.sharedInstallGroupKey.isEmpty) return;

    final aggregateRef = _sharedAggregatesRef.doc(
      _sharedAggregateDocId(job.sharedInstallGroupKey),
    );
    final aggregateSnap = await tx.get(aggregateRef);
    if (!aggregateSnap.exists) return;

    final aggregate = aggregateSnap.data() ?? <String, dynamic>{};
    final nextConsumedSplitUnits =
        _readAggregateInt(aggregate, 'consumedSplitUnits') +
        _unitsForType(job, AppConstants.unitTypeSplitAc);
    final nextConsumedWindowUnits =
        _readAggregateInt(aggregate, 'consumedWindowUnits') +
        _unitsForType(job, AppConstants.unitTypeWindowAc);
    final nextConsumedFreestandingUnits =
        _readAggregateInt(aggregate, 'consumedFreestandingUnits') +
        _unitsForType(job, AppConstants.unitTypeFreestandingAc);
    final nextConsumedUninstallSplitUnits =
        _readAggregateInt(aggregate, 'consumedUninstallSplitUnits') +
        _unitsForType(job, AppConstants.unitTypeUninstallSplit);
    final nextConsumedUninstallWindowUnits =
        _readAggregateInt(aggregate, 'consumedUninstallWindowUnits') +
        _unitsForType(job, AppConstants.unitTypeUninstallWindow);
    final nextConsumedUninstallFreestandingUnits =
        _readAggregateInt(aggregate, 'consumedUninstallFreestandingUnits') +
        _unitsForType(job, AppConstants.unitTypeUninstallFreestanding);
    final nextConsumedBracketCount =
        _readAggregateInt(aggregate, 'consumedBracketCount') +
        _bracketCount(job);
    final nextConsumedDeliveryAmount =
        _readAggregateDouble(aggregate, 'consumedDeliveryAmount') +
        (job.charges?.deliveryAmount ?? 0);

    tx.update(aggregateRef, {
      'consumedSplitUnits': nextConsumedSplitUnits,
      'consumedWindowUnits': nextConsumedWindowUnits,
      'consumedFreestandingUnits': nextConsumedFreestandingUnits,
      'consumedUninstallSplitUnits': nextConsumedUninstallSplitUnits,
      'consumedUninstallWindowUnits': nextConsumedUninstallWindowUnits,
      'consumedUninstallFreestandingUnits':
          nextConsumedUninstallFreestandingUnits,
      'consumedBracketCount': nextConsumedBracketCount,
      'consumedDeliveryAmount': nextConsumedDeliveryAmount,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<JobStatus> submitJob(
    JobModel job, {
    DateTime? lockedBeforeDate,
    List<String> teamMemberIds = const [],
    List<String> teamMemberNames = const [],
  }) async {
    try {
      await _periodLockGuard.ensureUnlockedDate(
        job.date ?? DateTime.now(),
        cachedLockedBefore: lockedBeforeDate,
      );
      final normalizedInvoice = InvoiceUtils.normalize(job.invoiceNumber);
      final existingClaim = await _fetchInvoiceClaim(normalizedInvoice);
      final resetStaleClaim = await _canRepairOwnOrphanedClaim(
        normalizedInvoice,
        existingClaim,
      );
      debugPrint(
        'invoice_claim preflight invoice=$normalizedInvoice '
        'claimId=${_invoiceClaimDocId(normalizedInvoice)} '
        'exists=${existingClaim != null} '
        'company=${job.companyId} mode=${_invoiceReuseModeFor(job)} '
        'resetStaleClaim=$resetStaleClaim',
      );
      _validateInvoiceClaimReuse(
        job,
        existingClaim,
        allowOrphanedClaim: resetStaleClaim,
      );

      final resolvedStatus = job.status;

      final normalizedGroupKey = job.sharedInstallGroupKey.isEmpty
          ? ''
          : InvoiceUtils.normalize(job.sharedInstallGroupKey).toLowerCase();
      final resolvedGroupKey = normalizedGroupKey.isNotEmpty
          ? normalizedGroupKey
          : InvoiceUtils.sharedInstallGroupKey(
              companyId: job.companyId,
              invoiceNumber: normalizedInvoice,
            );

      if (job.isSharedInstall) {
        _validateSupportedSharedInstallUnits(job);

        final splitContribution = _unitsForType(
          job,
          AppConstants.unitTypeSplitAc,
        );
        final windowContribution = _unitsForType(
          job,
          AppConstants.unitTypeWindowAc,
        );
        final freestandingContribution = _unitsForType(
          job,
          AppConstants.unitTypeFreestandingAc,
        );
        final uninstallSplitContribution = _unitsForType(
          job,
          AppConstants.unitTypeUninstallSplit,
        );
        final uninstallWindowContribution = _unitsForType(
          job,
          AppConstants.unitTypeUninstallWindow,
        );
        final uninstallFreestandingContribution = _unitsForType(
          job,
          AppConstants.unitTypeUninstallFreestanding,
        );

        final typeLimits = <(String, int, int)>[
          (
            AppConstants.unitTypeSplitAc,
            splitContribution,
            job.sharedInvoiceSplitUnits,
          ),
          (
            AppConstants.unitTypeWindowAc,
            windowContribution,
            job.sharedInvoiceWindowUnits,
          ),
          (
            AppConstants.unitTypeFreestandingAc,
            freestandingContribution,
            job.sharedInvoiceFreestandingUnits,
          ),
          (
            AppConstants.unitTypeUninstallSplit,
            uninstallSplitContribution,
            job.sharedInvoiceUninstallSplitUnits,
          ),
          (
            AppConstants.unitTypeUninstallWindow,
            uninstallWindowContribution,
            job.sharedInvoiceUninstallWindowUnits,
          ),
          (
            AppConstants.unitTypeUninstallFreestanding,
            uninstallFreestandingContribution,
            job.sharedInvoiceUninstallFreestandingUnits,
          ),
          (
            _sharedBracketType,
            _bracketCount(job),
            job.sharedInvoiceBracketCount,
          ),
        ];

        for (final typeLimit in typeLimits) {
          final contribution = typeLimit.$2;
          final totalAllowed = typeLimit.$3;
          if (contribution <= 0) continue;
          if (totalAllowed <= 0 || contribution > totalAllowed) {
            throw JobException.sharedTypeUnitsExceeded(
              unitType: typeLimit.$1,
              remaining: totalAllowed < 0 ? 0 : totalAllowed,
            );
          }
        }
        final invoiceDeliveryAmount = job.sharedInvoiceDeliveryAmount;
        final deliveryShare = job.charges?.deliveryAmount ?? 0;
        if (deliveryShare > 0 && invoiceDeliveryAmount <= 0) {
          throw JobException.sharedUnitsExceeded(remaining: 0);
        }
        if (invoiceDeliveryAmount > 0) {
          if (job.sharedDeliveryTeamCount <= 0) {
            throw JobException.sharedDeliverySplitInvalid();
          }
        }

        final data = job.toFirestore();
        data['invoiceNumber'] = normalizedInvoice;
        data['sharedInstallGroupKey'] = resolvedGroupKey;
        data['status'] = resolvedStatus.name;
        data['date'] ??= FieldValue.serverTimestamp();
        data['submittedAt'] ??= FieldValue.serverTimestamp();

        final newJobRef = _jobsRef.doc();
        final aggregateRef = _sharedAggregatesRef.doc(
          _sharedAggregateDocId(resolvedGroupKey),
        );

        await firestore.runTransaction((tx) async {
          final aggregateSnap = await tx.get(aggregateRef);
          await _reserveInvoiceClaim(
            tx,
            job,
            normalizedInvoice,
            resetStaleCount: resetStaleClaim,
          );
          var consumedSplitUnits = 0;
          var consumedWindowUnits = 0;
          var consumedFreestandingUnits = 0;
          var consumedUninstallSplitUnits = 0;
          var consumedUninstallWindowUnits = 0;
          var consumedUninstallFreestandingUnits = 0;
          var consumedBracketCount = 0;
          var consumedDeliveryAmount = 0.0;

          if (aggregateSnap.exists) {
            final aggregate = aggregateSnap.data() ?? <String, dynamic>{};
            _validateSharedAggregateTotals(aggregate, job, resolvedGroupKey);
            // A12: Conflict guard — caller must be enrolled in the existing team roster.
            // Legacy aggregates without teamMemberIds skip this check.
            final existingTeamMemberIds = List<String>.from(
              aggregate['teamMemberIds'] as List? ?? [],
            );
            final callerUid = _currentUid();
            if (existingTeamMemberIds.isNotEmpty &&
                callerUid != null &&
                !existingTeamMemberIds.contains(callerUid)) {
              throw JobException.notTeamMember();
            }
            consumedSplitUnits = _readAggregateInt(
              aggregate,
              'consumedSplitUnits',
            );
            consumedWindowUnits = _readAggregateInt(
              aggregate,
              'consumedWindowUnits',
            );
            consumedFreestandingUnits = _readAggregateInt(
              aggregate,
              'consumedFreestandingUnits',
            );
            consumedUninstallSplitUnits = _readAggregateInt(
              aggregate,
              'consumedUninstallSplitUnits',
            );
            consumedUninstallWindowUnits = _readAggregateInt(
              aggregate,
              'consumedUninstallWindowUnits',
            );
            consumedUninstallFreestandingUnits = _readAggregateInt(
              aggregate,
              'consumedUninstallFreestandingUnits',
            );
            consumedBracketCount = _readAggregateInt(
              aggregate,
              'consumedBracketCount',
            );
            consumedDeliveryAmount = _readAggregateDouble(
              aggregate,
              'consumedDeliveryAmount',
            );
          }

          for (final typeLimit in typeLimits) {
            final typeName = typeLimit.$1;
            final contribution = typeLimit.$2;
            final totalAllowed = typeLimit.$3;
            if (contribution <= 0) continue;
            final consumed = switch (typeName) {
              AppConstants.unitTypeSplitAc => consumedSplitUnits,
              AppConstants.unitTypeWindowAc => consumedWindowUnits,
              AppConstants.unitTypeFreestandingAc => consumedFreestandingUnits,
              AppConstants.unitTypeUninstallSplit =>
                consumedUninstallSplitUnits,
              AppConstants.unitTypeUninstallWindow =>
                consumedUninstallWindowUnits,
              AppConstants.unitTypeUninstallFreestanding =>
                consumedUninstallFreestandingUnits,
              _sharedBracketType => consumedBracketCount,
              _ => 0,
            };
            final remaining = totalAllowed - consumed;
            if (contribution > remaining) {
              throw JobException.sharedTypeUnitsExceeded(
                unitType: typeName,
                remaining: remaining < 0 ? 0 : remaining,
              );
            }
          }

          if (invoiceDeliveryAmount > 0) {
            final remainingDelivery =
                invoiceDeliveryAmount - consumedDeliveryAmount;
            if (deliveryShare - remainingDelivery > 0.01) {
              throw JobException.sharedUnitsExceeded(
                remaining: remainingDelivery <= 0
                    ? 0
                    : remainingDelivery.floor(),
              );
            }
          }

          final nextConsumedSplitUnits = consumedSplitUnits + splitContribution;
          final nextConsumedWindowUnits =
              consumedWindowUnits + windowContribution;
          final nextConsumedFreestandingUnits =
              consumedFreestandingUnits + freestandingContribution;
          final nextConsumedUninstallSplitUnits =
              consumedUninstallSplitUnits + uninstallSplitContribution;
          final nextConsumedUninstallWindowUnits =
              consumedUninstallWindowUnits + uninstallWindowContribution;
          final nextConsumedUninstallFreestandingUnits =
              consumedUninstallFreestandingUnits +
              uninstallFreestandingContribution;
          final nextConsumedBracketCount =
              consumedBracketCount + _bracketCount(job);
          final nextConsumedDeliveryAmount =
              consumedDeliveryAmount + deliveryShare;

          if (aggregateSnap.exists) {
            // Backfill clientName/clientContact for legacy aggregates that
            // predate these fields being stored on the aggregate document.
            // This ensures team members can see the phone on the pre-fill form.
            final aggregateData = aggregateSnap.data() ?? <String, dynamic>{};
            final existingClientName =
                (aggregateData['clientName'] as String?) ?? '';
            final existingClientContact =
                (aggregateData['clientContact'] as String?) ?? '';
            final updatePayload = <String, dynamic>{
              'consumedSplitUnits': nextConsumedSplitUnits,
              'consumedWindowUnits': nextConsumedWindowUnits,
              'consumedFreestandingUnits': nextConsumedFreestandingUnits,
              'consumedUninstallSplitUnits': nextConsumedUninstallSplitUnits,
              'consumedUninstallWindowUnits': nextConsumedUninstallWindowUnits,
              'consumedUninstallFreestandingUnits':
                  nextConsumedUninstallFreestandingUnits,
              'consumedBracketCount': nextConsumedBracketCount,
              'consumedDeliveryAmount': nextConsumedDeliveryAmount,
              'updatedAt': FieldValue.serverTimestamp(),
            };
            if (existingClientName.isEmpty &&
                job.clientName.trim().isNotEmpty) {
              updatePayload['clientName'] = job.clientName.trim();
            }
            if (existingClientContact.isEmpty &&
                job.clientContact.trim().isNotEmpty) {
              updatePayload['clientContact'] = job.clientContact.trim();
            }
            tx.update(aggregateRef, updatePayload);
          } else {
            tx.set(
              aggregateRef,
              _sharedAggregateCreateData(
                job,
                resolvedGroupKey,
                splitContribution,
                windowContribution,
                freestandingContribution,
                uninstallSplitContribution,
                uninstallWindowContribution,
                uninstallFreestandingContribution,
                _bracketCount(job),
                deliveryShare,
                teamMemberIds: teamMemberIds,
                teamMemberNames: teamMemberNames,
              ),
            );
          }

          tx.set(newJobRef, data);
        });
        return resolvedStatus;
      }

      final data = job.toFirestore();
      data['invoiceNumber'] = normalizedInvoice;
      data['status'] = resolvedStatus.name;
      if (job.isSharedInstall) {
        data['sharedInstallGroupKey'] = resolvedGroupKey;
      }
      data['date'] ??= FieldValue.serverTimestamp();
      data['submittedAt'] ??= FieldValue.serverTimestamp();

      await firestore.runTransaction((tx) async {
        final newJobRef = _jobsRef.doc();
        await _reserveInvoiceClaim(
          tx,
          job,
          normalizedInvoice,
          resetStaleCount: resetStaleClaim,
        );
        tx.set(newJobRef, data);
      });
      return resolvedStatus;
    } on FirebaseException catch (e) {
      debugPrint('submitJob FirebaseException: ${e.code} — ${e.message}');
      if (e.code == 'unauthenticated') {
        throw AuthException.sessionExpired();
      }
      if (e.code == 'permission-denied') {
        throw JobException.permissionDenied();
      }
      if (e.code == 'failed-precondition') {
        throw const JobException(
          'job_backend_sync_in_progress',
          'Backend update is still syncing. Please retry in a minute.',
          'بیک اینڈ اپڈیٹ ابھی سنک ہو رہی ہے۔ ایک منٹ بعد دوبارہ کوشش کریں۔',
          'تحديث الخادم ما زال قيد المزامنة. حاول مرة أخرى بعد دقيقة.',
        );
      }
      if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        throw NetworkException.syncFailed();
      }
      throw JobException.saveFailed();
    } on JobException {
      rethrow;
    } catch (e) {
      debugPrint('submitJob unknown error: $e');
      throw JobException.saveFailed();
    }
  }

  Future<JobStatus> updateTechnicianJob(
    JobModel job, {
    required ApprovalConfig? approvalConfig,
  }) async {
    if (job.id.trim().isEmpty) {
      throw JobException.saveFailed();
    }

    try {
      final jobRef = _jobsRef.doc(job.id);
      final existingSnap = await jobRef.get();
      if (!existingSnap.exists) {
        throw JobException.saveFailed();
      }

      final existing = JobModel.fromFirestore(existingSnap);
      await _periodLockGuard.ensureUnlockedDate(
        existing.date ?? DateTime.now(),
        cachedLockedBefore: approvalConfig?.lockedBeforeDate,
      );
      await _periodLockGuard.ensureUnlockedDate(
        job.date ?? DateTime.now(),
        cachedLockedBefore: approvalConfig?.lockedBeforeDate,
      );

      if (existing.techId != job.techId) {
        throw JobException.permissionDenied();
      }
      if (existing.isSettlementAwaitingTechnician ||
          existing.isSettlementLocked) {
        throw JobException.settlementLocked();
      }

      final requiresApproval =
          ((job.isSharedInstall
              ? approvalConfig?.sharedJobApprovalRequired
              : approvalConfig?.jobApprovalRequired) ??
          true);
      // resubmitStatus: the target status when a rejected job is resubmitted.
      // Computed from current approval config.
      final resubmitStatus = requiresApproval
          ? JobStatus.pending
          : JobStatus.approved;

      // canEditDirectApproved: job is approved, approval is off, and settlement
      // has not started. Applies to both solo and shared install jobs — the
      // shared install path is handled separately with aggregate-delta logic.
      final canEditDirectApproved =
          existing.isApproved && !requiresApproval && existing.isUnpaid;
      final canEditPending = existing.isPending;
      final canResubmitRejected = existing.isRejected;

      if (!canEditDirectApproved && !canEditPending && !canResubmitRejected) {
        throw JobException.jobNotEditable();
      }

      // Pending edits must keep their existing status — Firestore rules
      // require status to be unchanged for technician pending-edit path.
      // Only rejected→resubmit uses the config-computed status (BUG B fix).
      // Approved direct-edit: requiresApproval==false → resubmitStatus==approved
      // (same as existing.status, so both branches are correct here).
      final nextStatus = canEditPending ? existing.status : resubmitStatus;

      final updated = job.copyWith(
        status: nextStatus,
        adminNote: '',
        approvedBy: null,
        reviewedAt: null,
        settlementStatus: JobSettlementStatus.unpaid,
        settlementBatchId: '',
        settlementAdminNote: '',
        settlementTechnicianComment: '',
        settlementRequestedBy: '',
        settlementRequestedAt: null,
        settlementRespondedAt: null,
        settlementCorrectedAt: null,
        settlementRound: 0,
      );

      final normalizedInvoice = InvoiceUtils.normalize(updated.invoiceNumber);
      final resolvedGroupKey = updated.isSharedInstall
          ? (updated.sharedInstallGroupKey.trim().isEmpty
                ? InvoiceUtils.sharedInstallGroupKey(
                    companyId: updated.companyId,
                    invoiceNumber: normalizedInvoice,
                  )
                : InvoiceUtils.normalize(
                    updated.sharedInstallGroupKey,
                  ).toLowerCase())
          : '';

      final data = updated.toFirestore();
      data['invoiceNumber'] = normalizedInvoice;
      data['status'] = nextStatus.name;
      data['sharedInstallGroupKey'] = resolvedGroupKey;

      // Preserve the original submittedAt — Firestore rules enforce equality
      // (request.resource.data.submittedAt == resource.data.submittedAt).
      // The form initialises submittedAt to DateTime.now(), so the value in
      // `updated` always differs from the stored Firestore Timestamp, causing
      // a PERMISSION_DENIED on every technician edit. We restore the raw
      // Timestamp directly from the fetched snapshot to guarantee equality.
      data['submittedAt'] = existingSnap.data()!['submittedAt'];

      // Remove keys that are outside the technician's allowed-update set.
      // importMeta is not in technicianMutableJobUpdate hasOnly — removing it
      // prevents spurious affectedKeys() failures on legacy or imported docs.
      // Settlement fields are not in the allowed set either; on documents that
      // predate the settlement feature these would appear as NEW keys in the
      // diff, failing the hasOnly check. Since we never want a tech edit to
      // touch settlement state, dropping them is both safe and correct.
      data.remove('importMeta');
      for (final k in const [
        'settlementStatus',
        'settlementBatchId',
        'settlementRound',
        'settlementAmount',
        'settlementPaymentMethod',
        'settlementAdminNote',
        'settlementTechnicianComment',
        'settlementRequestedBy',
        'settlementRequestedAt',
        'settlementRespondedAt',
        'settlementPaidAt',
        'settlementCorrectedAt',
      ]) {
        data.remove(k);
      }

      // Fast path: solo job (pending, rejected-resubmit, or approved-direct-edit).
      // Approved shared installs fall through to the aggregate-delta path below.
      if ((canEditDirectApproved && !existing.isSharedInstall) ||
          (canEditPending && !existing.isSharedInstall)) {
        // No aggregate update needed for solo jobs, but invoice-number edits must
        // still release the old claim and reserve the new one before the direct
        // Firestore write returns.
        await firestore.runTransaction((tx) async {
          await _reconcileInvoiceClaimForEdit(
            tx,
            existing,
            updated,
            normalizedInvoice,
          );
          tx.update(jobRef, data);
          tx.set(jobRef.collection(AppConstants.historySubCollection).doc(), {
            'changedBy': updated.techId,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': existing.status.name,
            'newStatus': nextStatus.name,
            'flow': 'approval',
            'action': 'technician_edit',
          });
        });
        return nextStatus;
      }

      // Shared install edit (pending or approved-direct): apply net-delta to
      // aggregate consumed counters so the group totals stay accurate.
      if ((canEditDirectApproved || canEditPending) &&
          existing.isSharedInstall) {
        // Pending shared install edit: apply net-delta to aggregate consumed counters
        // so the aggregate stays in sync when a tech corrects their unit counts.
        _validateSupportedSharedInstallUnits(updated);

        // Pre-flight: Firestore rules enforce that consumed counters are
        // monotonically non-decreasing (prevents fraud via reduction). If the
        // tech is trying to reduce any unit type, fail early with a clear error
        // instead of surfacing a permission-denied from Firestore (BUG D fix).
        final pr = _unitsForType(updated, AppConstants.unitTypeSplitAc);
        final pw = _unitsForType(updated, AppConstants.unitTypeWindowAc);
        final pf = _unitsForType(updated, AppConstants.unitTypeFreestandingAc);
        final pus = _unitsForType(updated, AppConstants.unitTypeUninstallSplit);
        final puw = _unitsForType(
          updated,
          AppConstants.unitTypeUninstallWindow,
        );
        final puf = _unitsForType(
          updated,
          AppConstants.unitTypeUninstallFreestanding,
        );
        final pb = _bracketCount(updated);
        final pd = updated.charges?.deliveryAmount ?? 0.0;
        final er = _unitsForType(existing, AppConstants.unitTypeSplitAc);
        final ew = _unitsForType(existing, AppConstants.unitTypeWindowAc);
        final ef = _unitsForType(existing, AppConstants.unitTypeFreestandingAc);
        final eus = _unitsForType(
          existing,
          AppConstants.unitTypeUninstallSplit,
        );
        final euw = _unitsForType(
          existing,
          AppConstants.unitTypeUninstallWindow,
        );
        final euf = _unitsForType(
          existing,
          AppConstants.unitTypeUninstallFreestanding,
        );
        final eb = _bracketCount(existing);
        final ed = existing.charges?.deliveryAmount ?? 0.0;
        if (pr < er ||
            pw < ew ||
            pf < ef ||
            pus < eus ||
            puw < euw ||
            puf < euf ||
            pb < eb ||
            pd < ed - 0.01) {
          throw JobException.sharedUnitReductionForbidden();
        }

        await firestore.runTransaction((tx) async {
          final aggregateRef = _sharedAggregatesRef.doc(
            _sharedAggregateDocId(resolvedGroupKey),
          );
          final aggregateSnap = await tx.get(aggregateRef);
          if (aggregateSnap.exists) {
            final agg = aggregateSnap.data() ?? <String, dynamic>{};

            // Old contributions — what this job originally added to the aggregate.
            final oldSplit = _unitsForType(
              existing,
              AppConstants.unitTypeSplitAc,
            );
            final oldWindow = _unitsForType(
              existing,
              AppConstants.unitTypeWindowAc,
            );
            final oldFreestanding = _unitsForType(
              existing,
              AppConstants.unitTypeFreestandingAc,
            );
            final oldUninstallSplit = _unitsForType(
              existing,
              AppConstants.unitTypeUninstallSplit,
            );
            final oldUninstallWindow = _unitsForType(
              existing,
              AppConstants.unitTypeUninstallWindow,
            );
            final oldUninstallFreestanding = _unitsForType(
              existing,
              AppConstants.unitTypeUninstallFreestanding,
            );
            final oldBracket = _bracketCount(existing);
            final oldDelivery = existing.charges?.deliveryAmount ?? 0.0;

            // New contributions — what the edited job will contribute.
            final newSplit = _unitsForType(
              updated,
              AppConstants.unitTypeSplitAc,
            );
            final newWindow = _unitsForType(
              updated,
              AppConstants.unitTypeWindowAc,
            );
            final newFreestanding = _unitsForType(
              updated,
              AppConstants.unitTypeFreestandingAc,
            );
            final newUninstallSplit = _unitsForType(
              updated,
              AppConstants.unitTypeUninstallSplit,
            );
            final newUninstallWindow = _unitsForType(
              updated,
              AppConstants.unitTypeUninstallWindow,
            );
            final newUninstallFreestanding = _unitsForType(
              updated,
              AppConstants.unitTypeUninstallFreestanding,
            );
            final newBracket = _bracketCount(updated);
            final newDelivery = updated.charges?.deliveryAmount ?? 0.0;

            // Current aggregate consumed values.
            final curSplit = _readAggregateInt(agg, 'consumedSplitUnits');
            final curWindow = _readAggregateInt(agg, 'consumedWindowUnits');
            final curFreestanding = _readAggregateInt(
              agg,
              'consumedFreestandingUnits',
            );
            final curUninstallSplit = _readAggregateInt(
              agg,
              'consumedUninstallSplitUnits',
            );
            final curUninstallWindow = _readAggregateInt(
              agg,
              'consumedUninstallWindowUnits',
            );
            final curUninstallFreestanding = _readAggregateInt(
              agg,
              'consumedUninstallFreestandingUnits',
            );
            final curBracket = _readAggregateInt(agg, 'consumedBracketCount');
            final curDelivery = _readAggregateDouble(
              agg,
              'consumedDeliveryAmount',
            );

            // Capacity check: new contribution must fit within what remains
            // after subtracting this tech's old contribution from the total.
            final totalSplit = _readAggregateInt(
              agg,
              'sharedInvoiceSplitUnits',
            );
            final totalWindow = _readAggregateInt(
              agg,
              'sharedInvoiceWindowUnits',
            );
            final totalFreestanding = _readAggregateInt(
              agg,
              'sharedInvoiceFreestandingUnits',
            );
            final totalUninstallSplit = _readAggregateInt(
              agg,
              'sharedInvoiceUninstallSplitUnits',
            );
            final totalUninstallWindow = _readAggregateInt(
              agg,
              'sharedInvoiceUninstallWindowUnits',
            );
            final totalUninstallFreestanding = _readAggregateInt(
              agg,
              'sharedInvoiceUninstallFreestandingUnits',
            );
            final totalBracket = _readAggregateInt(
              agg,
              'sharedInvoiceBracketCount',
            );

            void checkEditCapacity(
              String unitType,
              int curConsumed,
              int oldContrib,
              int newContrib,
              int total,
            ) {
              if (total <= 0 || newContrib <= 0) return;
              final othersConsumed = curConsumed - oldContrib;
              final remaining = (total - othersConsumed).clamp(0, total);
              if (newContrib > remaining) {
                throw JobException.sharedTypeUnitsExceeded(
                  unitType: unitType,
                  remaining: remaining,
                );
              }
            }

            checkEditCapacity(
              AppConstants.unitTypeSplitAc,
              curSplit,
              oldSplit,
              newSplit,
              totalSplit,
            );
            checkEditCapacity(
              AppConstants.unitTypeWindowAc,
              curWindow,
              oldWindow,
              newWindow,
              totalWindow,
            );
            checkEditCapacity(
              AppConstants.unitTypeFreestandingAc,
              curFreestanding,
              oldFreestanding,
              newFreestanding,
              totalFreestanding,
            );
            checkEditCapacity(
              AppConstants.unitTypeUninstallSplit,
              curUninstallSplit,
              oldUninstallSplit,
              newUninstallSplit,
              totalUninstallSplit,
            );
            checkEditCapacity(
              AppConstants.unitTypeUninstallWindow,
              curUninstallWindow,
              oldUninstallWindow,
              newUninstallWindow,
              totalUninstallWindow,
            );
            checkEditCapacity(
              AppConstants.unitTypeUninstallFreestanding,
              curUninstallFreestanding,
              oldUninstallFreestanding,
              newUninstallFreestanding,
              totalUninstallFreestanding,
            );
            checkEditCapacity(
              _sharedBracketType,
              curBracket,
              oldBracket,
              newBracket,
              totalBracket,
            );

            // Delivery capacity check.
            final totalDelivery = _readAggregateDouble(
              agg,
              'sharedInvoiceDeliveryAmount',
            );
            if (totalDelivery > 0 && newDelivery > 0) {
              final othersDelivery = curDelivery - oldDelivery;
              final remainingDelivery = totalDelivery - othersDelivery;
              if (newDelivery - remainingDelivery > 0.01) {
                throw JobException.sharedUnitsExceeded(
                  remaining: remainingDelivery <= 0
                      ? 0
                      : remainingDelivery.floor(),
                );
              }
            }

            // Apply net-delta: consumed += (new - old), clamped to [0, maxInt].
            tx.update(aggregateRef, {
              'consumedSplitUnits': (curSplit - oldSplit + newSplit).clamp(
                0,
                0x7FFFFFFF,
              ),
              'consumedWindowUnits': (curWindow - oldWindow + newWindow).clamp(
                0,
                0x7FFFFFFF,
              ),
              'consumedFreestandingUnits':
                  (curFreestanding - oldFreestanding + newFreestanding).clamp(
                    0,
                    0x7FFFFFFF,
                  ),
              'consumedUninstallSplitUnits':
                  (curUninstallSplit - oldUninstallSplit + newUninstallSplit)
                      .clamp(0, 0x7FFFFFFF),
              'consumedUninstallWindowUnits':
                  (curUninstallWindow - oldUninstallWindow + newUninstallWindow)
                      .clamp(0, 0x7FFFFFFF),
              'consumedUninstallFreestandingUnits':
                  (curUninstallFreestanding -
                          oldUninstallFreestanding +
                          newUninstallFreestanding)
                      .clamp(0, 0x7FFFFFFF),
              'consumedBracketCount': (curBracket - oldBracket + newBracket)
                  .clamp(0, 0x7FFFFFFF),
              'consumedDeliveryAmount':
                  (curDelivery - oldDelivery + newDelivery).clamp(
                    0.0,
                    double.infinity,
                  ),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
          // If the aggregate document is missing (edge case), still update the job.
          tx.update(jobRef, data);
          tx.set(jobRef.collection(AppConstants.historySubCollection).doc(), {
            'changedBy': updated.techId,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': existing.status.name,
            'newStatus': nextStatus.name,
            'flow': 'approval',
            'action': 'technician_edit',
          });
        });
        return nextStatus;
      }

      final existingClaim = await _fetchInvoiceClaim(normalizedInvoice);
      _validateInvoiceClaimReuse(updated, existingClaim);

      if (!updated.isSharedInstall) {
        await firestore.runTransaction((tx) async {
          await _reconcileInvoiceClaimForEdit(
            tx,
            existing,
            updated,
            normalizedInvoice,
          );
          tx.update(jobRef, data);
          tx.set(jobRef.collection(AppConstants.historySubCollection).doc(), {
            'changedBy': updated.techId,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': existing.status.name,
            'newStatus': nextStatus.name,
            'flow': 'approval',
            'action': 'technician_resubmit',
          });
        });
        return nextStatus;
      }

      _validateSupportedSharedInstallUnits(updated);
      final splitContribution = _unitsForType(
        updated,
        AppConstants.unitTypeSplitAc,
      );
      final windowContribution = _unitsForType(
        updated,
        AppConstants.unitTypeWindowAc,
      );
      final freestandingContribution = _unitsForType(
        updated,
        AppConstants.unitTypeFreestandingAc,
      );
      final uninstallSplitContribution = _unitsForType(
        updated,
        AppConstants.unitTypeUninstallSplit,
      );
      final uninstallWindowContribution = _unitsForType(
        updated,
        AppConstants.unitTypeUninstallWindow,
      );
      final uninstallFreestandingContribution = _unitsForType(
        updated,
        AppConstants.unitTypeUninstallFreestanding,
      );
      final deliveryShare = updated.charges?.deliveryAmount ?? 0;

      final typeLimits = <(String, int, int)>[
        (
          AppConstants.unitTypeSplitAc,
          splitContribution,
          updated.sharedInvoiceSplitUnits,
        ),
        (
          AppConstants.unitTypeWindowAc,
          windowContribution,
          updated.sharedInvoiceWindowUnits,
        ),
        (
          AppConstants.unitTypeFreestandingAc,
          freestandingContribution,
          updated.sharedInvoiceFreestandingUnits,
        ),
        (
          AppConstants.unitTypeUninstallSplit,
          uninstallSplitContribution,
          updated.sharedInvoiceUninstallSplitUnits,
        ),
        (
          AppConstants.unitTypeUninstallWindow,
          uninstallWindowContribution,
          updated.sharedInvoiceUninstallWindowUnits,
        ),
        (
          AppConstants.unitTypeUninstallFreestanding,
          uninstallFreestandingContribution,
          updated.sharedInvoiceUninstallFreestandingUnits,
        ),
        (
          _sharedBracketType,
          _bracketCount(updated),
          updated.sharedInvoiceBracketCount,
        ),
      ];

      for (final typeLimit in typeLimits) {
        final contribution = typeLimit.$2;
        final totalAllowed = typeLimit.$3;
        if (contribution <= 0) continue;
        if (totalAllowed <= 0 || contribution > totalAllowed) {
          throw JobException.sharedTypeUnitsExceeded(
            unitType: typeLimit.$1,
            remaining: totalAllowed < 0 ? 0 : totalAllowed,
          );
        }
      }

      await firestore.runTransaction((tx) async {
        final aggregateRef = _sharedAggregatesRef.doc(
          _sharedAggregateDocId(resolvedGroupKey),
        );
        final aggregateSnap = await tx.get(aggregateRef);
        await _reconcileInvoiceClaimForEdit(
          tx,
          existing,
          updated,
          normalizedInvoice,
        );

        var consumedSplitUnits = 0;
        var consumedWindowUnits = 0;
        var consumedFreestandingUnits = 0;
        var consumedUninstallSplitUnits = 0;
        var consumedUninstallWindowUnits = 0;
        var consumedUninstallFreestandingUnits = 0;
        var consumedBracketCount = 0;
        var consumedDeliveryAmount = 0.0;

        if (aggregateSnap.exists) {
          final aggregate = aggregateSnap.data() ?? <String, dynamic>{};
          _validateSharedAggregateTotals(aggregate, updated, resolvedGroupKey);
          consumedSplitUnits = _readAggregateInt(
            aggregate,
            'consumedSplitUnits',
          );
          consumedWindowUnits = _readAggregateInt(
            aggregate,
            'consumedWindowUnits',
          );
          consumedFreestandingUnits = _readAggregateInt(
            aggregate,
            'consumedFreestandingUnits',
          );
          consumedUninstallSplitUnits = _readAggregateInt(
            aggregate,
            'consumedUninstallSplitUnits',
          );
          consumedUninstallWindowUnits = _readAggregateInt(
            aggregate,
            'consumedUninstallWindowUnits',
          );
          consumedUninstallFreestandingUnits = _readAggregateInt(
            aggregate,
            'consumedUninstallFreestandingUnits',
          );
          consumedBracketCount = _readAggregateInt(
            aggregate,
            'consumedBracketCount',
          );
          consumedDeliveryAmount = _readAggregateDouble(
            aggregate,
            'consumedDeliveryAmount',
          );
        }

        for (final typeLimit in typeLimits) {
          final typeName = typeLimit.$1;
          final contribution = typeLimit.$2;
          final totalAllowed = typeLimit.$3;
          if (contribution <= 0) continue;
          final consumed = switch (typeName) {
            AppConstants.unitTypeSplitAc => consumedSplitUnits,
            AppConstants.unitTypeWindowAc => consumedWindowUnits,
            AppConstants.unitTypeFreestandingAc => consumedFreestandingUnits,
            AppConstants.unitTypeUninstallSplit => consumedUninstallSplitUnits,
            AppConstants.unitTypeUninstallWindow =>
              consumedUninstallWindowUnits,
            AppConstants.unitTypeUninstallFreestanding =>
              consumedUninstallFreestandingUnits,
            _sharedBracketType => consumedBracketCount,
            _ => 0,
          };
          final remaining = totalAllowed - consumed;
          if (contribution > remaining) {
            throw JobException.sharedTypeUnitsExceeded(
              unitType: typeName,
              remaining: remaining < 0 ? 0 : remaining,
            );
          }
        }

        if (updated.sharedInvoiceDeliveryAmount > 0) {
          final remainingDelivery =
              updated.sharedInvoiceDeliveryAmount - consumedDeliveryAmount;
          if (deliveryShare - remainingDelivery > 0.01) {
            throw JobException.sharedUnitsExceeded(
              remaining: remainingDelivery <= 0 ? 0 : remainingDelivery.floor(),
            );
          }
        }

        if (aggregateSnap.exists) {
          tx.update(aggregateRef, {
            'consumedSplitUnits': consumedSplitUnits + splitContribution,
            'consumedWindowUnits': consumedWindowUnits + windowContribution,
            'consumedFreestandingUnits':
                consumedFreestandingUnits + freestandingContribution,
            'consumedUninstallSplitUnits':
                consumedUninstallSplitUnits + uninstallSplitContribution,
            'consumedUninstallWindowUnits':
                consumedUninstallWindowUnits + uninstallWindowContribution,
            'consumedUninstallFreestandingUnits':
                consumedUninstallFreestandingUnits +
                uninstallFreestandingContribution,
            'consumedBracketCount':
                consumedBracketCount + _bracketCount(updated),
            'consumedDeliveryAmount': consumedDeliveryAmount + deliveryShare,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } else {
          tx.set(
            aggregateRef,
            _sharedAggregateCreateData(
              updated,
              resolvedGroupKey,
              splitContribution,
              windowContribution,
              freestandingContribution,
              uninstallSplitContribution,
              uninstallWindowContribution,
              uninstallFreestandingContribution,
              _bracketCount(updated),
              deliveryShare,
            ),
          );
        }

        tx.update(jobRef, data);
        tx.set(jobRef.collection(AppConstants.historySubCollection).doc(), {
          'changedBy': updated.techId,
          'changedAt': FieldValue.serverTimestamp(),
          'previousStatus': existing.status.name,
          'newStatus': nextStatus.name,
          'flow': 'approval',
          'action': 'technician_resubmit',
        });
      });

      return nextStatus;
    } on FirebaseException catch (e) {
      debugPrint(
        'updateTechnicianJob FirebaseException: ${e.code} — ${e.message}',
      );
      if (e.code == 'permission-denied') {
        throw JobException.permissionDenied();
      }
      throw JobException.saveFailed();
    } on JobException {
      rethrow;
    } catch (e) {
      debugPrint('updateTechnicianJob unknown error: $e');
      throw JobException.saveFailed();
    }
  }

  Future<void> approveJob(String jobId, String adminUid) async {
    try {
      await _periodLockGuard.ensureUnlockedDocument(_jobsRef.doc(jobId));
      await firestore.runTransaction((tx) async {
        final snap = await tx.get(_jobsRef.doc(jobId));
        final prevStatus = snap.data()?['status'] as String? ?? 'pending';
        _ensureMutableJobStatus(prevStatus);

        // Finding #7 fix: When re-approving a previously rejected shared
        // install, re-reserve the capacity that was released during rejection.
        if (prevStatus == 'rejected') {
          final job = JobModel.fromFirestore(snap);
          if (job.isSharedInstall && job.sharedInstallGroupKey.isNotEmpty) {
            await _reReserveSharedAggregateCapacity(tx, job);
          }
        }

        tx.update(_jobsRef.doc(jobId), {
          'status': 'approved',
          'approvedBy': adminUid,
          'reviewedAt': FieldValue.serverTimestamp(),
        });
        tx.set(
          _jobsRef
              .doc(jobId)
              .collection(AppConstants.historySubCollection)
              .doc(),
          {
            'changedBy': adminUid,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': prevStatus,
            'newStatus': 'approved',
          },
        );
      });
    } on JobException {
      rethrow;
    } on PeriodException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('approveJob error: ${e.code} — ${e.message}');
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('approveJob unknown: $e');
      throw JobException.saveFailed();
    }
  }

  /// Admin correction of an approved, unpaid job.
  /// Preserves status, settlement state, approvedBy, and reviewedAt.
  /// Sets adminEditedBy/adminEditedAt. For shared installs, applies a
  /// net-delta to aggregate consumed counters (no reduction guard — admin
  /// can decrease units). Capacity check still applies.
  Future<void> adminUpdateJob(JobModel job, String adminUid) async {
    if (job.id.trim().isEmpty) throw JobException.saveFailed();

    try {
      final jobRef = _jobsRef.doc(job.id);
      final existingSnap = await jobRef.get();
      if (!existingSnap.exists) throw JobException.saveFailed();

      final existing = JobModel.fromFirestore(existingSnap);

      if (!existing.isApproved || !existing.isUnpaid) {
        throw JobException.jobNotEditable();
      }

      final normalizedInvoice = InvoiceUtils.normalize(job.invoiceNumber);
      final resolvedGroupKey = job.isSharedInstall
          ? (job.sharedInstallGroupKey.trim().isEmpty
                ? InvoiceUtils.sharedInstallGroupKey(
                    companyId: job.companyId,
                    invoiceNumber: normalizedInvoice,
                  )
                : InvoiceUtils.normalize(
                    job.sharedInstallGroupKey,
                  ).toLowerCase())
          : '';

      final data = job.toFirestore();
      data['invoiceNumber'] = normalizedInvoice;
      data['sharedInstallGroupKey'] = resolvedGroupKey;
      data['adminEditedBy'] = adminUid;
      data['adminEditedAt'] = FieldValue.serverTimestamp();

      // Restore immutable fields from the existing snapshot.
      data['status'] = 'approved';
      data['techId'] = existing.techId;
      data['techName'] = existingSnap.data()!['techName'] ?? existing.techName;
      // For fields that may be absent in older / imported jobs, remove the key
      // entirely when the existing value is null so that Firestore's update()
      // does not move the field from "missing" to "null", which would add it
      // to affectedKeys() and fail the adminApprovedJobUpdate() hasOnly check.
      _restoreNullableSnapshotField(data, existingSnap.data()!, 'submittedAt');
      _restoreNullableSnapshotField(data, existingSnap.data()!, 'approvedBy');
      _restoreNullableSnapshotField(data, existingSnap.data()!, 'reviewedAt');
      data['adminNote'] = existingSnap.data()!['adminNote'] ?? '';
      data['settlementStatus'] =
          existingSnap.data()!['settlementStatus'] ?? 'unpaid';

      data.remove('importMeta');
      for (final k in const [
        'settlementBatchId',
        'settlementRound',
        'settlementAmount',
        'settlementPaymentMethod',
        'settlementAdminNote',
        'settlementTechnicianComment',
        'settlementRequestedBy',
        'settlementRequestedAt',
        'settlementRespondedAt',
        'settlementPaidAt',
        'settlementCorrectedAt',
        'isDeleted',
        'deletedAt',
        'editRequestedAt',
      ]) {
        data.remove(k);
      }

      if (!job.isSharedInstall) {
        await firestore.runTransaction((tx) async {
          await _reconcileInvoiceClaimsForEdit(
            tx,
            existing,
            job,
            normalizedInvoice,
            affectedJobCount: 1,
          );
          tx.update(jobRef, data);
          tx.set(jobRef.collection(AppConstants.historySubCollection).doc(), {
            'changedBy': adminUid,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': 'approved',
            'newStatus': 'approved',
            'flow': 'admin',
            'action': 'admin_edit',
          });
        });
        return;
      }

      // Shared install: fan-out shared-field corrections to all team member
      // docs and apply a net-delta to aggregate consumed counters.
      // If the groupKey changed (invoice number / company edited), the
      // aggregate doc is atomically renamed (copy-to-new-id + delete-old)
      // inside the same transaction.
      _validateSupportedSharedInstallUnits(job);
      final oldGroupKey = existing.sharedInstallGroupKey;
      final groupKeyChanged =
          oldGroupKey.isNotEmpty && oldGroupKey != resolvedGroupKey;

      // Query sibling docs BEFORE the transaction.
      // Firestore transactions cannot execute queries — doc IDs must be
      // known in advance so they can be read transactionally.
      final siblingSnaps = <DocumentSnapshot<Map<String, dynamic>>>[];
      if (oldGroupKey.isNotEmpty) {
        final sibQuery = await _jobsRef
            .where('sharedInstallGroupKey', isEqualTo: oldGroupKey)
            .get();
        for (final d in sibQuery.docs) {
          if (d.id != job.id) siblingSnaps.add(d);
        }
      }

      // Shared fields that must be propagated to every team member doc.
      // Per-tech fields (techId, techName, acUnits, contribution counts,
      // charges, settlement state) are deliberately excluded.
      final sharedFieldsUpdate = <String, dynamic>{
        'clientName': data['clientName'],
        'clientContact': data['clientContact'],
        'invoiceNumber': normalizedInvoice,
        'companyId': data['companyId'],
        'companyName': data['companyName'],
        'date': data['date'],
        'sharedInstallGroupKey': resolvedGroupKey,
        'sharedInvoiceTotalUnits': data['sharedInvoiceTotalUnits'],
        'sharedInvoiceSplitUnits': data['sharedInvoiceSplitUnits'],
        'sharedInvoiceWindowUnits': data['sharedInvoiceWindowUnits'],
        'sharedInvoiceFreestandingUnits':
            data['sharedInvoiceFreestandingUnits'],
        'sharedInvoiceUninstallSplitUnits':
            data['sharedInvoiceUninstallSplitUnits'],
        'sharedInvoiceUninstallWindowUnits':
            data['sharedInvoiceUninstallWindowUnits'],
        'sharedInvoiceUninstallFreestandingUnits':
            data['sharedInvoiceUninstallFreestandingUnits'],
        'sharedInvoiceBracketCount': data['sharedInvoiceBracketCount'],
        'sharedDeliveryTeamCount': data['sharedDeliveryTeamCount'],
        'sharedInvoiceDeliveryAmount': data['sharedInvoiceDeliveryAmount'],
        'adminEditedBy': adminUid,
        'adminEditedAt': FieldValue.serverTimestamp(),
      };

      await firestore.runTransaction((tx) async {
        // Read aggregate from wherever it currently lives.
        // If the groupKey changed the aggregate is still at the old key.
        final liveAggKey = groupKeyChanged ? oldGroupKey : resolvedGroupKey;
        final liveAggRef = _sharedAggregatesRef.doc(
          _sharedAggregateDocId(liveAggKey),
        );
        final aggregateSnap = await tx.get(liveAggRef);
        final affectedJobCount =
            siblingSnaps.where((snap) {
              final siblingData = snap.data();
              return siblingData?['status'] != 'rejected' &&
                  siblingData?['isDeleted'] != true;
            }).length +
            1;
        await _reconcileInvoiceClaimsForEdit(
          tx,
          existing,
          job,
          normalizedInvoice,
          affectedJobCount: affectedJobCount,
        );
        // Per-sibling proportional share adjustments; populated inside the
        // aggregateSnap.exists block where old invoice totals are available.
        final siblingShareAdjustments = <String, Map<String, dynamic>>{};
        if (aggregateSnap.exists) {
          final agg = aggregateSnap.data() ?? <String, dynamic>{};

          final oldSplit = _unitsForType(
            existing,
            AppConstants.unitTypeSplitAc,
          );
          final oldWindow = _unitsForType(
            existing,
            AppConstants.unitTypeWindowAc,
          );
          final oldFreestanding = _unitsForType(
            existing,
            AppConstants.unitTypeFreestandingAc,
          );
          final oldUninstallSplit = _unitsForType(
            existing,
            AppConstants.unitTypeUninstallSplit,
          );
          final oldUninstallWindow = _unitsForType(
            existing,
            AppConstants.unitTypeUninstallWindow,
          );
          final oldUninstallFreestanding = _unitsForType(
            existing,
            AppConstants.unitTypeUninstallFreestanding,
          );
          final oldBracket = _bracketCount(existing);
          final oldDelivery = existing.charges?.deliveryAmount ?? 0.0;

          final newSplit = _unitsForType(job, AppConstants.unitTypeSplitAc);
          final newWindow = _unitsForType(job, AppConstants.unitTypeWindowAc);
          final newFreestanding = _unitsForType(
            job,
            AppConstants.unitTypeFreestandingAc,
          );
          final newUninstallSplit = _unitsForType(
            job,
            AppConstants.unitTypeUninstallSplit,
          );
          final newUninstallWindow = _unitsForType(
            job,
            AppConstants.unitTypeUninstallWindow,
          );
          final newUninstallFreestanding = _unitsForType(
            job,
            AppConstants.unitTypeUninstallFreestanding,
          );
          final newBracket = _bracketCount(job);
          final newDelivery = job.charges?.deliveryAmount ?? 0.0;

          final curSplit = _readAggregateInt(agg, 'consumedSplitUnits');
          final curWindow = _readAggregateInt(agg, 'consumedWindowUnits');
          final curFreestanding = _readAggregateInt(
            agg,
            'consumedFreestandingUnits',
          );
          final curUninstallSplit = _readAggregateInt(
            agg,
            'consumedUninstallSplitUnits',
          );
          final curUninstallWindow = _readAggregateInt(
            agg,
            'consumedUninstallWindowUnits',
          );
          final curUninstallFreestanding = _readAggregateInt(
            agg,
            'consumedUninstallFreestandingUnits',
          );
          final curBracket = _readAggregateInt(agg, 'consumedBracketCount');
          final curDelivery = _readAggregateDouble(
            agg,
            'consumedDeliveryAmount',
          );

          final totalSplit = _readAggregateInt(agg, 'sharedInvoiceSplitUnits');
          final totalWindow = _readAggregateInt(
            agg,
            'sharedInvoiceWindowUnits',
          );
          final totalFreestanding = _readAggregateInt(
            agg,
            'sharedInvoiceFreestandingUnits',
          );
          final totalUninstallSplit = _readAggregateInt(
            agg,
            'sharedInvoiceUninstallSplitUnits',
          );
          final totalUninstallWindow = _readAggregateInt(
            agg,
            'sharedInvoiceUninstallWindowUnits',
          );
          final totalUninstallFreestanding = _readAggregateInt(
            agg,
            'sharedInvoiceUninstallFreestandingUnits',
          );
          final totalBracket = _readAggregateInt(
            agg,
            'sharedInvoiceBracketCount',
          );

          void checkCapacity(
            String unitType,
            int curConsumed,
            int oldContrib,
            int newContrib,
            int total,
          ) {
            if (total <= 0 || newContrib <= 0) return;
            final othersConsumed = curConsumed - oldContrib;
            final remaining = (total - othersConsumed).clamp(0, total);
            if (newContrib > remaining) {
              throw JobException.sharedTypeUnitsExceeded(
                unitType: unitType,
                remaining: remaining,
              );
            }
          }

          checkCapacity(
            AppConstants.unitTypeSplitAc,
            curSplit,
            oldSplit,
            newSplit,
            totalSplit,
          );
          checkCapacity(
            AppConstants.unitTypeWindowAc,
            curWindow,
            oldWindow,
            newWindow,
            totalWindow,
          );
          checkCapacity(
            AppConstants.unitTypeFreestandingAc,
            curFreestanding,
            oldFreestanding,
            newFreestanding,
            totalFreestanding,
          );
          checkCapacity(
            AppConstants.unitTypeUninstallSplit,
            curUninstallSplit,
            oldUninstallSplit,
            newUninstallSplit,
            totalUninstallSplit,
          );
          checkCapacity(
            AppConstants.unitTypeUninstallWindow,
            curUninstallWindow,
            oldUninstallWindow,
            newUninstallWindow,
            totalUninstallWindow,
          );
          checkCapacity(
            AppConstants.unitTypeUninstallFreestanding,
            curUninstallFreestanding,
            oldUninstallFreestanding,
            newUninstallFreestanding,
            totalUninstallFreestanding,
          );
          checkCapacity(
            _sharedBracketType,
            curBracket,
            oldBracket,
            newBracket,
            totalBracket,
          );

          final totalDelivery = _readAggregateDouble(
            agg,
            'sharedInvoiceDeliveryAmount',
          );
          if (totalDelivery > 0 && newDelivery > 0) {
            final othersDelivery = curDelivery - oldDelivery;
            final remainingDelivery = totalDelivery - othersDelivery;
            if (newDelivery - remainingDelivery > 0.01) {
              throw JobException.sharedUnitsExceeded(
                remaining: remainingDelivery <= 0
                    ? 0
                    : remainingDelivery.floor(),
              );
            }
          }

          // Compute updated consumed counters (net-delta, no reduction guard).
          final updatedConsumed = <String, dynamic>{
            'consumedSplitUnits': (curSplit - oldSplit + newSplit).clamp(
              0,
              0x7FFFFFFF,
            ),
            'consumedWindowUnits': (curWindow - oldWindow + newWindow).clamp(
              0,
              0x7FFFFFFF,
            ),
            'consumedFreestandingUnits':
                (curFreestanding - oldFreestanding + newFreestanding).clamp(
                  0,
                  0x7FFFFFFF,
                ),
            'consumedUninstallSplitUnits':
                (curUninstallSplit - oldUninstallSplit + newUninstallSplit)
                    .clamp(0, 0x7FFFFFFF),
            'consumedUninstallWindowUnits':
                (curUninstallWindow - oldUninstallWindow + newUninstallWindow)
                    .clamp(0, 0x7FFFFFFF),
            'consumedUninstallFreestandingUnits':
                (curUninstallFreestanding -
                        oldUninstallFreestanding +
                        newUninstallFreestanding)
                    .clamp(0, 0x7FFFFFFF),
            'consumedBracketCount': (curBracket - oldBracket + newBracket)
                .clamp(0, 0x7FFFFFFF),
            'consumedDeliveryAmount': (curDelivery - oldDelivery + newDelivery)
                .clamp(0.0, double.infinity),
            'updatedAt': FieldValue.serverTimestamp(),
          };

          // Proportionally recalculate each sibling's per-tech unit shares
          // when the admin changes the shared invoice totals. Without this,
          // a sibling's techSplitShare could exceed the new invoice total.
          for (final sib in siblingSnaps) {
            final sibData = sib.data() ?? <String, dynamic>{};
            final adj = <String, dynamic>{};
            void adjInt(String key, int oldTotal, int newTotal) {
              if (oldTotal <= 0 || newTotal == oldTotal) return;
              final oldShare = (sibData[key] as int?) ?? 0;
              adj[key] = (oldShare * newTotal ~/ oldTotal).clamp(0, newTotal);
            }

            adjInt('techSplitShare', totalSplit, newSplit);
            adjInt('techWindowShare', totalWindow, newWindow);
            adjInt('techFreestandingShare', totalFreestanding, newFreestanding);
            adjInt(
              'techUninstallSplitShare',
              totalUninstallSplit,
              newUninstallSplit,
            );
            adjInt(
              'techUninstallWindowShare',
              totalUninstallWindow,
              newUninstallWindow,
            );
            adjInt(
              'techUninstallFreestandingShare',
              totalUninstallFreestanding,
              newUninstallFreestanding,
            );
            adjInt('techBracketShare', totalBracket, newBracket);
            // Delivery: proportionally adjust charges.deliveryAmount
            if (totalDelivery > 0.001 &&
                (newDelivery - totalDelivery).abs() > 0.001) {
              final sibCharges =
                  (sibData['charges'] as Map<String, dynamic>?) ??
                  const <String, dynamic>{};
              final sibOldDelivery =
                  (sibCharges['deliveryAmount'] as num?)?.toDouble() ?? 0.0;
              final newSibDelivery =
                  (sibOldDelivery * newDelivery / totalDelivery).clamp(
                    0.0,
                    newDelivery,
                  );
              adj['charges'] = Map<String, dynamic>.from(sibCharges)
                ..['deliveryAmount'] = newSibDelivery;
            }
            if (adj.isNotEmpty) siblingShareAdjustments[sib.id] = adj;
          }

          if (groupKeyChanged) {
            // Rename aggregate: copy to new doc ID, delete old.
            // Consumed counters are preserved so future team submissions
            // can still reference the correct totals.
            final newAggRef = _sharedAggregatesRef.doc(
              _sharedAggregateDocId(resolvedGroupKey),
            );
            final renamedAgg = Map<String, dynamic>.from(agg)
              ..addAll(updatedConsumed)
              ..addAll({
                'groupKey': resolvedGroupKey,
                'clientName': data['clientName'],
                'clientContact': data['clientContact'],
                'companyId': data['companyId'],
                'companyName': data['companyName'],
                'sharedInvoiceSplitUnits': data['sharedInvoiceSplitUnits'],
                'sharedInvoiceWindowUnits': data['sharedInvoiceWindowUnits'],
                'sharedInvoiceFreestandingUnits':
                    data['sharedInvoiceFreestandingUnits'],
                'sharedInvoiceUninstallSplitUnits':
                    data['sharedInvoiceUninstallSplitUnits'],
                'sharedInvoiceUninstallWindowUnits':
                    data['sharedInvoiceUninstallWindowUnits'],
                'sharedInvoiceUninstallFreestandingUnits':
                    data['sharedInvoiceUninstallFreestandingUnits'],
                'sharedInvoiceBracketCount': data['sharedInvoiceBracketCount'],
                'sharedDeliveryTeamCount': data['sharedDeliveryTeamCount'],
                'sharedInvoiceDeliveryAmount':
                    data['sharedInvoiceDeliveryAmount'],
              });
            tx.set(newAggRef, renamedAgg);
            tx.delete(liveAggRef);
          } else {
            tx.update(liveAggRef, updatedConsumed);
          }
        }
        tx.update(jobRef, data);
        // Fan-out shared-field corrections to all sibling team-member docs.
        // Per-tech fields (techId, techName, acUnits, contribution counts,
        // charges, settlement state) are preserved on each sibling doc.
        // Share adjustments are merged per-sibling when invoice totals changed.
        for (final sib in siblingSnaps) {
          final sibUpdate = Map<String, dynamic>.from(sharedFieldsUpdate);
          final shareAdj = siblingShareAdjustments[sib.id];
          if (shareAdj != null) sibUpdate.addAll(shareAdj);
          tx.update(_jobsRef.doc(sib.id), sibUpdate);
        }
        tx.set(jobRef.collection(AppConstants.historySubCollection).doc(), {
          'changedBy': adminUid,
          'changedAt': FieldValue.serverTimestamp(),
          'previousStatus': 'approved',
          'newStatus': 'approved',
          'flow': 'admin',
          'action': 'admin_edit',
        });
      });
    } on JobException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('adminUpdateJob error: ${e.code} — ${e.message}');
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('adminUpdateJob unknown error: $e');
      throw JobException.saveFailed();
    }
  }

  Future<void> rejectJob(String jobId, String adminUid, String reason) async {
    try {
      await _periodLockGuard.ensureUnlockedDocument(_jobsRef.doc(jobId));
      await firestore.runTransaction((tx) async {
        final jobRef = _jobsRef.doc(jobId);
        final snap = await tx.get(jobRef);
        final prevStatus = snap.data()?['status'] as String? ?? 'pending';
        _ensureMutableJobStatus(prevStatus);
        final job = JobModel.fromFirestore(snap);

        final normalizedInvoice = InvoiceUtils.normalize(job.invoiceNumber);
        final claimRef = _invoiceClaimsRef.doc(
          _invoiceClaimDocId(normalizedInvoice),
        );
        final claimSnap = prevStatus != 'rejected'
            ? await tx.get(claimRef)
            : null;
        final aggregateRef = job.isSharedInstall && prevStatus != 'rejected'
            ? _sharedAggregatesRef.doc(
                _sharedAggregateDocId(job.sharedInstallGroupKey),
              )
            : null;
        final aggregateSnap = aggregateRef != null
            ? await tx.get(aggregateRef)
            : null;

        if (prevStatus != 'rejected' && claimSnap != null) {
          _releaseInvoiceClaimFromSnapshot(tx, claimRef, claimSnap);
        }
        if (job.isSharedInstall &&
            prevStatus != 'rejected' &&
            aggregateSnap != null) {
          await _releaseSharedAggregateReservation(
            tx,
            job,
            aggregateSnap: aggregateSnap,
          );
        }

        tx.update(jobRef, {
          'status': 'rejected',
          'approvedBy': adminUid,
          'adminNote': reason,
          'reviewedAt': FieldValue.serverTimestamp(),
        });
        tx.set(jobRef.collection(AppConstants.historySubCollection).doc(), {
          'changedBy': adminUid,
          'changedAt': FieldValue.serverTimestamp(),
          'previousStatus': prevStatus,
          'newStatus': 'rejected',
          'reason': reason,
        });
      });
    } on JobException {
      rethrow;
    } on PeriodException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('rejectJob error: ${e.code} — ${e.message}');
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('rejectJob unknown: $e');
      throw JobException.saveFailed();
    }
  }

  Future<List<JobModel>> fetchSettlementCandidates() async {
    // PER-001: warn when the 200-record cap is in danger of hiding records.
    // Full count aggregation requires Blaze tier; emit a debugPrint as a
    // developer-facing signal until the deployment upgrades.
    final snap = await _jobsRef
        .where('status', isEqualTo: JobStatus.approved.name)
        .where(
          'settlementStatus',
          whereIn: [
            JobSettlementStatus.unpaid.firestoreValue,
            JobSettlementStatus.correctionRequired.firestoreValue,
          ],
        )
        .orderBy('date', descending: true)
        .limit(200)
        .get();

    if (snap.docs.length >= 200) {
      debugPrint(
        '[JobRepository] WARNING: fetchSettlementCandidates hit the 200-record cap. '
        'Some unsettled jobs may not be visible. Consider upgrading to Blaze tier '
        'for COUNT aggregation queries (PER-001).',
      );
    }

    return snap.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
  }

  Future<List<JobModel>> fetchSettlementHistory() async {
    final snap = await _jobsRef
        .where('status', isEqualTo: JobStatus.approved.name)
        .where(
          'settlementStatus',
          whereIn: [
            JobSettlementStatus.confirmed.firestoreValue,
            JobSettlementStatus.disputedFinal.firestoreValue,
          ],
        )
        .orderBy('settlementRespondedAt', descending: true)
        .limit(200)
        .get();

    return snap.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
  }

  Future<
    ({
      int unpaidCount,
      double unpaidAmount,
      int pendingConfirmCount,
      int confirmedCount,
      int disputedCount,
    })
  >
  fetchSettlementSummary() async {
    final snap = await _jobsRef
        .where('status', isEqualTo: JobStatus.approved.name)
        .where(
          'settlementStatus',
          whereIn: [
            JobSettlementStatus.unpaid.firestoreValue,
            JobSettlementStatus.awaitingTechnician.firestoreValue,
            JobSettlementStatus.correctionRequired.firestoreValue,
            JobSettlementStatus.confirmed.firestoreValue,
            JobSettlementStatus.disputedFinal.firestoreValue,
          ],
        )
        .orderBy('date', descending: true)
        .limit(500)
        .get();

    var unpaidCount = 0;
    var unpaidAmount = 0.0;
    var pendingConfirmCount = 0;
    var confirmedCount = 0;
    var disputedCount = 0;

    for (final doc in snap.docs) {
      final data = doc.data();
      final status = (data['settlementStatus'] as String?) ?? 'unpaid';
      final amount = ((data['settlementAmount'] as num?) ?? 0).toDouble();

      switch (status) {
        case 'awaiting_technician':
          pendingConfirmCount++;
          unpaidAmount += amount;
          break;
        case 'correction_required':
          unpaidCount++;
          unpaidAmount += amount;
          break;
        case 'confirmed':
          confirmedCount++;
          break;
        case 'disputed_final':
          disputedCount++;
          break;
        default:
          unpaidCount++;
          unpaidAmount += amount;
      }
    }

    return (
      unpaidCount: unpaidCount,
      unpaidAmount: unpaidAmount,
      pendingConfirmCount: pendingConfirmCount,
      confirmedCount: confirmedCount,
      disputedCount: disputedCount,
    );
  }

  Stream<List<JobModel>> technicianSettlementInbox(String techId) {
    return _jobsRef
        .where('techId', isEqualTo: techId)
        .where(
          'settlementStatus',
          isEqualTo: JobSettlementStatus.awaitingTechnician.firestoreValue,
        )
        .orderBy('settlementRequestedAt', descending: true)
        .limit(200)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => JobModel.fromFirestore(doc)).toList(),
        );
  }

  Stream<List<JobModel>> settlementBatchJobs(String batchId) {
    return _jobsRef
        .where('settlementBatchId', isEqualTo: batchId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => JobModel.fromFirestore(doc)).toList(),
        );
  }

  Future<String> markJobsAsPaid(
    List<String> jobIds,
    String adminUid, {
    String adminNote = '',
    double amountPerJob = 0,
    String paymentMethod = 'manual',
    DateTime? paidAt,
  }) async {
    try {
      if (amountPerJob <= 0) {
        throw JobException.settlementAmountMustBePositive();
      }

      final normalizedPaymentMethod = paymentMethod.trim();
      if (normalizedPaymentMethod.isEmpty) {
        throw JobException.settlementPaymentMethodRequired();
      }

      final normalizedIds = jobIds
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList(growable: false);
      if (normalizedIds.isEmpty) {
        throw JobException.settlementBatchNotFound();
      }

      final refs = normalizedIds
          .map((id) => _jobsRef.doc(id))
          .toList(growable: false);
      final batchId = 'pay_${_jobsRef.doc().id}';

      await firestore.runTransaction((tx) async {
        final jobs = <JobModel>[];
        for (final ref in refs) {
          final snap = await tx.get(ref);
          if (!snap.exists) {
            throw JobException.settlementBatchNotFound();
          }
          jobs.add(JobModel.fromFirestore(snap));
        }

        final techIds = jobs.map((job) => job.techId).toSet();
        if (techIds.length != 1) {
          throw JobException.saveFailed();
        }

        for (final job in jobs) {
          if (!job.isApproved) {
            throw JobException.jobNotEditable();
          }
          if (!job.isUnpaid) {
            throw JobException.settlementAlreadyFinalized();
          }
          final ref = _jobsRef.doc(job.id);
          tx.update(ref, {
            'settlementStatus':
                JobSettlementStatus.awaitingTechnician.firestoreValue,
            'settlementBatchId': batchId,
            'settlementRound': 1,
            'settlementAmount': amountPerJob,
            'settlementPaymentMethod': normalizedPaymentMethod,
            'settlementAdminNote': adminNote,
            'settlementTechnicianComment': '',
            'settlementRequestedBy': adminUid,
            'settlementRequestedAt': FieldValue.serverTimestamp(),
            'settlementRespondedAt': null,
            'settlementPaidAt': paidAt == null
                ? FieldValue.serverTimestamp()
                : Timestamp.fromDate(paidAt),
            'settlementCorrectedAt': null,
          });
          tx.set(ref.collection(AppConstants.historySubCollection).doc(), {
            'changedBy': adminUid,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': job.settlementStatus.firestoreValue,
            'newStatus': JobSettlementStatus.awaitingTechnician.firestoreValue,
            'flow': 'settlement',
            'action': 'mark_paid',
            'reason': adminNote,
          });
        }
      });

      return batchId;
    } on JobException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('markJobsAsPaid error: ${e.code} — ${e.message}');
      if (e.code == 'permission-denied') {
        throw JobException.permissionDenied();
      }
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('markJobsAsPaid unknown: $e');
      throw JobException.saveFailed();
    }
  }

  Future<void> confirmSettlementBatch(String batchId) async {
    try {
      final techId = _currentUid();
      if (techId == null || techId.trim().isEmpty) {
        throw JobException.permissionDenied();
      }

      final docRefs = await _jobsRef
          .where('settlementBatchId', isEqualTo: batchId)
          .where('techId', isEqualTo: techId)
          .get()
          .then(
            (snap) =>
                snap.docs.map((doc) => doc.reference).toList(growable: false),
          );
      if (docRefs.isEmpty) {
        throw JobException.settlementBatchNotFound();
      }

      await firestore.runTransaction((tx) async {
        for (final ref in docRefs) {
          final snap = await tx.get(ref);
          if (!snap.exists) {
            throw JobException.settlementBatchNotFound();
          }
          final job = JobModel.fromFirestore(snap);
          if (job.techId != techId) {
            throw JobException.permissionDenied();
          }
          if (!job.isSettlementAwaitingTechnician) {
            throw JobException.settlementAlreadyFinalized();
          }
          tx.update(ref, {
            'settlementStatus': JobSettlementStatus.confirmed.firestoreValue,
            'settlementRespondedAt': FieldValue.serverTimestamp(),
          });
          tx.set(ref.collection(AppConstants.historySubCollection).doc(), {
            'changedBy': techId,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': job.settlementStatus.firestoreValue,
            'newStatus': JobSettlementStatus.confirmed.firestoreValue,
            'flow': 'settlement',
            'action': 'confirm_received',
          });
        }
      });
    } on JobException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('confirmSettlementBatch error: ${e.code} — ${e.message}');
      if (e.code == 'permission-denied') {
        throw JobException.permissionDenied();
      }
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('confirmSettlementBatch unknown: $e');
      throw JobException.saveFailed();
    }
  }

  Future<void> rejectSettlementBatch(String batchId, String comment) async {
    try {
      final techId = _currentUid();
      if (techId == null || techId.trim().isEmpty) {
        throw JobException.permissionDenied();
      }

      final normalizedComment = comment.trim();
      if (normalizedComment.isEmpty) {
        throw JobException.saveFailed();
      }

      final docRefs = await _jobsRef
          .where('settlementBatchId', isEqualTo: batchId)
          .where('techId', isEqualTo: techId)
          .get()
          .then(
            (snap) =>
                snap.docs.map((doc) => doc.reference).toList(growable: false),
          );
      if (docRefs.isEmpty) {
        throw JobException.settlementBatchNotFound();
      }

      await firestore.runTransaction((tx) async {
        for (final ref in docRefs) {
          final snap = await tx.get(ref);
          if (!snap.exists) {
            throw JobException.settlementBatchNotFound();
          }
          final job = JobModel.fromFirestore(snap);
          if (job.techId != techId) {
            throw JobException.permissionDenied();
          }
          if (!job.isSettlementAwaitingTechnician) {
            throw JobException.settlementAlreadyFinalized();
          }
          final nextStatus = job.settlementRound >= 2
              ? JobSettlementStatus.disputedFinal
              : JobSettlementStatus.correctionRequired;

          tx.update(ref, {
            'settlementStatus': nextStatus.firestoreValue,
            'settlementTechnicianComment': normalizedComment,
            'settlementRespondedAt': FieldValue.serverTimestamp(),
          });
          tx.set(ref.collection(AppConstants.historySubCollection).doc(), {
            'changedBy': techId,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': job.settlementStatus.firestoreValue,
            'newStatus': nextStatus.firestoreValue,
            'flow': 'settlement',
            'action': 'reject_payment',
            'reason': normalizedComment,
          });
        }
      });
    } on JobException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('rejectSettlementBatch error: ${e.code} — ${e.message}');
      if (e.code == 'permission-denied') {
        throw JobException.permissionDenied();
      }
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('rejectSettlementBatch unknown: $e');
      throw JobException.saveFailed();
    }
  }

  Future<void> resubmitSettlementBatch(
    String batchId,
    String adminUid, {
    String adminNote = '',
  }) async {
    try {
      final docRefs = await _jobsRef
          .where('settlementBatchId', isEqualTo: batchId)
          .get()
          .then(
            (snap) =>
                snap.docs.map((doc) => doc.reference).toList(growable: false),
          );
      if (docRefs.isEmpty) {
        throw JobException.settlementBatchNotFound();
      }

      await firestore.runTransaction((tx) async {
        for (final ref in docRefs) {
          final snap = await tx.get(ref);
          if (!snap.exists) {
            throw JobException.settlementBatchNotFound();
          }
          final job = JobModel.fromFirestore(snap);
          if (!job.isSettlementCorrectionRequired) {
            throw JobException.settlementAlreadyFinalized();
          }
          if (job.settlementRound >= 2) {
            throw JobException.settlementCorrectionCycleExceeded();
          }

          tx.update(ref, {
            'settlementStatus':
                JobSettlementStatus.awaitingTechnician.firestoreValue,
            'settlementRound': 2,
            'settlementAdminNote': adminNote,
            'settlementRequestedBy': adminUid,
            'settlementRequestedAt': FieldValue.serverTimestamp(),
            'settlementCorrectedAt': FieldValue.serverTimestamp(),
            'settlementRespondedAt': null,
          });
          tx.set(ref.collection(AppConstants.historySubCollection).doc(), {
            'changedBy': adminUid,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': job.settlementStatus.firestoreValue,
            'newStatus': JobSettlementStatus.awaitingTechnician.firestoreValue,
            'flow': 'settlement',
            'action': 'resubmit_payment',
            'reason': adminNote,
          });
        }
      });
    } on JobException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('resubmitSettlementBatch error: ${e.code} — ${e.message}');
      if (e.code == 'permission-denied') {
        throw JobException.permissionDenied();
      }
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('resubmitSettlementBatch unknown: $e');
      throw JobException.saveFailed();
    }
  }

  Future<void> resolveDisputedSettlement(
    String batchId,
    String adminUid, {
    String resolutionNote = '',
  }) async {
    try {
      final docRefs = await _jobsRef
          .where('settlementBatchId', isEqualTo: batchId)
          .get()
          .then(
            (snap) =>
                snap.docs.map((doc) => doc.reference).toList(growable: false),
          );
      if (docRefs.isEmpty) {
        throw JobException.settlementBatchNotFound();
      }

      await firestore.runTransaction((tx) async {
        for (final ref in docRefs) {
          final snap = await tx.get(ref);
          if (!snap.exists) {
            throw JobException.settlementBatchNotFound();
          }
          final job = JobModel.fromFirestore(snap);
          if (!job.isSettlementDisputedFinal) {
            throw JobException.settlementAlreadyFinalized();
          }

          tx.update(ref, {
            'settlementStatus': JobSettlementStatus.confirmed.firestoreValue,
            'settlementAdminNote': resolutionNote,
          });
          tx.set(ref.collection(AppConstants.historySubCollection).doc(), {
            'changedBy': adminUid,
            'changedAt': FieldValue.serverTimestamp(),
            'previousStatus': job.settlementStatus.firestoreValue,
            'newStatus': JobSettlementStatus.confirmed.firestoreValue,
            'flow': 'settlement',
            'action': 'admin_resolution',
            'reason': resolutionNote,
          });
        }
      });
    } on JobException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('resolveDisputedSettlement error: ${e.code} — ${e.message}');
      if (e.code == 'permission-denied') {
        throw JobException.permissionDenied();
      }
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('resolveDisputedSettlement unknown: $e');
      throw JobException.saveFailed();
    }
  }

  Future<void> bulkApproveJobs(List<String> jobIds, String adminUid) async {
    try {
      if (jobIds.isEmpty) return;
      const chunkSize = 100;
      for (var start = 0; start < jobIds.length; start += chunkSize) {
        final end = (start + chunkSize > jobIds.length)
            ? jobIds.length
            : start + chunkSize;
        final chunk = jobIds.sublist(start, end);
        final snaps = await Future.wait(
          chunk.map((id) => _jobsRef.doc(id).get()),
        );

        // Finding #7 fix: Collect rejected shared installs that need
        // capacity re-reservation before batch-approving.
        final sharedReReservations = <DocumentSnapshot<Map<String, dynamic>>>[];

        final batch = firestore.batch();
        for (final snap in snaps) {
          if (!snap.exists) continue;

          final prevStatus = snap.data()?['status'] as String? ?? 'pending';
          if (prevStatus == JobStatus.approved.name) continue;

          if (prevStatus == 'rejected') {
            final job = JobModel.fromFirestore(snap);
            if (job.isSharedInstall && job.sharedInstallGroupKey.isNotEmpty) {
              sharedReReservations.add(snap);
            }
          }

          batch.update(snap.reference, {
            'status': 'approved',
            'approvedBy': adminUid,
            'reviewedAt': FieldValue.serverTimestamp(),
          });
          batch.set(
            snap.reference.collection(AppConstants.historySubCollection).doc(),
            {
              'changedBy': adminUid,
              'changedAt': FieldValue.serverTimestamp(),
              'previousStatus': prevStatus,
              'newStatus': 'approved',
            },
          );
        }

        // Handle shared aggregate re-reservations in individual transactions
        // before committing the batch (transactions guarantee atomicity).
        for (final snap in sharedReReservations) {
          final job = JobModel.fromFirestore(snap);
          await firestore.runTransaction((tx) async {
            await _reReserveSharedAggregateCapacity(tx, job);
          });
        }

        await batch.commit();
      }
    } on JobException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('bulkApproveJobs error: ${e.code} — ${e.message}');
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('bulkApproveJobs unknown: $e');
      throw JobException.saveFailed();
    }
  }

  Stream<List<JobModel>> technicianJobs(String techId) {
    // isDeleted is filtered in Dart rather than Firestore so the existing
    // (techId, submittedAt) composite index continues to be used.
    // Adding isNotEqualTo to the Firestore query would require a new
    // (techId, isDeleted, submittedAt) index that is not deployed.
    return _jobsRef
        .where('techId', isEqualTo: techId)
        .orderBy('submittedAt', descending: true)
        .limit(500)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => JobModel.fromFirestore(doc))
              .where((job) => !job.isDeleted)
              .toList(),
        );
  }

  Stream<List<JobModel>> pendingApprovals() {
    // isDeleted is filtered in Dart to reuse the existing (status, submittedAt)
    // index. A Firestore-level isNotEqualTo filter would require a new
    // (status, isDeleted, submittedAt) composite index.
    return _jobsRef
        .where('status', isEqualTo: 'pending')
        .orderBy('submittedAt', descending: false)
        .limit(200)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => JobModel.fromFirestore(doc))
              .where((job) => !job.isDeleted)
              .toList(),
        );
  }

  Stream<List<JobModel>> approvedSharedInstalls() {
    return _jobsRef
        .where('status', isEqualTo: 'approved')
        .where('isSharedInstall', isEqualTo: true)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => JobModel.fromFirestore(doc))
              .where((job) => !job.isDeleted)
              .toList(),
        );
  }

  Stream<List<JobModel>> allJobs() {
    return _jobsRef
        .orderBy('submittedAt', descending: true)
        .limit(150)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => JobModel.fromFirestore(doc))
              .where((job) => !job.isDeleted)
              .toList(),
        );
  }

  /// Monthly jobs for a tech — used by summary screen.
  Stream<List<JobModel>> monthlyJobs(String techId, DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return _jobsRef
        .where('techId', isEqualTo: techId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => JobModel.fromFirestore(doc)).toList(),
        );
  }

  Future<List<JobModel>> jobsForPeriod(DateTime start, DateTime end) async {
    final snap = await _jobsRef
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .get();

    return snap.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
  }

  Stream<List<JobModel>> watchJobsForCompanyDay({
    required String companyId,
    required DateTime day,
  }) {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    return _jobsRef
        .where('companyId', isEqualTo: companyId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .orderBy('date', descending: true)
        .limit(500)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map(JobModel.fromFirestore)
              .where((job) => !job.isDeleted)
              .toList(),
        );
  }

  Future<List<JobModel>> jobsForAdminFilter({
    DateTime? start,
    DateTime? end,
    String? techId,
  }) async {
    Query<Map<String, dynamic>> query = _jobsRef;

    if (techId != null && techId.trim().isNotEmpty) {
      query = query.where('techId', isEqualTo: techId.trim());
    }
    if (start != null) {
      query = query.where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(start),
      );
    }
    if (end != null) {
      query = query.where('date', isLessThanOrEqualTo: Timestamp.fromDate(end));
    }

    final snap = await query.orderBy('date', descending: true).get();
    return snap.docs.map((doc) => JobModel.fromFirestore(doc)).toList();
  }

  Future<int> importJobs(List<JobModel> jobs) async {
    try {
      if (jobs.isEmpty) return 0;
      final chunks = <List<JobModel>>[];
      const chunkSize = 100;
      for (var i = 0; i < jobs.length; i += chunkSize) {
        final end = (i + chunkSize > jobs.length) ? jobs.length : i + chunkSize;
        chunks.add(jobs.sublist(i, end));
      }

      var imported = 0;
      for (final chunk in chunks) {
        final normalizedChunk = chunk
            .map(
              (job) => job.copyWith(
                invoiceNumber: InvoiceUtils.normalize(job.invoiceNumber),
              ),
            )
            .toList(growable: false);
        final refs = normalizedChunk
            .map((job) => _jobsRef.doc(_safeImportDocId(job)))
            .toList(growable: false);
        final existingJobDocs = await Future.wait(refs.map((ref) => ref.get()));

        final jobsToCreate =
            <({JobModel job, DocumentReference<Map<String, dynamic>> ref})>[];
        for (var i = 0; i < normalizedChunk.length; i++) {
          if (existingJobDocs[i].exists) {
            continue;
          }
          jobsToCreate.add((job: normalizedChunk[i], ref: refs[i]));
        }

        if (jobsToCreate.isEmpty) {
          continue;
        }

        final claimBumps = <String, Map<String, dynamic>>{};
        for (final item in jobsToCreate) {
          final claimId = _invoiceClaimDocId(item.job.invoiceNumber);
          final nextReuseMode = _invoiceReuseModeFor(item.job);
          final entry = claimBumps.putIfAbsent(
            claimId,
            () => {
              'invoiceNumber': item.job.invoiceNumber,
              'companyId': item.job.companyId,
              'companyName': item.job.companyName,
              'reuseMode': nextReuseMode,
              'activeJobCount': 0,
              'createdBy': item.job.techId,
            },
          );

          final existingCompanyId = (entry['companyId'] as String?) ?? '';
          final existingReuseMode =
              (entry['reuseMode'] as String?) ?? _invoiceReuseModeSolo;
          if (existingCompanyId != item.job.companyId ||
              existingReuseMode != nextReuseMode) {
            throw JobException.duplicateInvoice();
          }

          entry['activeJobCount'] =
              ((entry['activeJobCount'] as int?) ?? 0) + 1;
        }

        await firestore.runTransaction((tx) async {
          final existingJobs =
              <String, DocumentSnapshot<Map<String, dynamic>>>{};
          for (final item in jobsToCreate) {
            existingJobs[item.ref.id] = await tx.get(item.ref);
          }

          final existingClaims =
              <String, DocumentSnapshot<Map<String, dynamic>>>{};
          for (final entry in claimBumps.entries) {
            final claimRef = _invoiceClaimsRef.doc(entry.key);
            existingClaims[entry.key] = await tx.get(claimRef);
          }

          for (final item in jobsToCreate) {
            final existing = existingJobs[item.ref.id];
            if (existing != null && existing.exists) {
              continue;
            }
            final data = item.job.toFirestore();
            data['date'] ??= FieldValue.serverTimestamp();
            data['submittedAt'] ??= FieldValue.serverTimestamp();
            tx.set(item.ref, data);
            imported++;
          }

          for (final entry in claimBumps.entries) {
            final claimRef = _invoiceClaimsRef.doc(entry.key);
            final bump = entry.value;
            final increment = bump['activeJobCount'] as int? ?? 0;
            final existingClaimDoc = existingClaims[entry.key];

            if (existingClaimDoc != null && existingClaimDoc.exists) {
              final existingData =
                  existingClaimDoc.data() ?? <String, dynamic>{};
              final existingCompanyId =
                  (existingData['companyId'] as String?) ?? '';
              final existingReuseMode =
                  (existingData['reuseMode'] as String?) ??
                  _invoiceReuseModeSolo;
              if (existingCompanyId != bump['companyId'] ||
                  existingReuseMode != bump['reuseMode']) {
                throw JobException.duplicateInvoice();
              }

              tx.set(claimRef, {
                'invoiceNumber':
                    existingData['invoiceNumber'] ?? bump['invoiceNumber'],
                'companyId': existingData['companyId'] ?? bump['companyId'],
                'companyName':
                    existingData['companyName'] ?? bump['companyName'],
                'reuseMode': existingData['reuseMode'] ?? bump['reuseMode'],
                'activeJobCount':
                    ((existingData['activeJobCount'] as num?)?.toInt() ?? 0) +
                    increment,
                'createdBy': existingData['createdBy'] ?? bump['createdBy'],
                'createdAt':
                    existingData['createdAt'] ?? FieldValue.serverTimestamp(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
            } else {
              tx.set(claimRef, {
                'invoiceNumber': bump['invoiceNumber'],
                'companyId': bump['companyId'],
                'companyName': bump['companyName'],
                'reuseMode': bump['reuseMode'],
                'activeJobCount': increment,
                'createdBy': bump['createdBy'],
                'createdAt': FieldValue.serverTimestamp(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
            }
          }
        });
      }
      return imported;
    } on FirebaseException catch (e) {
      debugPrint('importJobs FirebaseException: ${e.code} — ${e.message}');
      if (e.code == 'permission-denied') {
        throw const JobException(
          'job_import_permission_denied',
          'You do not have permission to import jobs. Contact your admin.',
          'آپ کو jobs درآمد کرنے کی اجازت نہیں۔ اپنے ایڈمن سے رابطہ کریں۔',
          'ليس لديك إذن لاستيراد الوظائف. تواصل مع المسؤول.',
        );
      }
      if (e.code == 'failed-precondition') {
        throw const JobException(
          'job_backend_sync_in_progress',
          'Backend update is still syncing. Please retry in a minute.',
          'بیک اینڈ اپڈیٹ ابھی سنک ہو رہی ہے۔ ایک منٹ بعد دوبارہ کوشش کریں۔',
          'تحديث الخادم ما زال قيد المزامنة. حاول مرة أخرى بعد دقيقة.',
        );
      }
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('importJobs unknown error: $e');
      throw JobException.saveFailed();
    }
  }

  /// Soft-archives a job (sets isDeleted=true, deletedAt=now).
  /// NOTE: Archiving a shared-install job does NOT roll back aggregate consumed*
  /// counters — counter rollback requires a cross-collection transaction that
  /// exceeds the free-tier read budget. If discrepancy is detected, admin must
  /// flush + rebuild the aggregate.
  Future<void> archiveJob(String id, {DateTime? lockedBeforeDate}) async {
    if (id.trim().isEmpty) throw JobException.saveFailed();
    try {
      final docRef = _jobsRef.doc(id);
      final snap = await docRef.get();
      if (!snap.exists) throw JobException.saveFailed();
      final job = JobModel.fromFirestore(snap);
      await _periodLockGuard.ensureUnlockedDate(
        job.date ?? DateTime.now(),
        cachedLockedBefore: lockedBeforeDate,
      );
      await docRef.update({
        'isDeleted': true,
        'deletedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } on JobException {
      rethrow;
    } catch (e) {
      throw JobException.saveFailed();
    }
  }

  /// Restores a soft-archived job (clears isDeleted and deletedAt).
  /// Admin-only operation.
  Future<void> restoreJob(String id) async {
    if (id.trim().isEmpty) throw JobException.saveFailed();
    try {
      await _jobsRef.doc(id).update({'isDeleted': false, 'deletedAt': null});
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } catch (e) {
      throw JobException.saveFailed();
    }
  }

  /// Returns a solo approved+unpaid job to pending so the tech can edit it.
  /// Sets editRequestedAt to signal to admins that the tech requested a revision.
  /// Firestore rules enforce the solo/unpaid/approvalRequired constraints.
  Future<void> resubmitForApproval(String id) async {
    if (id.trim().isEmpty) throw JobException.saveFailed();
    try {
      await _periodLockGuard.ensureUnlockedDocument(_jobsRef.doc(id));
      await _jobsRef.doc(id).update({
        'status': JobStatus.pending.name,
        'approvedBy': null,
        'reviewedAt': null,
        'adminNote': '',
        'editRequestedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } on JobException {
      rethrow;
    } catch (e) {
      throw JobException.saveFailed();
    }
  }

  /// Permanently deletes a job document and decrements (or removes) its invoice claim.
  /// NOTE: Does NOT roll back shared_install_aggregates consumed* counters — that
  /// requires a cross-collection transaction exceeding the free-tier read budget.
  /// Notify admin to adjust aggregate totals if needed. Admin-only; enforced by rules.
  Future<void> hardDeleteJob(String id) async {
    if (id.trim().isEmpty) throw JobException.saveFailed();
    try {
      await firestore.runTransaction((tx) async {
        final docRef = _jobsRef.doc(id);
        final snap = await tx.get(docRef);
        if (!snap.exists) throw JobException.saveFailed();
        final job = JobModel.fromFirestore(snap);
        final normalizedInvoice = InvoiceUtils.normalize(job.invoiceNumber);
        final claimRef = _invoiceClaimsRef.doc(
          _invoiceClaimDocId(normalizedInvoice),
        );
        final claimSnap = await tx.get(claimRef);
        _releaseInvoiceClaimFromSnapshot(tx, claimRef, claimSnap);
        tx.delete(docRef);

        // When a shared install job is hard-deleted, also remove the aggregate
        // ONLY if this is the sole team member (no other contributors). If other
        // team members remain in teamMemberIds, preserve the aggregate so they
        // can still see and submit their share.
        //
        // NOTE: Aggregate consumed* counters are NOT rolled back — free-tier
        // constraint per shared-install system rules (no cross-collection
        // transaction rollback). Admin must flush + rebuild to reconcile if
        // a partial aggregate is left behind after multi-member deletion.
        if (job.isSharedInstall &&
            job.sharedInstallGroupKey.trim().isNotEmpty) {
          final aggregateRef = _sharedAggregatesRef.doc(
            _sharedAggregateDocId(job.sharedInstallGroupKey),
          );
          final aggregateSnap = await tx.get(aggregateRef);
          if (aggregateSnap.exists) {
            final aggData = aggregateSnap.data() ?? {};
            final teamIds = List<String>.from(
              aggData['teamMemberIds'] as List? ?? [],
            );
            // Only delete the aggregate when this is the only/sole team member.
            // For multi-member teams, preserve the aggregate for other techs.
            if (teamIds.length <= 1) {
              tx.delete(aggregateRef);
            }
          }
        }
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } on JobException {
      rethrow;
    } catch (e) {
      throw JobException.saveFailed();
    }
  }

  /// Transfers a job to a different technician. Admin-only.
  /// Allowed for any non-settlement-locked job (pending, approved, rejected
  /// are all fine; blocked only if settlement is confirmed or disputed_final).
  /// Records the original tech for audit trail and clears any pending
  /// transfer request.
  Future<void> transferJob({
    required String jobId,
    required String newTechId,
    required String newTechName,
    required String adminId,
  }) async {
    if (jobId.trim().isEmpty || newTechId.trim().isEmpty) {
      throw JobException.saveFailed();
    }
    try {
      final docRef = _jobsRef.doc(jobId);
      final snap = await docRef.get();
      if (!snap.exists) throw JobException.saveFailed();
      final job = JobModel.fromFirestore(snap);
      if (job.isSettlementLocked) {
        throw JobException.settlementLocked();
      }
      await docRef.update({
        'techId': newTechId,
        'techName': newTechName,
        'transferredFromTechId': job.techId,
        'transferredFromTechName': job.techName,
        'transferredAt': FieldValue.serverTimestamp(),
        'transferredByAdminId': adminId,
        // Clear any pending tech-initiated transfer request.
        'transferStatus': '',
        'transferTargetTechId': '',
        'transferTargetTechName': '',
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } on JobException {
      rethrow;
    }
  }

  /// Tech performs a direct (immediate) transfer of their own job when
  /// [techTransferRequiresApproval] is false — no pending state is created.
  /// Firestore rules enforce the caller is the current job owner and that the
  /// approval config permits direct transfers.
  Future<void> transferJobAsTech({
    required String jobId,
    required String newTechId,
    required String newTechName,
    required String techId,
  }) async {
    if (jobId.trim().isEmpty || newTechId.trim().isEmpty) {
      throw JobException.saveFailed();
    }
    try {
      final docRef = _jobsRef.doc(jobId);
      final snap = await docRef.get();
      if (!snap.exists) throw JobException.saveFailed();
      final job = JobModel.fromFirestore(snap);
      if (job.isSettlementLocked) {
        throw JobException.settlementLocked();
      }
      await docRef.update({
        'techId': newTechId,
        'techName': newTechName,
        'transferredFromTechId': job.techId,
        'transferredFromTechName': job.techName,
        'transferredAt': FieldValue.serverTimestamp(),
        'transferredByTechId': techId,
        'transferStatus': '',
        'transferTargetTechId': '',
        'transferTargetTechName': '',
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } on JobException {
      rethrow;
    }
  }

  /// Returns a real-time stream of jobs where a tech has requested a transfer
  /// and admin approval is pending.
  Stream<List<JobModel>> streamPendingTransferRequests() {
    return _jobsRef
        .where('transferStatus', isEqualTo: 'transfer_pending')
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => JobModel.fromFirestore(doc)).toList(),
        );
  }

  /// Tech-initiated transfer request — sets transferStatus to 'transfer_pending'.
  /// Only allowed when [approvalConfig.techTransferAllowed] is true.
  Future<void> requestJobTransfer({
    required String jobId,
    required String targetTechId,
    required String targetTechName,
  }) async {
    if (jobId.trim().isEmpty || targetTechId.trim().isEmpty) {
      throw JobException.saveFailed();
    }
    try {
      await _jobsRef.doc(jobId).update({
        'transferStatus': 'transfer_pending',
        'transferTargetTechId': targetTechId,
        'transferTargetTechName': targetTechName,
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    }
  }

  /// Tech cancels their own pending transfer request.
  Future<void> cancelJobTransferRequest(String jobId) async {
    try {
      await _jobsRef.doc(jobId).update({
        'transferStatus': '',
        'transferTargetTechId': '',
        'transferTargetTechName': '',
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    }
  }

  /// Admin approves a tech-initiated transfer request.
  Future<void> approveJobTransferRequest({
    required String jobId,
    required String adminId,
  }) async {
    try {
      await firestore.runTransaction((tx) async {
        final docRef = _jobsRef.doc(jobId);
        final snap = await tx.get(docRef);
        if (!snap.exists) throw JobException.saveFailed();
        final job = JobModel.fromFirestore(snap);
        if (job.transferStatus != 'transfer_pending') {
          throw JobException.saveFailed();
        }
        if (job.isSettlementLocked) throw JobException.settlementLocked();
        if (job.transferTargetTechId.isEmpty) throw JobException.saveFailed();
        tx.update(docRef, {
          'techId': job.transferTargetTechId,
          'techName': job.transferTargetTechName,
          'transferredFromTechId': job.techId,
          'transferredFromTechName': job.techName,
          'transferredAt': FieldValue.serverTimestamp(),
          'transferredByAdminId': adminId,
          'transferStatus': '',
          'transferTargetTechId': '',
          'transferTargetTechName': '',
        });
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } on JobException {
      rethrow;
    }
  }

  /// Admin rejects a tech-initiated transfer request.
  Future<void> rejectJobTransferRequest(String jobId) async {
    try {
      await firestore.runTransaction((tx) async {
        final docRef = _jobsRef.doc(jobId);
        final snap = await tx.get(docRef);
        if (!snap.exists) throw JobException.saveFailed();
        final job = JobModel.fromFirestore(snap);
        // Only clear if still pending — concurrent approval may have already acted
        if (job.transferStatus != 'transfer_pending') return;
        tx.update(docRef, {
          'transferStatus': '',
          'transferTargetTechId': '',
          'transferTargetTechName': '',
        });
      });
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } on JobException {
      rethrow;
    }
  }

  /// Admin: bulk-transfer multiple jobs to one technician in parallel.
  /// Jobs already locked (settlement in progress) are skipped silently.
  /// Returns the count of successfully transferred jobs.
  Future<int> bulkTransferJobs({
    required List<String> jobIds,
    required String newTechId,
    required String newTechName,
    required String adminId,
  }) async {
    if (jobIds.isEmpty) return 0;
    try {
      // BLK-001: run all transfers in parallel instead of serial loop.
      // Each transfer is independent — a failed job does not block others.
      final results = await Future.wait(
        jobIds.map(
          (id) => transferJob(
            jobId: id,
            newTechId: newTechId,
            newTechName: newTechName,
            adminId: adminId,
          ).then((_) => true).catchError((_) => false),
        ),
      );
      return results.where((ok) => ok).length;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    }
  }

  /// Tech: bulk-cancel multiple pending transfer requests in one batch.
  Future<void> bulkCancelTransferRequests(List<String> jobIds) async {
    if (jobIds.isEmpty) return;
    try {
      const chunkSize = 500;
      for (var i = 0; i < jobIds.length; i += chunkSize) {
        final chunk = jobIds.sublist(
          i,
          (i + chunkSize).clamp(0, jobIds.length),
        );
        final batch = firestore.batch();
        for (final id in chunk) {
          batch.update(_jobsRef.doc(id), {
            'transferStatus': '',
            'transferTargetTechId': '',
            'transferTargetTechName': '',
          });
        }
        await batch.commit();
      }
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    }
  }

  /// Tech: bulk-request transfer for multiple jobs to one target technician.
  Future<void> bulkRequestJobTransfers({
    required List<String> jobIds,
    required String targetTechId,
    required String targetTechName,
  }) async {
    if (jobIds.isEmpty) return;
    try {
      const chunkSize = 500;
      for (var i = 0; i < jobIds.length; i += chunkSize) {
        final chunk = jobIds.sublist(
          i,
          (i + chunkSize).clamp(0, jobIds.length),
        );
        final batch = firestore.batch();
        for (final id in chunk) {
          batch.update(_jobsRef.doc(id), {
            'transferStatus': 'transfer_pending',
            'transferTargetTechId': targetTechId,
            'transferTargetTechName': targetTechName,
          });
        }
        await batch.commit();
      }
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    }
  }

  /// Tech: bulk direct-transfer jobs in parallel (when techTransferRequiresApproval==false).
  Future<int> bulkTransferJobsAsTech({
    required List<String> jobIds,
    required String newTechId,
    required String newTechName,
    required String techId,
  }) async {
    if (jobIds.isEmpty) return 0;
    try {
      // BLK-005: parallel transfers instead of serial loop.
      final results = await Future.wait(
        jobIds.map(
          (id) => transferJobAsTech(
            jobId: id,
            newTechId: newTechId,
            newTechName: newTechName,
            techId: techId,
          ).then((_) => true).catchError((_) => false),
        ),
      );
      return results.where((ok) => ok).length;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    }
  }

  /// Fetches shared install aggregates that are stale (older than [threshold])
  /// and not yet fully consumed. These represent shared installs where not all
  /// team members contributed within the expected time window.
  Future<List<SharedInstallAggregate>> fetchStaleSharedAggregates({
    Duration threshold = const Duration(
      days: AppConstants.staleAggregateThresholdDays,
    ),
  }) async {
    final cutoff = DateTime.now().subtract(threshold);
    final snap = await _sharedAggregatesRef
        .where('createdAt', isLessThan: Timestamp.fromDate(cutoff))
        .orderBy('createdAt', descending: true)
        .limit(100)
        .get();

    return snap.docs
        .map(SharedInstallAggregate.fromFirestore)
        .where((agg) => !agg.isFullyConsumed)
        .toList();
  }

  /// Archives a stale shared install aggregate and all associated jobs.
  /// Sets `isDeleted: true` on the aggregate (soft-delete). Associated jobs
  /// are also soft-deleted. This does NOT roll back consumed counters —
  /// if aggregate discrepancy is detected, admin must flush + rebuild.
  Future<void> archiveStaleSharedInstall(String groupKey) async {
    try {
      final aggregateRef = _sharedAggregatesRef.doc(
        _sharedAggregateDocId(groupKey),
      );

      // Step 1: Query associated jobs BEFORE the transaction so we have their
      // references ready. The batch is executed after the transaction, so the
      // worst-case race is that a very-late new job is missed from the
      // soft-delete sweep — but the aggregate itself is atomically guarded.
      final jobsSnap = await _jobsRef
          .where('sharedInstallGroupKey', isEqualTo: groupKey)
          .get();

      // Step 2: Use a transaction to guard the aggregate write — read the doc
      // first so Firestore rejects the commit if it was concurrently modified
      // (e.g., double-archive by another admin session).
      bool aggregateExisted = false;
      await firestore.runTransaction((tx) async {
        final aggregateSnap = await tx.get(aggregateRef);
        if (!aggregateSnap.exists) return; // already deleted or never existed
        final data = aggregateSnap.data();
        if (data != null && data['isDeleted'] == true) return; // already gone
        aggregateExisted = true;
        tx.update(aggregateRef, {
          'isDeleted': true,
          'deletedAt': FieldValue.serverTimestamp(),
        });
      });

      if (!aggregateExisted) return;

      // Step 3: Soft-delete all associated job docs in a WriteBatch.
      // Free-tier note: archiving a shared install does NOT roll back
      // aggregate consumed* counters — cross-collection counter rollback
      // exceeds free-tier read budget. Admin verifies before cleanup.
      const batchSize = 499;
      final allJobRefs = jobsSnap.docs.map((d) => d.reference).toList();
      for (var i = 0; i < allJobRefs.length; i += batchSize) {
        final chunk = allJobRefs.skip(i).take(batchSize);
        final batch = firestore.batch();
        for (final ref in chunk) {
          batch.update(ref, {
            'isDeleted': true,
            'deletedAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
    } on FirebaseException catch (e) {
      debugPrint('archiveStaleSharedInstall error: ${e.code}');
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    }
  }

  /// One-shot fetch of a tech's jobs within a date range (inclusive).
  Future<List<JobModel>> fetchTechJobsForPeriod(
    String techId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      final snap = await _jobsRef
          .where('techId', isEqualTo: techId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
          .orderBy('date', descending: true)
          .get();
      return snap.docs
          .map((doc) => JobModel.fromFirestore(doc))
          .where((job) => !job.isDeleted)
          .toList();
    } on FirebaseException catch (e) {
      debugPrint('fetchTechJobsForPeriod error: ${e.code} — ${e.message}');
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('fetchTechJobsForPeriod unknown: $e');
      throw JobException.saveFailed();
    }
  }

  /// One-shot fetch of all jobs for a tech (newest first, limit 500).
  Future<List<JobModel>> fetchAllTechJobs(String techId) async {
    try {
      final snap = await _jobsRef
          .where('techId', isEqualTo: techId)
          .orderBy('submittedAt', descending: true)
          .limit(500)
          .get();
      return snap.docs
          .map((doc) => JobModel.fromFirestore(doc))
          .where((job) => !job.isDeleted)
          .toList();
    } on FirebaseException catch (e) {
      debugPrint('fetchAllTechJobs error: ${e.code} — ${e.message}');
      if (e.code == 'permission-denied') throw JobException.permissionDenied();
      throw JobException.saveFailed();
    } catch (e) {
      debugPrint('fetchAllTechJobs unknown: $e');
      throw JobException.saveFailed();
    }
  }
}
