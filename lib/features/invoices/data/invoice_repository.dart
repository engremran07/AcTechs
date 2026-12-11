import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/core/models/invoice_sequence.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/invoices/domain/invoice_math.dart';
import 'package:ac_techs/features/invoices/domain/invoice_numbering.dart';
import 'package:ac_techs/features/invoices/domain/invoice_totals.dart';
import 'package:ac_techs/features/invoices/domain/zatca_hash_chain.dart';
import 'package:ac_techs/features/invoices/domain/zatca_tlv.dart';
import 'package:ac_techs/features/invoices/domain/zatca_xml_builder.dart';

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return InvoiceRepository(ref.watch(ownerPathsProvider));
});

/// Payment methods accepted by [InvoiceRepository.recordPayment].
const List<String> invoicePaymentMethods = <String>[
  'cash',
  'bank',
  'card',
  'other',
];

/// Validation failures that have no dedicated [InvoiceException] factory.
class InvoiceRules {
  InvoiceRules._();

  static const InvoiceException jobRequired = InvoiceException(
    'invoice_job_required',
    'The selected job could not be found. Select another job or enter customer details manually.',
    'منتخب کردہ کام نہیں ملا۔ دوسرا کام منتخب کریں یا کسٹمر کی تفصیلات دستی طور پر درج کریں۔',
    'تعذر العثور على العمل المحدد. اختر عملاً آخر أو أدخل بيانات العميل يدوياً.',
  );

  static const InvoiceException customerNameRequired = InvoiceException(
    'invoice_customer_name_required',
    'Enter a customer name.',
    'کسٹمر کا نام درج کریں۔',
    'أدخل اسم العميل.',
  );

  static const InvoiceException customerRequired = InvoiceException(
    'invoice_customer_required',
    'A tax invoice needs the customer name and a valid customer VAT number.',
    'ٹیکس انوائس کے لیے گاہک کا نام اور درست ٹیکس نمبر ضروری ہے۔',
    'تتطلب الفاتورة الضريبية اسم العميل ورقمه الضريبي الصحيح.',
  );

  static const InvoiceException invalidPayment = InvoiceException(
    'invoice_invalid_payment',
    'The payment amount is invalid or exceeds the balance due.',
    'ادائیگی کی رقم درست نہیں یا بقایا رقم سے زیادہ ہے۔',
    'مبلغ الدفعة غير صالح أو يتجاوز الرصيد المستحق.',
  );

  static const InvoiceException invalidState = InvoiceException(
    'invoice_invalid_state',
    'This action is not available for the invoice in its current state.',
    'انوائس کی موجودہ حالت میں یہ عمل دستیاب نہیں۔',
    'هذا الإجراء غير متاح للفاتورة في حالتها الحالية.',
  );

  static const InvoiceException issuerRequired = InvoiceException(
    'invoice_issuer_required',
    'Select the roster technician who requested this invoice.',
    'اس انوائس کے لیے درخواست کرنے والے ٹیکنیشن کو منتخب کریں۔',
    'اختر الفني من القائمة الذي طلب هذه الفاتورة.',
  );

  static const InvoiceException invalidWriteOff = InvoiceException(
    'invoice_invalid_write_off',
    'Enter a valid amount received and a reason before writing off the balance.',
    'بقایا رقم معاف کرنے سے پہلے موصولہ درست رقم اور وجہ درج کریں۔',
    'أدخل مبلغاً صحيحاً مستلماً وسبباً قبل شطب الرصيد.',
  );

  static const InvoiceException referenceRequired = InvoiceException(
    'invoice_reference_required',
    'A credit or debit note must reference an issued invoice.',
    'کریڈٹ یا ڈیبٹ نوٹ کا جاری شدہ انوائس سے منسلک ہونا ضروری ہے۔',
    'يجب أن يشير الإشعار الدائن أو المدين إلى فاتورة صادرة.',
  );
}

