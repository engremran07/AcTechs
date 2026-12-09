import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/models/model_json.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/jobs/data/invoice_claim_service.dart';
import 'package:ac_techs/features/payments/data/payout_state.dart';

final jobRepositoryProvider = Provider<JobRepository>(
  (ref) => JobRepository(ref.watch(ownerPathsProvider)),
);

/// Job writes for the signed-in owner. Every mutation that touches the
/// invoice claim, the assignment log, or the daily-invoice queue is a single
/// Firestore transaction. Reads of lists live in `JobQueryRepository`.
class JobRepository {
  JobRepository(this.paths, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _claims = InvoiceClaimService(paths);

  /// Upper bound on [JobModel.technicianShares]; keep in sync with the
  /// `validShares` list cap in firestore.rules.
  static const int maxSharesPerJob = 10;

  final OwnerPaths paths;
  final DateTime Function() _clock;
  final InvoiceClaimService _claims;

  FirebaseFirestore get _db => paths.firestore;

  /// Creates [job], reserving its invoice claim and optionally converting the
  /// daily invoice [dailyInvoiceId], all in one transaction. Returns the new id.
  Future<String> createJob(
    JobModel job, {
    String? dailyInvoiceId,
    bool recordIntake = false,
  }) async {
    final normalized = _validated(job);
    final ref = paths.jobs.doc();
    final now = _clock();
    final dailyId = (dailyInvoiceId ?? '').trim();
    final newIntake = recordIntake && dailyId.isEmpty;
    final dailyRef = newIntake
        ? paths.dailyInvoices.doc()
        : dailyId.isEmpty
        ? null
        : paths.dailyInvoices.doc(dailyId);
    return _claimWrite(() async {
      await _db.runTransaction((tx) async {
        final claim = await _claims.prepareReserve(
          tx,
          jobId: ref.id,
          companyId: normalized.companyId,
          companyName: normalized.companyName,
          invoiceNumber: normalized.invoiceNumber,
          technicianId: normalized.technicianId,
        );
        if (dailyRef != null && !newIntake) {
          final daily = await tx.get(dailyRef);
          if (!daily.exists) throw JobException.notFound();
          if (DailyInvoiceModel.fromFirestore(daily).isConverted) {
            throw DailyInvoiceException.alreadyConverted();
          }
        }
        final snapshot = await _withTechnicianSnapshot(tx, normalized);

        claim.apply(tx);
        tx.set(ref, {
          ...snapshot
              .copyWith(
                id: '',
                sourceDailyInvoiceId: dailyRef == null
                    ? snapshot.sourceDailyInvoiceId
                    : dailyRef.id,
                technicianPayouts: const <String, dynamic>{},
                activeTechnicianPayouts: const <String, dynamic>{},
                paidTechnicianIds: const <String>[],
                assignmentLog: const <TechnicianAssignmentEntry>[],
                createdAt: now,
                updatedAt: now,
                isDeleted: false,
                deletedAt: null,
              )
              .toFirestore(),
          ...payoutFields(
            snapshot.copyWith(
              paymentStatus: JobPaymentStatus.unpaid,
              technicianPayouts: const <String, dynamic>{},
              activeTechnicianPayouts: const <String, dynamic>{},
              paidTechnicianIds: const <String>[],
            ),
            snapshot,
            now,
            activePayouts: const {},
            paidIds: const {},
          ),
          'companyReceivedAt': null,
          'companyReceiptReference': '',
        });
        if (dailyRef != null && newIntake) {
          tx.set(
            dailyRef,
            DailyInvoiceModel(
              companyId: snapshot.companyId,
              companyName: snapshot.companyName,
              invoiceNumber: snapshot.invoiceNumber,
              clientName: snapshot.clientName,
              clientContact: snapshot.clientContact,
              customerCity: snapshot.customerCity,
              customerArea: snapshot.customerArea,
              jobType: snapshot.jobType,
              source: snapshot.importMeta['source'] == 'import'
                  ? 'excel'
                  : 'manual',
              acUnits: snapshot.acUnits,
              unitsExpected: snapshot.totalUnits,
              date: snapshot.date ?? now,
              technicianId: snapshot.technicianId,
              technicianName: snapshot.technicianName,
              technicianPhone: snapshot.technicianPhone,
              status: DailyInvoiceStatus.converted,
              jobId: ref.id,
              note: snapshot.note,
              createdAt: now,
              updatedAt: now,
            ).toFirestore(),
          );
        } else if (dailyRef != null) {
          tx.update(dailyRef, {
            'status': DailyInvoiceStatus.converted.name,
            'jobId': ref.id,
            'updatedAt': Timestamp.fromDate(now),
          });
        }
      });
      return ref.id;
    });
  }

  /// Saves edits to an existing job. The claim moves in the same transaction
  /// when the invoice number or company changed. The assignment log, creation
  /// time and archive flags are preserved; a changed technician is logged.
  Future<void> updateJob(JobModel job) async {
    if (job.id.trim().isEmpty) throw JobException.notFound();
    final edited = _validated(job);
    final ref = paths.jobs.doc(job.id);
    final now = _clock();
    return _claimWrite(() async {
      await _db.runTransaction((tx) async {
        final current = await _requireJob(tx, ref);
        final techChanged = edited.technicianId != current.technicianId;
        final moved =
            !current.isDeleted &&
            InvoiceClaimService.claimId(
                  current.companyId,
                  current.invoiceNumber,
                ) !=
                InvoiceClaimService.claimId(
                  edited.companyId,
                  edited.invoiceNumber,
                );
        final release = moved
            ? await _claims.prepareRelease(
                tx,
                jobId: ref.id,
                companyId: current.companyId,
                invoiceNumber: current.invoiceNumber,
              )
            : ClaimOperation.none;
        final reserve = moved
            ? await _claims.prepareReserve(
                tx,
                jobId: ref.id,
                companyId: edited.companyId,
                companyName: edited.companyName,
                invoiceNumber: edited.invoiceNumber,
                technicianId: edited.technicianId,
              )
            : ClaimOperation.none;
        final snapshot = techChanged
            ? await _withTechnicianSnapshot(tx, edited)
            : edited;

        await _archiveDepartedPayouts(tx, current, snapshot, now);
        release.apply(tx);
        reserve.apply(tx);
        tx.set(ref, {
          ...snapshot
              .copyWith(
                id: '',
                assignmentLog: _assignmentLog(current, snapshot, now),
                createdAt: current.createdAt,
                updatedAt: now,
                isDeleted: current.isDeleted,
                deletedAt: current.deletedAt,
              )
              .toFirestore(),
          ...payoutFields(current, snapshot, now),
          'companyReceivedAt': current.companyReceivedAt == null
              ? null
              : Timestamp.fromDate(current.companyReceivedAt!),
          'companyReceiptReference': current.companyReceiptReference,
        });
        _syncIntake(
          tx,
          snapshot.copyWith(sourceDailyInvoiceId: current.sourceDailyInvoiceId),
          now,
        );
      });
    });
  }

  /// Moves the job to [to] (null unassigns), in any status. No-op when the
  /// technician is unchanged.
  Future<void> reassignTechnician({
    required String jobId,
    TechnicianProfile? to,
  }) {
    final ref = paths.jobs.doc(jobId);
    final now = _clock();
    return _write(() async {
      await _db.runTransaction((tx) async {
        final job = await _requireJob(tx, ref);
        if ((to?.id ?? '') == job.technicianId) return;
        if (to == null && job.technicianShares.isNotEmpty) {
          throw JobException.sharesMismatch();
        }
        final target = job.copyWith(
          technicianId: to?.id ?? '',
          technicianName: to?.displayName ?? '',
          technicianPhone: to?.primaryPhone ?? '',
          // A reassignment changes the lead share, not just its display snapshot.
          technicianShares: job.technicianShares.isEmpty
              ? job.technicianShares
              : [
                  for (final share in job.technicianShares)
                    if (share.technicianId != job.technicianId)
                      share
                    else if (to != null)
                      share.copyWith(
                        technicianId: to.id,
                        technicianName: to.displayName,
                        technicianPhone: to.primaryPhone,
                      ),
                ],
        );
        if (target.assignedTechnicianIds.length !=
                target.technicianShares.length &&
            target.technicianShares.isNotEmpty) {
          throw JobException.sharesMismatch();
        }
        await _archiveDepartedPayouts(tx, job, target, now);
        tx.update(ref, {
          ...payoutFields(job, target, now),
          'technicianShares': target.technicianShares
              .map((s) => s.toJson())
              .toList(),
          'technicianId': target.technicianId,
          'technicianName': target.technicianName,
          'technicianPhone': target.technicianPhone,
          'assignmentLog': _appendLog(
            job,
            target,
            now,
          ).map((entry) => entry.toJson()).toList(),
          'updatedAt': Timestamp.fromDate(now),
        });
        _syncIntake(tx, target, now);
      });
    });
  }

  /// Replaces the shared-work allotment with [shares]; an empty list returns
  /// the job to solo work by the assigned technician. Shares must add up, per
  /// AC type, to the units on the invoice, and at most [maxSharesPerJob]
  /// technicians can split one job (mirrors firestore.rules).
  Future<void> updateShares(String jobId, List<TechnicianShare> shares) {
    final ref = paths.jobs.doc(jobId);
    final now = _clock();
    return _write(() async {
      await _db.runTransaction((tx) async {
        final job = await _requireJob(tx, ref);
        if (shares.length > maxSharesPerJob) {
          throw JobException.sharesMismatch();
        }
        final lead = shares.isEmpty ? null : shares.first;
        final target = _validated(
          job.copyWith(
            technicianShares: shares,
            technicianId: lead?.technicianId ?? job.technicianId,
            technicianName: lead?.technicianName ?? job.technicianName,
            technicianPhone: lead?.technicianPhone ?? job.technicianPhone,
          ),
        );
        await _archiveDepartedPayouts(tx, job, target, now);
        tx.update(ref, {
          ...payoutFields(job, target, now),
          'technicianShares': shares.map((share) => share.toJson()).toList(),
          'technicianId': target.technicianId,
          'technicianName': target.technicianName,
          'technicianPhone': target.technicianPhone,
          'assignmentLog': _assignmentLog(
            job,
            target,
            now,
          ).map((entry) => entry.toJson()).toList(),
          'updatedAt': Timestamp.fromDate(now),
        });
        _syncIntake(tx, target, now);
      });
    });
  }

  /// Sets the lifecycle status. `completed` clears the pending units;
  /// `partial` requires [unitsPending] between 1 and the job's total units.
  Future<void> setStatus(
    String jobId,
    JobStatus status, {
    int? unitsPending,
    String? pendingReason,
  }) {
    final ref = paths.jobs.doc(jobId);
    final now = _clock();
    return _write(() async {
      await _db.runTransaction((tx) async {
        final job = await _requireJob(tx, ref);
        var pending = 0;
        if (status == JobStatus.partial) {
          pending = unitsPending ?? 0;
          final total = job.totalUnits;
          if (pending < 1 || pending > total) {
            throw JobException.noUnits();
          }
        }
        final keepsReason =
            status == JobStatus.postponed || status == JobStatus.cancelled;
        final reason = status == JobStatus.completed
            ? ''
            : pendingReason?.trim() ?? (keepsReason ? job.pendingReason : '');
        tx.update(ref, {
          'status': status.name,
          'unitsPending': pending,
          'pendingReason': reason,
          'updatedAt': Timestamp.fromDate(now),
        });
      });
    });
  }

  /// Appends a visit; at most [AppConstants.maxVisitsPerJob] per job.
  Future<void> addVisit(String jobId, JobVisit visit) {
    final ref = paths.jobs.doc(jobId);
    final now = _clock();
    return _write(() async {
      await _db.runTransaction((tx) async {
        final job = await _requireJob(tx, ref);
        if (job.visits.length >= AppConstants.maxVisitsPerJob) {
          throw JobException.tooManyVisits(max: AppConstants.maxVisitsPerJob);
        }
        final entry = visit.copyWith(
          at: visit.at ?? now,
          technicianId: visit.technicianId.isEmpty
              ? job.technicianId
              : visit.technicianId,
          technicianName: visit.technicianName.isEmpty
              ? job.technicianName
              : visit.technicianName,
        );
        tx.update(ref, {
          'visits': [...job.visits, entry].map((v) => v.toJson()).toList(),
          'updatedAt': Timestamp.fromDate(now),
        });
      });
    });
  }

  /// Soft-archives the job and releases its invoice claim.
  Future<void> archiveJob(String id) {
    final ref = paths.jobs.doc(id);
    final now = _clock();
    return _claimWrite(() async {
      await _db.runTransaction((tx) async {
        final job = await _requireJob(tx, ref);
        if (job.isDeleted) return;
        final release = await _claims.prepareRelease(
          tx,
          jobId: ref.id,
          companyId: job.companyId,
          invoiceNumber: job.invoiceNumber,
        );
        release.apply(tx);
        tx.update(ref, {
          'isDeleted': true,
          'deletedAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
        });
      });
    });
  }

  /// Un-archives the job and re-reserves its claim; throws
  /// [JobException.duplicateInvoice] when another live job took the invoice.
  Future<void> restoreJob(String id) {
    final ref = paths.jobs.doc(id);
    final now = _clock();
    return _claimWrite(() async {
      await _db.runTransaction((tx) async {
        final job = await _requireJob(tx, ref);
        if (!job.isDeleted) return;
        final reserve = await _claims.prepareReserve(
          tx,
          jobId: ref.id,
          companyId: job.companyId,
          companyName: job.companyName,
          invoiceNumber: job.invoiceNumber,
          technicianId: job.technicianId,
        );
        reserve.apply(tx);
        tx.update(ref, {
          'isDeleted': false,
          'deletedAt': null,
          'updatedAt': Timestamp.fromDate(now),
        });
      });
    });
  }

  /// Deletes the job document. Its claim is released only if the job was still
  /// live (archiving already released it), so it is never released twice.
  Future<void> deleteJobPermanently(String id) {
    final ref = paths.jobs.doc(id);
    return _claimWrite(() async {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) return;
        final job = JobModel.fromFirestore(snap);
        if (!job.isDeleted) {
          final release = await _claims.prepareRelease(
            tx,
            jobId: ref.id,
            companyId: job.companyId,
            invoiceNumber: job.invoiceNumber,
          );
          release.apply(tx);
        }
        tx.delete(ref);
        if (job.importMeta['source'] == 'import' &&
            job.sourceDailyInvoiceId.isNotEmpty) {
          tx.delete(paths.dailyInvoices.doc(job.sourceDailyInvoiceId));
        }
      });
      await _deletePayoutHistoryForJob(id);
    });
  }

  Future<void> _deletePayoutHistoryForJob(String jobId) async {
    while (true) {
      final page = await paths.technicianPayoutHistory
          .where('jobId', isEqualTo: jobId)
          .limit(AppConstants.maxBatchOperations)
          .get();
      if (page.docs.isEmpty) return;
      final batch = _db.batch();
      for (final doc in page.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  void _syncIntake(Transaction tx, JobModel job, DateTime now) {
    if (job.sourceDailyInvoiceId.isEmpty) return;
    tx.update(paths.dailyInvoices.doc(job.sourceDailyInvoiceId), {
      'companyId': job.companyId,
      'companyName': job.companyName,
      'invoiceNumber': job.invoiceNumber,
      'date': Timestamp.fromDate(job.date ?? now),
      'clientName': job.clientName,
      'clientContact': job.clientContact,
      'customerCity': job.customerCity,
      'customerArea': job.customerArea,
      'jobType': job.jobType.name,
      'acUnits': job.acUnits.map((unit) => unit.toJson()).toList(),
      'unitsExpected': job.totalUnits,
      'technicianId': job.technicianId,
      'technicianName': job.technicianName,
      'technicianPhone': job.technicianPhone,
      'note': job.note,
      'updatedAt': Timestamp.fromDate(now),
    });
  }

  Future<JobModel?> getJob(String id) async {
    if (id.trim().isEmpty) return null;
    try {
      final snap = await paths.jobs.doc(id).get();
      return snap.exists ? JobModel.fromFirestore(snap) : null;
    } on FirebaseException catch (e) {
      throw _mapFirebase(e, load: true);
    }
  }

  Stream<JobModel?> watchJob(String id) {
    if (id.trim().isEmpty) return Stream<JobModel?>.value(null);
    return paths.jobs
        .doc(id)
        .snapshots()
        .map((snap) => snap.exists ? JobModel.fromFirestore(snap) : null)
        .transform(
          StreamTransformer<JobModel?, JobModel?>.fromHandlers(
            handleError: (error, stack, sink) => sink.addError(
              error is FirebaseException
                  ? _mapFirebase(error, load: true)
                  : error,
              stack,
            ),
          ),
        );
  }

  /// Validates required fields and normalizes the invoice number.
  JobModel _validated(JobModel job) {
    final invoice = InvoiceUtils.normalize(job.invoiceNumber);
    if (invoice.isEmpty) throw JobException.noInvoice();
    if (job.jobType == JobType.installation && job.totalUnits <= 0) {
      throw JobException.noUnits();
    }
    if (job.jobType == JobType.maintenance && job.technicianShares.isNotEmpty) {
      throw JobException.sharesMismatch();
    }
    if (job.technicianShares.length > maxSharesPerJob) {
      throw JobException.sharesMismatch();
    }
    if (job.technicianShares.any((s) => s.technicianId.isEmpty) ||
        (job.technicianShares.isNotEmpty &&
            job.assignedTechnicianIds.length != job.technicianShares.length)) {
      throw JobException.sharesMismatch();
    }
    if (job.acUnits.any((unit) => unit.quantity < 0) ||
        job.technicianShares.any(
          (share) => share.units.any((unit) => unit.quantity < 0),
        )) {
      throw JobException.sharesMismatch();
    }
    if (!job.sharesMatchUnits) throw JobException.sharesMismatch();
    if (job.visits.length > AppConstants.maxVisitsPerJob) {
      throw JobException.tooManyVisits(max: AppConstants.maxVisitsPerJob);
    }
    final completed = job.status == JobStatus.completed;
    return job.copyWith(
      invoiceNumber: invoice,
      companyId: job.companyId.trim(),
      technicianName: job.technicianName.trim(),
      technicianPhone: job.technicianPhone.trim(),
      unitsPending: completed ? 0 : job.unitsPending,
      pendingReason: completed ? '' : job.pendingReason,
    );
  }

  /// Fills the technician name/phone snapshot from the roster when the caller
  /// supplied only an id.
  Future<JobModel> _withTechnicianSnapshot(Transaction tx, JobModel job) async {
    if (job.technicianId.isEmpty || job.technicianName.isNotEmpty) return job;
    final snap = await tx.get(paths.technicians.doc(job.technicianId));
    if (!snap.exists) return job;
    final tech = TechnicianProfile.fromFirestore(snap);
    return job.copyWith(
      technicianName: tech.displayName,
      technicianPhone: job.technicianPhone.isEmpty
          ? tech.primaryPhone
          : job.technicianPhone,
    );
  }

  Future<JobModel> _requireJob(
    Transaction tx,
    DocumentReference<Map<String, dynamic>> ref,
  ) async {
    final snap = await tx.get(ref);
    if (!snap.exists) throw JobException.notFound();
    return JobModel.fromFirestore(snap);
  }

  Future<void> _archiveDepartedPayouts(
    Transaction tx,
    JobModel current,
    JobModel target,
    DateTime now,
  ) async {
    final retainedIds = target.assignedTechnicianIds;
    final departed = current
        .materializedActivePayouts(now)
        .entries
        .where(
          (entry) =>
              !retainedIds.contains(entry.key) &&
              _payoutDate(entry.value) != null,
        )
        .toList();
    if (departed.isEmpty) return;

    final refs = [
      for (final entry in departed)
        paths.technicianPayoutHistoryDoc(current.id, entry.key),
    ];
    final existing = <DocumentSnapshot<Map<String, dynamic>>>[
      for (final ref in refs) await tx.get(ref),
    ];

    for (var index = 0; index < departed.length; index++) {
      final entry = departed[index];
      final currentPaidAt = _payoutDate(entry.value)!;
      final old = existing[index];
      final oldData = old.data();
      final oldPaidAt = _payoutDate(oldData?['paidAt']);
      final latestPaidAt = oldPaidAt != null && oldPaidAt.isAfter(currentPaidAt)
          ? oldPaidAt
          : currentPaidAt;
      final createdAt = _payoutDate(oldData?['createdAt']) ?? currentPaidAt;
      final record = TechnicianPayoutHistory(
        jobId: current.id,
        technicianId: entry.key,
        paidAt: latestPaidAt,
        createdAt: createdAt,
        updatedAt: now,
      );
      tx.set(refs[index], record.toFirestore());
    }
  }

  DateTime? _payoutDate(dynamic value) =>
      value is DateTime ? value : timestampFromJson(value);

  /// Existing log plus one entry from [from]'s technician to [to]'s, trimmed
  /// to the newest [AppConstants.maxAssignmentLogPerJob] entries.
  List<TechnicianAssignmentEntry> _appendLog(
    JobModel from,
    JobModel to,
    DateTime at,
  ) {
    final log = [
      ...from.assignmentLog,
      TechnicianAssignmentEntry(
        at: at,
        fromTechnicianId: from.technicianId,
        fromTechnicianName: from.technicianName,
        toTechnicianId: to.technicianId,
        toTechnicianName: to.technicianName,
      ),
    ];
    final excess = log.length - AppConstants.maxAssignmentLogPerJob;
    return excess > 0 ? log.sublist(excess) : log;
  }

  List<TechnicianAssignmentEntry> _assignmentLog(
    JobModel from,
    JobModel to,
    DateTime at,
  ) {
    final oldIds = from.assignedTechnicianIds;
    final newIds = to.assignedTechnicianIds;
    if (oldIds.length == newIds.length &&
        oldIds.containsAll(newIds) &&
        from.technicianId == to.technicianId) {
      return from.assignmentLog;
    }
    final log = [
      ...from.assignmentLog,
      if (from.technicianId != to.technicianId)
        TechnicianAssignmentEntry(
          at: at,
          fromTechnicianId: from.technicianId,
          fromTechnicianName: from.technicianName,
          toTechnicianId: to.technicianId,
          toTechnicianName: to.technicianName,
        ),
      for (final id in oldIds.difference(newIds))
        if (id != from.technicianId || from.technicianId == to.technicianId)
          TechnicianAssignmentEntry(
            at: at,
            fromTechnicianId: id,
            fromTechnicianName: _assignmentName(from, id),
          ),
      for (final id in newIds.difference(oldIds))
        if (id != to.technicianId || from.technicianId == to.technicianId)
          TechnicianAssignmentEntry(
            at: at,
            toTechnicianId: id,
            toTechnicianName: _assignmentName(to, id),
          ),
    ];
    final excess = log.length - AppConstants.maxAssignmentLogPerJob;
    return excess > 0 ? log.sublist(excess) : log;
  }

  String _assignmentName(JobModel job, String id) {
    for (final share in job.technicianShares) {
      if (share.technicianId == id) return share.technicianName;
    }
    return id == job.technicianId ? job.technicianName : '';
  }

  Future<T> _write<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on FirebaseException catch (e) {
      throw _mapFirebase(e);
    }
  }

  /// [_write] for mutations that read or write an invoice claim. The
  /// transaction makes the reservation exclusive; the per-owner in-process
  /// queue ([InvoiceClaimService.runExclusive]) is an extra guard on top.
  Future<T> _claimWrite<T>(Future<T> Function() body) =>
      _claims.runExclusive(() => _write(body));

  AppException _mapFirebase(FirebaseException e, {bool load = false}) {
    switch (e.code) {
      case 'permission-denied':
        return JobException.permissionDenied();
      case 'unavailable':
        return NetworkException.offline();
      default:
        return load ? JobException.loadFailed() : JobException.saveFailed();
    }
  }
}
