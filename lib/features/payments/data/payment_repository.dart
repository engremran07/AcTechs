import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/data/owner_paths.dart';
import '../../../core/models/models.dart';
import '../../auth/providers/auth_providers.dart';
import '../../jobs/data/invoice_claim_service.dart';
import 'payout_state.dart';
import 'receipt_matcher.dart';

class MonthPaymentSummary {
  const MonthPaymentSummary({
    this.paidCount = 0,
    this.unpaidCount = 0,
    this.paidUnits = 0,
    this.unpaidUnits = 0,
  });
  static const empty = MonthPaymentSummary();
  final int paidCount, unpaidCount, paidUnits, unpaidUnits;
  int get totalCount => paidCount + unpaidCount;
  int get totalUnits => paidUnits + unpaidUnits;
  @override
  bool operator ==(Object other) =>
      other is MonthPaymentSummary &&
      other.paidCount == paidCount &&
      other.unpaidCount == unpaidCount &&
      other.paidUnits == paidUnits &&
      other.unpaidUnits == unpaidUnits;
  @override
  int get hashCode =>
      Object.hash(paidCount, unpaidCount, paidUnits, unpaidUnits);
}

class MonthPaymentKey {
  const MonthPaymentKey({
    required this.month,
    this.technicianId,
    this.companyId,
  });
  final DateTime month;
  final String? technicianId, companyId;
  @override
  bool operator ==(Object other) =>
      other is MonthPaymentKey &&
      other.month.year == month.year &&
      other.month.month == month.month &&
      other.technicianId == technicianId &&
      other.companyId == companyId;
  @override
  int get hashCode =>
      Object.hash(month.year, month.month, technicianId, companyId);
}

class PaymentJobPage {
  const PaymentJobPage(this.jobs, this.cursor, this.mayHaveMore);
  final List<JobModel> jobs;
  final DocumentSnapshot<Map<String, dynamic>>? cursor;
  final bool mayHaveMore;
}

class PayoutHistoryPage {
  const PayoutHistoryPage(this.records, this.cursor, this.mayHaveMore);
  static const empty = PayoutHistoryPage([], null, false);
  final List<TechnicianPayoutHistory> records;
  final DocumentSnapshot<Map<String, dynamic>>? cursor;
  final bool mayHaveMore;
}

/// One-shot reads and explicit, small transactional writes; no listeners.
class PaymentRepository {
  const PaymentRepository(this.paths);
  final OwnerPaths paths;
  static const pageSize = 10;
  // Cold company page (10) + browse jobs (10) + claim/job lookup (10) +
  // claim/job confirmation (10) reaches the 40-read target for one action.
  static const maxConfirmJobs = 5;
  static const maxWorkbookRows = 2000;
  static const receiptLookupBatchSize = 5;