/// Random RFC 4122 version-4 UUID.
String generateUuidV4([Random? random]) {
  final rng = random ?? Random.secure();
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// Invoices under `users/{uid}/invoices`. Drafts are freely editable; issuing
/// allocates the gap-free number and the ZATCA chain values in one
/// transaction, after which only cancellation and payments are allowed.
class InvoiceRepository {
  const InvoiceRepository(this.paths);

  final OwnerPaths paths;

  CollectionReference<Map<String, dynamic>> get _col => paths.invoices;

  /// New customer billing entry point. Generic saveDraft remains available for
  /// historical documents and legal adjustments; do not migrate issued data.
  Future<InvoiceModel> saveCustomerDraft(InvoiceModel draft) async {
    if (draft.customerName.trim().isEmpty) {
      throw InvoiceRules.customerNameRequired;
    }
    if (!const {
      InvoiceKind.taxInvoice,
      InvoiceKind.simplifiedInvoice,
      InvoiceKind.nonVatInvoice,
    }.contains(draft.kind)) {
      throw InvoiceRules.invalidState;
    }
    final jobId = draft.linkedJobId.trim();
    try {
      if (jobId.isNotEmpty) {
        final job = await paths.jobs.doc(jobId).get();
        final name = job.data()?['clientName'];
        if (!job.exists ||
            job.data()?['isDeleted'] == true ||
            name is! String ||
            name.trim().isEmpty) {
          throw InvoiceRules.jobRequired;
        }
      }
      return await saveDraft(
        draft.copyWith(
          linkedJobId: jobId,
          linkedCompanyInvoiceNumber: jobId.isEmpty
              ? ''
              : draft.linkedCompanyInvoiceNumber,
          language: 'ar',
        ),
      );
    } on FirebaseException {
      throw InvoiceException.saveFailed();
    }
  }

  /// Creates (empty or unknown id) or updates a draft and recomputes its
  /// totals. Never assigns a number; an issued or cancelled document is
  /// rejected with [InvoiceException.alreadyIssued]. A draft without an
  /// `issueDate` gets the current time (the rules require the field on every
  /// invoice document); [issue] replaces it with the real issue time.
  Future<InvoiceModel> saveDraft(InvoiceModel draft) async {
    if (draft.lines.length > AppConstants.maxInvoiceLines) {
      throw InvoiceException.saveFailed();
    }
    final now = DateTime.now();
    final ref = draft.id.isEmpty ? _col.doc() : _col.doc(draft.id);
    final vatMode = draft.kind == InvoiceKind.nonVatInvoice
        ? 'nonVat'
        : draft.vatMode;
    var cleaned = draft.copyWith(
      id: ref.id,
      number: '',
      status: InvoiceStatus.draft,
      issueDate: draft.issueDate ?? now,
      vatMode: vatMode,
      customerVat: NumeralNormalizer.toWesternDigits(draft.customerVat).trim(),
      customerName: draft.customerName.trim(),
      customerNameAr: draft.customerNameAr.trim(),
      amountPaid: 0,
      writtenOffAmount: 0,
      writtenOffAt: null,
      writeOffReason: '',
      uuid: '',
      icv: 0,
      previousHash: '',
      invoiceHash: '',
      qrBase64: '',
      zatcaStatus: ZatcaStatus.notApplicable,
      isDeleted: false,
      deletedAt: null,
    );
    cleaned = _withTotals(cleaned);
    try {
      return await paths.firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (snap.exists) {
          final existing = InvoiceModel.fromFirestore(snap);
          if (!existing.isDraft || existing.isDeleted) {
            throw InvoiceException.alreadyIssued();
          }
          final data = cleaned.toFirestore()
            ..remove('createdAt')
            ..['updatedAt'] = FieldValue.serverTimestamp();
          tx.update(ref, data);
          return cleaned.copyWith(
            createdAt: existing.createdAt,
            updatedAt: now,
          );
        }
        tx.set(ref, {
          ...cleaned.toFirestore(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return cleaned.copyWith(createdAt: now, updatedAt: now);
      });
    } on FirebaseException {
      throw InvoiceException.saveFailed();
    }
  }

  /// Issues a draft: validates, allocates the next number and, for VAT
  /// documents, the UUID/ICV/hash chain and QR, then writes the invoice and the
  /// advanced sequence atomically.
  Future<InvoiceModel> issue(String invoiceId, {DateTime? now}) async {
    final stamp = _wholeSeconds(now ?? DateTime.now());
    final ref = _col.doc(invoiceId);
    try {
      return await paths.firestore.runTransaction((tx) async {
        final invoiceSnap = await tx.get(ref);
        final sequenceSnap = await tx.get(paths.invoiceSequenceDoc);
        final profileSnap = await tx.get(paths.invoiceProfileDoc);
        if (!invoiceSnap.exists) throw InvoiceException.notFound();
        final draft = InvoiceModel.fromFirestore(invoiceSnap);
        if (draft.isDeleted) throw InvoiceException.notFound();
        if (!draft.isDraft) throw InvoiceException.alreadyIssued();

        var linkedNumber = draft.linkedCompanyInvoiceNumber;
        if (draft.linkedJobId.isNotEmpty) {
          final jobSnap = await tx.get(paths.jobs.doc(draft.linkedJobId));
          if (!jobSnap.exists) throw InvoiceException.notFound();
          if (jobSnap.data()?['isDeleted'] == true) {
            throw InvoiceRules.jobRequired;
          }
          final jobNumber = jobSnap.data()?['invoiceNumber'];
          if (jobNumber is String && jobNumber.isNotEmpty) {
            linkedNumber = jobNumber;
          }
        }

        var referenceNumber = '';
        if (draft.isCreditOrDebitNote && draft.referenceInvoiceId.isNotEmpty) {
          final refSnap = await tx.get(_col.doc(draft.referenceInvoiceId));
          if (!refSnap.exists) throw InvoiceRules.referenceRequired;
          referenceNumber = InvoiceModel.fromFirestore(refSnap).number;
        }

        final profile = profileSnap.exists
            ? InvoiceProfile.fromFirestore(profileSnap)
            : const InvoiceProfile();
        final sequence = sequenceSnap.exists
            ? InvoiceSequence.fromFirestore(sequenceSnap)
            : const InvoiceSequence();

        _validateForIssue(draft, profile);
        final totals = _totalsFor(draft);

        final allocation = InvoiceNumbering.nextSequence(
          sequence,
          draft.kind,
          prefix: _prefixFor(draft.kind, profile),
          year: stamp.year,
        );

        var issued = draft.copyWith(
          number: allocation.number,
          status: InvoiceStatus.issued,
          issueDate: stamp,
          supplyDate: draft.supplyDate ?? stamp,
          linkedCompanyInvoiceNumber: linkedNumber,
          subtotal: totals.subtotal,
          discountTotal: totals.discountTotal,
          taxableAmount: totals.taxableAmount,
          vatAmount: totals.vatAmount,
          total: totals.total,
          amountPaid: _isCustomerInvoiceKind(draft.kind)
              ? totals.total
              : draft.amountPaid,
          updatedAt: stamp,
        );
        var updatedSequence = allocation.updatedSequence;

        if (issued.isVat) {
          final icv = ZatcaHashChain.nextIcv(sequence.icv);
          final previousHash = ZatcaHashChain.previousHashFor(
            sequence.lastHash,
          );
          final qr = ZatcaTlv.buildQrBase64(
            sellerName: _sellerName(profile),
            vatNumber: profile.vatNumber,
            timestampUtc: stamp.toUtc(),
            total: totals.total,
            vatAmount: totals.vatAmount,
          );
          issued = issued.copyWith(
            uuid: generateUuidV4(),
            icv: icv,
            previousHash: previousHash,
            qrBase64: qr,
            zatcaStatus: ZatcaStatus.ready,
          );
          final xml = _buildXml(issued, profile, totals, referenceNumber);
          if (xml == null) throw InvoiceException.saveFailed();
          issued = issued.copyWith(
            invoiceHash: ZatcaHashChain.hashInvoice(xml),
          );
          updatedSequence = updatedSequence.copyWith(
            icv: icv,
            lastHash: issued.invoiceHash,
          );
        } else {
          issued = issued.copyWith(zatcaStatus: ZatcaStatus.notApplicable);
          // A VAT kind issued in non-VAT mode stays outside the chain, so the
          // ICV must not advance (no gap between chained documents).
          updatedSequence = updatedSequence.copyWith(icv: sequence.icv);
        }

        tx.update(ref, {
          'number': issued.number,
          'status': InvoiceStatus.issued.name,
          'issueDate': Timestamp.fromDate(stamp),
          'supplyDate': Timestamp.fromDate(issued.supplyDate!),
          'linkedCompanyInvoiceNumber': linkedNumber,
          'subtotal': issued.subtotal,
          'discountTotal': issued.discountTotal,
          'taxableAmount': issued.taxableAmount,
          'vatAmount': issued.vatAmount,
          'total': issued.total,
          'amountPaid': issued.amountPaid,
          'uuid': issued.uuid,
          'icv': issued.icv,
          'previousHash': issued.previousHash,
          'invoiceHash': issued.invoiceHash,
          'qrBase64': issued.qrBase64,
          'zatcaStatus': issued.zatcaStatus.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        tx.set(
          paths.invoiceSequenceDoc,
          updatedSequence.copyWith(updatedAt: stamp).toFirestore(),
        );
        return issued;
      });
    } on FirebaseException {
      throw InvoiceException.numberAllocationFailed();
    }
  }

  /// Marks an issued invoice cancelled; financial fields stay untouched.
  /// Cancelling an already cancelled invoice is a no-op.
  Future<void> cancelIssued(String id) async {
    final ref = _col.doc(id);
    try {
      await paths.firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw InvoiceException.notFound();
        final invoice = InvoiceModel.fromFirestore(snap);
        if (invoice.isCancelled) return;
        if (!invoice.isIssued) throw InvoiceRules.invalidState;
        tx.update(ref, {
          'status': InvoiceStatus.cancelled.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException {
      throw InvoiceException.saveFailed();
    }
  }

  /// Creates and issues a credit note against an issued invoice.
  Future<InvoiceModel> issueCreditNote({
    required String originalInvoiceId,
    required List<InvoiceLine> lines,
    String reason = '',
    DateTime? now,
  }) =>
      _issueNote(InvoiceKind.creditNote, originalInvoiceId, lines, reason, now);

  /// Creates and issues a debit note against an issued invoice.
  Future<InvoiceModel> issueDebitNote({
    required String originalInvoiceId,
    required List<InvoiceLine> lines,
    String reason = '',
    DateTime? now,
  }) =>
      _issueNote(InvoiceKind.debitNote, originalInvoiceId, lines, reason, now);

  /// Adds [amount] to the amount paid on an issued invoice. Only `amountPaid`
  /// and `updatedAt` change: issued documents are immutable apart from the
  /// rules' allow-list (status, amountPaid, zatcaStatus, note, updatedAt,
  /// archive flags), so [method] is validated but not stored; the document
  /// keeps the method chosen on the draft.
  Future<InvoiceModel> recordPayment(
    String id,
    double amount,
    String method,
  ) async {
    if (!amount.isFinite ||
        amount <= 0 ||
        !invoicePaymentMethods.contains(method)) {
      throw InvoiceRules.invalidPayment;
    }
    final ref = _col.doc(id);
    try {
      return await paths.firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw InvoiceException.notFound();
        final invoice = InvoiceModel.fromFirestore(snap);
        if (!invoice.isIssued || invoice.isBadDebt) {
          throw InvoiceRules.invalidState;
        }
        final paid = InvoiceMath.round2(invoice.amountPaid + amount);
        if (paid - invoice.total > 0.005) throw InvoiceRules.invalidPayment;
        tx.update(ref, {
          'amountPaid': paid,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return invoice.copyWith(amountPaid: paid, updatedAt: DateTime.now());
      });
    } on FirebaseException {
      throw InvoiceException.saveFailed();
    }
  }

  /// Replaces the current cumulative paid amount. No payment-event history is
  /// kept; choosing another state also clears a previous bad-debt write-off.
  Future<InvoiceModel> setPaymentAmount(String id, double amountPaid) async {
    if (!amountPaid.isFinite || amountPaid < 0) {
      throw InvoiceRules.invalidPayment;
    }
    final ref = _col.doc(id);
    try {
      return await paths.firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw InvoiceException.notFound();
        final invoice = InvoiceModel.fromFirestore(snap);
        if (!invoice.isIssued || !_isCustomerInvoiceKind(invoice.kind)) {
          throw InvoiceRules.invalidState;
        }
        final paid = InvoiceMath.round2(amountPaid);
        if (paid - invoice.total > 0.005) {
          throw InvoiceRules.invalidPayment;
        }
        tx.update(ref, {
          'amountPaid': paid,
          'writtenOffAmount': 0,
          'writtenOffAt': null,
          'writeOffReason': '',
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return invoice.copyWith(
          amountPaid: paid,
          writtenOffAmount: 0,
          writtenOffAt: null,
          writeOffReason: '',
          updatedAt: DateTime.now(),
        );
      });
    } on FirebaseException {
      throw InvoiceException.saveFailed();
    }
  }

  /// Writes off the unpaid remainder without changing invoice totals. The
  /// owner supplies the actual amount received because new invoices default
  /// to Paid and payment events are not stored.
  Future<InvoiceModel> writeOffBadDebt(
    String id, {
    required double amountPaid,
    required String reason,
    DateTime? now,
  }) async {
    final cleanedReason = reason.trim();
    if (!amountPaid.isFinite ||
        amountPaid < 0 ||
        cleanedReason.isEmpty ||
        cleanedReason.length > 500) {
      throw InvoiceRules.invalidWriteOff;
    }
    final ref = _col.doc(id);
    final writtenOffAt = _wholeSeconds(now ?? DateTime.now());
    try {
      return await paths.firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw InvoiceException.notFound();
        final invoice = InvoiceModel.fromFirestore(snap);
        if (!invoice.isIssued || !_isCustomerInvoiceKind(invoice.kind)) {
          throw InvoiceRules.invalidState;
        }
        final paid = InvoiceMath.round2(amountPaid);
        final remaining = InvoiceMath.round2(invoice.total - paid);
        if (remaining < 0.005) throw InvoiceRules.invalidWriteOff;
        tx.update(ref, {
          'amountPaid': paid,
          'writtenOffAmount': remaining,
          'writtenOffAt': Timestamp.fromDate(writtenOffAt),
          'writeOffReason': cleanedReason,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return invoice.copyWith(
          amountPaid: paid,
          writtenOffAmount: remaining,
          writtenOffAt: writtenOffAt,
          writeOffReason: cleanedReason,
          updatedAt: DateTime.now(),
        );
      });
    } on FirebaseException {
      throw InvoiceException.saveFailed();
    }
  }

  /// Soft-deletes a draft. Issued documents cannot be archived.
  Future<void> archive(String id) async {
    final ref = _col.doc(id);
    try {
      await paths.firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw InvoiceException.notFound();
        final invoice = InvoiceModel.fromFirestore(snap);
        if (!invoice.isDraft) throw InvoiceException.alreadyIssued();
        tx.update(ref, {
          'isDeleted': true,
          'deletedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException {
      throw InvoiceException.saveFailed();
    }
  }

  /// Newest documents first (by creation time); archived ones are dropped
  /// client-side.
  Stream<List<InvoiceModel>> watchRecent({int limit = 100}) {
    return _col
        .orderBy('createdAt', descending: true)
        .limit(_clamp(limit))
        .snapshots()
        .map(_active)
        .handleError(
          (Object _) => throw InvoiceException.loadFailed(),
          test: (e) => e is FirebaseException,
        );
  }

  Stream<InvoiceModel?> watchById(String id) {
    if (id.isEmpty) return Stream.value(null);
    return _col
        .doc(id)
        .snapshots()
        .map((s) => s.exists ? InvoiceModel.fromFirestore(s) : null)
        .handleError(
          (Object _) => throw InvoiceException.loadFailed(),
          test: (e) => e is FirebaseException,
        );
  }

  /// Issued and cancelled documents whose issue date falls in [month].
  Future<List<InvoiceModel>> fetchMonth(
    DateTime month, {
    int limit = 500,
  }) async {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    try {
      final snap = await _col
          .where('issueDate', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('issueDate', isLessThan: Timestamp.fromDate(end))
          .orderBy('issueDate', descending: true)
          .limit(_clamp(limit))
          .get();
      return _active(snap).where((i) => !i.isDraft).toList(growable: false);
    } on FirebaseException {
      throw InvoiceException.loadFailed();
    }
  }

  Future<InvoiceModel?> getById(String id) async {
    if (id.isEmpty) return null;
    try {
      final snap = await _col.doc(id).get();
      if (!snap.exists) return null;
      return InvoiceModel.fromFirestore(snap);
    } on FirebaseException {
      throw InvoiceException.loadFailed();
    }
  }

  /// Rebuilds the UBL XML of an issued VAT document with the current seller
  /// profile; null for documents outside the ZATCA chain.
  Future<String?> exportXml(String id) async {
    try {
      final snap = await _col.doc(id).get();
      if (!snap.exists) throw InvoiceException.notFound();
      final invoice = InvoiceModel.fromFirestore(snap);
      if (!invoice.isVat) return null;
      if (invoice.isDraft || invoice.uuid.isEmpty || invoice.icv <= 0) {
        throw InvoiceException.exportFailed();
      }
      final profileSnap = await paths.invoiceProfileDoc.get();
      final profile = profileSnap.exists
          ? InvoiceProfile.fromFirestore(profileSnap)
          : const InvoiceProfile();
      var referenceNumber = '';
      if (invoice.isCreditOrDebitNote &&
          invoice.referenceInvoiceId.isNotEmpty) {
        final original = await getById(invoice.referenceInvoiceId);
        referenceNumber = original?.number ?? '';
      }
      return _buildXml(invoice, profile, _totalsFor(invoice), referenceNumber);
    } on FirebaseException {
      throw InvoiceException.exportFailed();
    }
  }

  Future<InvoiceModel> _issueNote(
    InvoiceKind kind,
    String originalId,
    List<InvoiceLine> lines,
    String reason,
    DateTime? now,
  ) async {
    final original = await getById(originalId);
    if (original == null) throw InvoiceException.notFound();
    if (!original.isIssued || original.isCreditOrDebitNote) {
      throw InvoiceRules.referenceRequired;
    }
    final draft = await saveDraft(
      InvoiceModel(
        kind: kind,
        vatMode: original.vatMode,
        customerName: original.customerName,
        customerNameAr: original.customerNameAr,
        customerVat: original.customerVat,
        customerPhone: original.customerPhone,
        customerAddress: original.customerAddress,
        referenceInvoiceId: original.id,
        referenceReason: reason.trim(),
        lines: lines,
        language: original.language,
      ),
    );
    try {
      return await issue(draft.id, now: now);
    } catch (_) {
      await _discardDraft(draft.id);
      rethrow;
    }
  }

  /// Archives the draft of a note that failed to issue (soft delete; hard
  /// deletes are reserved for the account wipe).
  Future<void> _discardDraft(String id) async {
    try {
      await _col.doc(id).update({
        'isDeleted': true,
        'deletedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException {
      // The orphan stays an archivable draft; the original error wins.
    }
  }

  void _validateForIssue(InvoiceModel invoice, InvoiceProfile profile) {
    if (invoice.lines.isEmpty) throw InvoiceException.emptyLines();
    if (_isCustomerInvoiceKind(invoice.kind) &&
        (invoice.issuerTechnicianId.trim().isEmpty ||
            invoice.issuerTechnicianName.trim().isEmpty)) {
      throw InvoiceRules.issuerRequired;
    }
    if (invoice.isCreditOrDebitNote && invoice.referenceInvoiceId.isEmpty) {
      throw InvoiceRules.referenceRequired;
    }

    if (!invoice.isVat) return;
    if (!profile.vatRegistered || !profile.hasValidVatNumber) {
      throw InvoiceException.invalidVatNumber();
    }
    if (invoice.kind == InvoiceKind.taxInvoice) {
      if (invoice.customerName.trim().isEmpty &&
          invoice.customerNameAr.trim().isEmpty) {
        throw InvoiceRules.customerRequired;
      }
      if (!isValidSaudiVatNumber(invoice.customerVat)) {
        throw InvoiceRules.customerRequired;
      }
    }
  }

  bool _isCustomerInvoiceKind(InvoiceKind kind) => switch (kind) {
    InvoiceKind.taxInvoice ||
    InvoiceKind.simplifiedInvoice ||
    InvoiceKind.nonVatInvoice => true,
    InvoiceKind.creditNote ||
    InvoiceKind.debitNote ||
    InvoiceKind.cashReceipt => false,
  };

  InvoiceModel _withTotals(InvoiceModel invoice) {
    if (invoice.lines.isEmpty) {
      return invoice.copyWith(
        subtotal: 0,
        discountTotal: 0,
        taxableAmount: 0,
        vatAmount: 0,
        total: 0,
      );
    }
    final totals = _totalsFor(invoice);
    return invoice.copyWith(
      subtotal: totals.subtotal,
      discountTotal: totals.discountTotal,
      taxableAmount: totals.taxableAmount,
      vatAmount: totals.vatAmount,
      total: totals.total,
    );
  }

  InvoiceTotals _totalsFor(InvoiceModel invoice) =>
      InvoiceMath.compute(invoice.lines, vat: invoice.isVat);

  String? _buildXml(
    InvoiceModel invoice,
    InvoiceProfile profile,
    InvoiceTotals totals,
    String referenceNumber,
  ) {
    return ZatcaXmlBuilder.buildOrNull(
      InvoiceXmlInput(
        invoice: invoice,
        seller: profile,
        customerName: invoice.customerName,
        customerNameAr: invoice.customerNameAr,
        customerVat: invoice.customerVat,
        customerAddress: invoice.customerAddress,
        totals: totals,
        uuid: invoice.uuid,
        icv: invoice.icv,
        previousHash: invoice.previousHash,
        qrBase64: invoice.qrBase64,
        issueDateTime: invoice.issueDate ?? DateTime.now(),
        referenceInvoiceNumber: referenceNumber,
      ),
    );
  }

  String _prefixFor(InvoiceKind kind, InvoiceProfile profile) {
    final prefix = switch (kind) {
      InvoiceKind.creditNote => profile.creditPrefix,
      InvoiceKind.debitNote => profile.debitPrefix,
      InvoiceKind.cashReceipt => profile.receiptPrefix,
      _ => profile.invoicePrefix,
    };
    return prefix.trim();
  }

  String _sellerName(InvoiceProfile profile) =>
      profile.sellerNameAr.trim().isNotEmpty
      ? profile.sellerNameAr.trim()
      : profile.sellerNameEn.trim();

  DateTime _wholeSeconds(DateTime value) => DateTime.fromMillisecondsSinceEpoch(
    value.millisecondsSinceEpoch ~/ 1000 * 1000,
  );

  int _clamp(int limit) => limit.clamp(1, AppConstants.maxListQueryLimit);

  List<InvoiceModel> _active(QuerySnapshot<Map<String, dynamic>> snap) => snap
      .docs
      .map(InvoiceModel.fromFirestore)
      .where((i) => !i.isDeleted)
      .toList(growable: false);
}
