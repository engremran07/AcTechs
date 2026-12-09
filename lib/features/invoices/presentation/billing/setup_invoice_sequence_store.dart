import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_sequence.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';

/// Reads and edits the next document numbers on `settings/invoice_sequence`.
///
/// `InvoiceRepository.issue` advances the counters inside its own transaction;
/// this store only merges the four `*Next` fields and never touches `icv`,
/// `lastHash` or `year`. No shared repository API exists for this yet, so the
/// setup screen carries this private helper (SOLO_CONTRACT working rule 0.1).
abstract class InvoiceSequenceStore {
  Future<InvoiceSequence> load();

  Future<void> saveNextNumbers({
    required int invoiceNext,
    required int receiptNext,
    required int creditNext,
    required int debitNext,
  });
}

class _FirestoreInvoiceSequenceStore implements InvoiceSequenceStore {
  const _FirestoreInvoiceSequenceStore(this._doc);

  final DocumentReference<Map<String, dynamic>> _doc;

  @override
  Future<InvoiceSequence> load() async {
    try {
      final snap = await _doc.get();
      if (!snap.exists) return const InvoiceSequence();
      return InvoiceSequence.fromFirestore(snap);
    } on FirebaseException {
      throw InvoiceException.loadFailed();
    }
  }

  @override
  Future<void> saveNextNumbers({
    required int invoiceNext,
    required int receiptNext,
    required int creditNext,
    required int debitNext,
  }) async {
    if (invoiceNext < 1 || receiptNext < 1 || creditNext < 1 || debitNext < 1) {
      throw InvoiceException.saveFailed();
    }
    try {
      await _doc.firestore.runTransaction((tx) async {
        final snapshot = await tx.get(_doc);
        final current = snapshot.exists
            ? InvoiceSequence.fromFirestore(snapshot)
            : const InvoiceSequence();
        // Never rewind a counter (including when an invoice was issued while
        // the setup form was open). Preserve the hash chain and unknown fields.
        if (invoiceNext < current.invoiceNext ||
            receiptNext < current.receiptNext ||
            creditNext < current.creditNext ||
            debitNext < current.debitNext) {
          throw InvoiceException.saveFailed();
        }
        final counters = <String, dynamic>{
          'invoiceNext': invoiceNext,
          'receiptNext': receiptNext,
          'creditNext': creditNext,
          'debitNext': debitNext,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        // Patch existing documents explicitly: legal chain fields are not
        // part of this write. A missing sequence has no chain to preserve.
        if (snapshot.exists) {
          tx.update(_doc, counters);
        } else {
          tx.set(_doc, counters);
        }
      });
    } on FirebaseException {
      throw InvoiceException.saveFailed();
    }
  }
}

final invoiceSequenceStoreProvider = Provider<InvoiceSequenceStore>((ref) {
  return _FirestoreInvoiceSequenceStore(
    ref.watch(ownerPathsProvider).invoiceSequenceDoc,
  );
});

/// Current counters; all-defaults when signed out or not created yet.
final invoiceSequenceProvider = FutureProvider.autoDispose<InvoiceSequence>((
  ref,
) async {
  if (ref.watch(ownerUidProvider) == null) return const InvoiceSequence();
  return ref.watch(invoiceSequenceStoreProvider).load();
});