  /// Resolve only this explicit workbook batch, independently of browse pages
  /// and job dates. The full workbook is inspected locally for duplicates,
  /// including duplicates on later batches; it is never silently truncated.
  Future<List<ReceiptMatch>> fetchReceiptMatches(
    String companyId,
    List<String> invoices, {
    int offset = 0,
  }) async {
    if (companyId.isEmpty ||
        invoices.isEmpty ||
        invoices.length > maxWorkbookRows ||
        offset < 0 ||
        offset >= invoices.length ||
        offset % receiptLookupBatchSize != 0) {
      throw JobException.loadFailed();
    }
    final counts = <String, int>{};
    for (final invoice in invoices) {
      final key = ReceiptMatcher.key(companyId, invoice);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final rows = invoices.skip(offset).take(receiptLookupBatchSize).toList();
    final keys = {
      for (final invoice in rows)
        if (ReceiptMatcher.key(companyId, invoice).isNotEmpty &&
            counts[ReceiptMatcher.key(companyId, invoice)] == 1)
          ReceiptMatcher.key(companyId, invoice),
    };
    try {
      final claims = <String, Map<String, dynamic>>{};
      if (keys.isNotEmpty) {
        final snap = await paths.invoiceClaims
            .where(FieldPath.documentId, whereIn: keys.toList())
            .limit(receiptLookupBatchSize)
            .get();
        for (final doc in snap.docs) {
          claims[doc.id] = doc.data();
        }
      }
      final jobIds = <String>{};
      final invalidClaims = <String>{};
      final claimsByJob = <String, List<String>>{};
      for (final entry in claims.entries) {
        final id = entry.value['jobId'];
        final claimInvoice = entry.value['invoiceNumber'];
        if (entry.value['companyId'] != companyId ||
            id is! String ||
            id.isEmpty ||
            id.contains('/') ||
            (claimInvoice != null &&
                (claimInvoice is! String ||
                    ReceiptMatcher.key(companyId, claimInvoice) !=
                        entry.key))) {
          invalidClaims.add(entry.key);
          continue;
        }
        jobIds.add(id);
        claimsByJob.putIfAbsent(id, () => []).add(entry.key);
      }
      // Multiple distinct invoice claims pointing at one job are inconsistent.
      for (final aliases in claimsByJob.values) {
        if (aliases.length > 1) invalidClaims.addAll(aliases);
      }
      final jobs = <String, JobModel>{};
      if (jobIds.isNotEmpty) {
        final snap = await paths.jobs
            .where(FieldPath.documentId, whereIn: jobIds.toList())
            .limit(receiptLookupBatchSize)
            .get();
        for (final doc in snap.docs) {
          jobs[doc.id] = JobModel.fromFirestore(doc);
        }
      }
      return [
        for (final invoice in rows)
          _receiptReferenceMatch(
            companyId,
            invoice,
            counts,
            claims,
            invalidClaims,
            jobs,
          ),
      ];
    } on FirebaseException {
      throw JobException.loadFailed();
    }
  }

  ReceiptMatch _receiptReferenceMatch(
    String companyId,
    String invoice,
    Map<String, int> counts,
    Map<String, Map<String, dynamic>> claims,
    Set<String> invalidClaims,
    Map<String, JobModel> jobs,
  ) {
    final key = ReceiptMatcher.key(companyId, invoice);
    if (counts[key]! > 1) {
      return ReceiptMatch(invoice, ReceiptMatchStatus.duplicate);
    }
    if (invalidClaims.contains(key)) {
      return ReceiptMatch(invoice, ReceiptMatchStatus.ambiguous);
    }
    final job = jobs[claims[key]?['jobId']];
    if (job == null || job.isDeleted) {
      return ReceiptMatch(invoice, ReceiptMatchStatus.unmatched);
    }
    if (job.companyId != companyId ||
        ReceiptMatcher.key(companyId, job.invoiceNumber) != key) {
      return ReceiptMatch(invoice, ReceiptMatchStatus.ambiguous);
    }
    return ReceiptMatcher.preview(companyId, [invoice], [job]).single;
  }

  Future<List<CompanyModel>> fetchCompanies({String? afterId}) async {
    try {
      Query<Map<String, dynamic>> query = paths.companies.orderBy(
        FieldPath.documentId,
      );
      if (afterId != null) query = query.startAfter([afterId]);
      query = query.limit(pageSize);
      final cache = await query.get(const GetOptions(source: Source.cache));
      final snap = cache.docs.isNotEmpty ? cache : await query.get();
      return snap.docs.map(CompanyModel.fromFirestore).toList();
    } on FirebaseException {
      throw JobException.loadFailed();
    }
  }

  Future<PaymentJobPage> fetchPage(
    DateTime month, {
    String? companyId,
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) async {
    try {
      Query<Map<String, dynamic>> query = paths.jobs;
      if (companyId != null && companyId.isNotEmpty) {
        query = query.where('companyId', isEqualTo: companyId);
      }
      query = query
          .where(
            'date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(
              DateTime(month.year, month.month),
            ),
          )
          .where(
            'date',
            isLessThan: Timestamp.fromDate(
              DateTime(month.year, month.month + 1),
            ),
          )
          .orderBy('date');
      if (after != null) query = query.startAfterDocument(after);
      final snap = await query.limit(pageSize).get();
      return PaymentJobPage(
        snap.docs
            .map(JobModel.fromFirestore)
            .where((j) => !j.isDeleted)
            .toList(),
        snap.docs.isEmpty ? null : snap.docs.last,
        snap.docs.length == pageSize,
      );
    } on FirebaseException {
      throw JobException.loadFailed();
    }
  }

  Future<PayoutHistoryPage> fetchPayoutHistory(
    String jobId, {
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) async {
    if (jobId.isEmpty || jobId.contains('/')) {
      throw JobException.loadFailed();
    }
    try {
      Query<Map<String, dynamic>> query = paths.technicianPayoutHistory.where(
        'jobId',
        isEqualTo: jobId,
      );
      if (after != null) query = query.startAfterDocument(after);
      final snap = await query.limit(AppConstants.payoutHistoryPageSize).get();
      return PayoutHistoryPage(
        snap.docs.map(TechnicianPayoutHistory.fromFirestore).toList(),
        snap.docs.isEmpty ? null : snap.docs.last,
        snap.docs.length == AppConstants.payoutHistoryPageSize,
      );
    } on FirebaseException {
      throw JobException.loadFailed();
    }
  }

  Future<void> setTechnicianPaid(
    String jobId,
    String technicianId, {
    required bool paid,
  }) async {
    if (jobId.isEmpty || jobId.contains('/') || technicianId.isEmpty) {
      throw JobException.saveFailed();
    }
    try {
      final ref = paths.jobs.doc(jobId);
      await paths.firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw JobException.notFound();
        final job = JobModel.fromFirestore(snap);
        if (job.isDeleted ||
            !job.assignedTechnicianIds.contains(technicianId)) {
          throw JobException.saveFailed();
        }
        final now = DateTime.now();
        final records = job.materializedActivePayouts(now);
        final active = {
          for (final id in job.assignedTechnicianIds)
            if (job.technicianIsPaid(id)) id,
        };
        if (paid == active.contains(technicianId)) return;
        if (paid && job.companyReceivedAt == null) {
          throw JobException.saveFailed();
        }
        if (paid) {
          // Explicitly manual, after a separately recorded company receipt.
          records[technicianId] = Timestamp.fromDate(now);
          active.add(technicianId);
        } else {
          // Keep the historical timestamp even when undoing active paid state.
          active.remove(technicianId);
        }
        if (records.length > job.assignedTechnicianIds.length ||
            records.length > 10) {
          throw JobException.saveFailed();
        }
        tx.update(ref, {
          ...payoutFields(
            job,
            job,
            now,
            activePayouts: records,
            paidIds: active,
          ),
          'updatedAt': Timestamp.fromDate(now),
        });
      });
    } on FirebaseException {
      throw JobException.saveFailed();
    }
  }

