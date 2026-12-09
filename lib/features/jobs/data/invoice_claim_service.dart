import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';

/// A claim mutation whose reads are already done; [apply] only queues writes,
/// so several operations can be prepared first and applied afterwards (a
/// Firestore transaction must finish every read before its first write).
class ClaimOperation {
  const ClaimOperation._(this._apply);

  static const ClaimOperation none = ClaimOperation._(null);

  final void Function(Transaction tx)? _apply;

  void apply(Transaction tx) => _apply?.call(tx);
}

/// Owner-scoped invoice duplicate guard.
///
/// A claim `invoice_claims/{companyId-normalized}` is exclusive: it records the
/// single live job that owns an invoice number for a company. Normalization is
/// delegated to the frozen [InvoiceUtils].
class InvoiceClaimService {
  const InvoiceClaimService(this.paths);

  final OwnerPaths paths;

  static const String reuseMode = 'solo';
  static const String noCompanyToken = 'no-company';

  /// Tail of each owner's claim-write queue, per Firestore instance.
  static final Expando<Map<String, Future<void>>> _queues =
      Expando<Map<String, Future<void>>>('invoiceClaimQueues');

  /// Runs [body] after every earlier claim-touching write of this owner, in
  /// this process, has settled (FIFO). Errors from [body] propagate unchanged.
  ///
  /// Exclusivity itself comes from the transaction: [prepareReserve] reads the
  /// claim inside it, so a concurrent commit forces a retry that then sees the
  /// claim and throws [JobException.duplicateInvoice]. This queue is only an
  /// extra in-process guard: it avoids contention retries on one device and
  /// keeps the guarantee where transactions do not serialize
  /// (fake_cloud_firestore). It changes the order of concurrent calls, never
  /// their outcome. Do not nest: a body that awaits another [runExclusive] of
  /// the same owner would wait on itself.
  Future<T> runExclusive<T>(Future<T> Function() body) {
    final queues = _queues[paths.firestore] ??= <String, Future<void>>{};
    final key = paths.uid;
    final previous = queues[key] ?? Future<void>.value();
    final done = Completer<void>();
    final tail = done.future;
    queues[key] = tail;
    return previous.then<T>((_) async {
      try {
        return await body();
      } finally {
        done.complete();
        if (identical(queues[key], tail)) queues.remove(key);
      }
    });
  }

  /// `companyId-normalized` claim document id; '' when the invoice is blank.
  /// Characters Firestore forbids in ids (`/`) are percent-escaped so that
  /// distinct invoices never collide.
  static String claimId(String companyId, String invoiceNumber) {
    final invoice = InvoiceUtils.normalize(invoiceNumber).toLowerCase();
    if (invoice.isEmpty) return '';
    final company = companyId.trim().toLowerCase();
    final token = company.isEmpty ? noCompanyToken : company;
    return '$token-$invoice'.replaceAll('%', '%25').replaceAll('/', '%2F');
  }

  DocumentReference<Map<String, dynamic>> claimRef(
    String companyId,
    String invoiceNumber,
  ) => paths.invoiceClaims.doc(claimId(companyId, invoiceNumber));

  /// Non-transactional single read, for reconciliation screens.
  Future<InvoiceClaimModel?> fetchClaim(
    String companyId,
    String invoiceNumber,
  ) async {
    final id = claimId(companyId, invoiceNumber);
    if (id.isEmpty) return null;
    final snap = await paths.invoiceClaims.doc(id).get();
    return snap.exists ? InvoiceClaimModel.fromFirestore(snap) : null;
  }

  /// Reads the claim and validates that [jobId] may take it. A claim whose job
  /// is gone or archived is stale and is taken over; any other live claim
  /// throws [JobException.duplicateInvoice].
  Future<ClaimOperation> prepareReserve(
    Transaction tx, {
    required String jobId,
    required String companyId,
    required String companyName,
    required String invoiceNumber,
    String technicianId = '',
  }) async {
    final id = claimId(companyId, invoiceNumber);
    if (id.isEmpty) throw JobException.noInvoice();
    final ref = paths.invoiceClaims.doc(id);
    final snap = await tx.get(ref);
    final existing = snap.exists
        ? (snap.data() ?? const <String, dynamic>{})
        : const <String, dynamic>{};

    if (snap.exists) {
      final holder = (existing['jobId'] ?? '').toString().trim();
      if (holder == jobId) {
        return ClaimOperation._((t) {
          t.update(ref, {
            'companyName': companyName,
            'technicianId': technicianId,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        });
      }
      if (holder.isEmpty || await _isLive(tx, holder)) {
        throw JobException.duplicateInvoice();
      }
    }

    // Taking over a stale claim is an *update* under firestore.rules, which
    // keeps `createdAt`, `invoiceNumber` and `companyId` immutable (the id is
    // case-insensitive, so the stored spellings may differ from this call).
    final normalized = InvoiceUtils.normalize(invoiceNumber);
    final createdAt = existing['createdAt'];
    return ClaimOperation._((t) {
      final data = <String, dynamic>{
        'invoiceNumber': _storedOr(existing['invoiceNumber'], normalized),
        'companyId': _storedOr(existing['companyId'], companyId.trim()),
        'companyName': companyName,
        'reuseMode': reuseMode,
        'activeJobCount': 1,
        'jobId': jobId,
        'technicianId': technicianId,
        'createdBy': paths.uid,
        'createdAt': createdAt is Timestamp
            ? createdAt
            : FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      t.set(ref, data);
    });
  }

  static String _storedOr(Object? stored, String fallback) =>
      stored is String && stored.isNotEmpty ? stored : fallback;

  /// Reads the claim and, when it belongs to [jobId], queues its deletion.
  /// A claim owned by another job (or absent) is left untouched, which makes
  /// repeated releases harmless.
  Future<ClaimOperation> prepareRelease(
    Transaction tx, {
    required String jobId,
    required String companyId,
    required String invoiceNumber,
  }) async {
    final id = claimId(companyId, invoiceNumber);
    if (id.isEmpty) return ClaimOperation.none;
    final ref = paths.invoiceClaims.doc(id);
    final snap = await tx.get(ref);
    if (!snap.exists) return ClaimOperation.none;
    final holder = ((snap.data() ?? const {})['jobId'] ?? '').toString().trim();
    if (holder != jobId) return ClaimOperation.none;
    return ClaimOperation._((t) => t.delete(ref));
  }

  Future<bool> _isLive(Transaction tx, String jobId) async {
    final job = await tx.get(paths.jobs.doc(jobId));
    if (!job.exists) return false;
    return (job.data() ?? const {})['isDeleted'] != true;
  }
}