  /// Confirms a preview atomically. Re-read all jobs before any writes so stale
  /// previews (company/invoice/installation changed) cannot mark another job.
  Future<int> confirmReceipts(
    String companyId,
    Map<String, String> expectedInvoices, {
    required String reference,
  }) async {
    if (companyId.isEmpty ||
        expectedInvoices.isEmpty ||
        expectedInvoices.length > maxConfirmJobs ||
        reference.length > 200 ||
        expectedInvoices.entries.any(
          (e) =>
              e.key.isEmpty ||
              e.key.contains('/') ||
              InvoiceClaimService.claimId(companyId, e.value).isEmpty,
        )) {
      throw JobException.saveFailed();
    }
    try {
      return await paths.firestore.runTransaction((tx) async {
        final docs = <DocumentSnapshot<Map<String, dynamic>>>[];
        for (final id in expectedInvoices.keys) {
          docs.add(await tx.get(paths.jobs.doc(id)));
        }
        // The owner-scoped claim is the authority across pages and months.
        // Never reconcile an unclaimed legacy duplicate on a partial page.
        for (final entry in expectedInvoices.entries) {
          final claim = await tx.get(
            paths.invoiceClaims.doc(
              InvoiceClaimService.claimId(companyId, entry.value),
            ),
          );
          if (!claim.exists ||
              claim.data()!['jobId'] != entry.key ||
              claim.data()!['companyId'] != companyId) {
            throw JobException.saveFailed();
          }
        }
        for (final doc in docs) {
          if (!doc.exists) throw JobException.notFound();
          final job = JobModel.fromFirestore(doc);
          if (job.isDeleted ||
              job.companyId != companyId ||
              job.invoiceNumber != expectedInvoices[doc.id] ||
              !job.isCompleted ||
              job.jobType != JobType.installation) {
            throw JobException.saveFailed();
          }
        }
        var updated = 0;
        for (final doc in docs) {
          if (doc.data()!['companyReceivedAt'] != null) continue;
          tx.update(doc.reference, {
            'companyReceivedAt': FieldValue.serverTimestamp(),
            'companyReceiptReference': reference,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          updated++;
        }
        return updated;
      });
    } on FirebaseException {
      throw JobException.saveFailed();
    }
  }

  /// Compatibility for old solo-job callers. Shared payouts must identify the
  /// technician explicitly; this API will never pay all shares implicitly.
  Future<int> setJobsPaid(List<String> jobIds, {required bool paid}) async {
    final ids = jobIds.where((id) => id.isNotEmpty).toSet();
    if (ids.isEmpty) return 0;
    if (ids.length != 1 || ids.single.contains('/')) {
      throw JobException.saveFailed();
    }
    try {
      final snap = await paths.jobs.doc(ids.single).get();
      if (!snap.exists) throw JobException.notFound();
      final job = JobModel.fromFirestore(snap);
      if (job.assignedTechnicianIds.length != 1) {
        throw JobException.saveFailed();
      }
      final id = job.assignedTechnicianIds.single;
      final changed = job.technicianIsPaid(id) != paid;
      await setTechnicianPaid(job.id, id, paid: paid);
      return changed ? 1 : 0;
    } on FirebaseException {
      throw JobException.saveFailed();
    }
  }

  /// Retained to fail old bulk callers safely instead of implicitly paying
  /// technicians. The Company Payments UI has no month-wide payout action.
  @Deprecated('Use setTechnicianPaid for an explicitly selected technician')
  Future<int> markMonthPaid(
    DateTime month, {
    String? technicianId,
    String? companyId,
    required bool paid,
  }) async => throw JobException.saveFailed();

  Future<MonthPaymentSummary> monthSummary(
    DateTime month, {
    String? technicianId,
    String? companyId,
  }) async {
    final page = await fetchPage(month, companyId: companyId);
    // Never present a truncated tally as a complete month.
    if (page.mayHaveMore) throw JobException.loadFailed();
    var paidCount = 0, unpaidCount = 0, paidUnits = 0, unpaidUnits = 0;
    for (final job in page.jobs) {
      if (!job.isCompleted && !job.isPartial) continue;
      if (technicianId != null &&
          !job.assignedTechnicianIds.contains(technicianId)) {
        continue;
      }
      final paid = technicianId == null
          ? job.isPaid
          : job.technicianIsPaid(technicianId);
      if (paid) {
        paidCount++;
        paidUnits += job.totalUnits;
      } else {
        unpaidCount++;
        unpaidUnits += job.totalUnits;
      }
    }
    return MonthPaymentSummary(
      paidCount: paidCount,
      unpaidCount: unpaidCount,
      paidUnits: paidUnits,
      unpaidUnits: unpaidUnits,
    );
  }
}

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => PaymentRepository(ref.watch(ownerPathsProvider)),
);
