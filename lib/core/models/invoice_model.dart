// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'invoice_line.dart';
import 'model_json.dart';

part 'invoice_model.freezed.dart';
part 'invoice_model.g.dart';

enum InvoiceKind {
  taxInvoice,
  simplifiedInvoice,
  nonVatInvoice,
  creditNote,
  debitNote,
  cashReceipt,
}

enum InvoiceStatus { draft, issued, cancelled }

enum InvoicePaymentState { unpaid, partiallyPaid, paid, badDebt }

enum ZatcaStatus {
  notApplicable,
  ready,
  pendingClearance,
  cleared,
  reported,
  rejected,
}

/// An invoice, receipt, or credit/debit note (`invoices/{id}`). Issued
/// invoices are immutable except cancellation, payment, ZATCA status, note,
/// and soft delete; corrections use credit/debit notes.
@freezed
abstract class InvoiceModel with _$InvoiceModel {
  @JsonSerializable(explicitToJson: true)
  const factory InvoiceModel({
    @Default('') String id,

    /// `{prefix}-{year}-{6-digit seq}`; '' while a draft.
    @Default('') String number,
    @JsonKey(unknownEnumValue: InvoiceKind.taxInvoice)
    @Default(InvoiceKind.taxInvoice)
    InvoiceKind kind,
    @JsonKey(unknownEnumValue: InvoiceStatus.draft)
    @Default(InvoiceStatus.draft)
    InvoiceStatus status,

    /// 'vat' | 'nonVat'.
    @Default('vat') String vatMode,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? issueDate,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? supplyDate,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? dueDate,
    @Default('') String customerName,
    @Default('') String customerNameAr,
    @Default('') String customerVat,
    @Default('') String customerPhone,
    @Default('') String customerAddress,
    @Default('') String issuerTechnicianId,
    @Default('') String issuerTechnicianName,
    @Default('') String linkedJobId,
    @Default('') String linkedCompanyInvoiceNumber,

    /// Original invoice id for credit/debit notes.
    @Default('') String referenceInvoiceId,
    @Default('') String referenceReason,
    @Default(<InvoiceLine>[]) List<InvoiceLine> lines,
    @Default(0.0) double subtotal,
    @Default(0.0) double discountTotal,
    @Default(0.0) double taxableAmount,
    @Default(0.0) double vatAmount,
    @Default(0.0) double total,
    @Default(0.0) double amountPaid,
    @Default(0.0) double writtenOffAmount,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? writtenOffAt,
    @Default('') String writeOffReason,

    /// 'cash' | 'bank' | 'card' | 'other'.
    @Default('cash') String paymentMethod,

    /// 'ar' | 'ur'.
    @Default('ar') String language,
    @Default('') String uuid,
    @Default(0) int icv,
    @Default('') String previousHash,
    @Default('') String invoiceHash,
    @Default('') String qrBase64,
    @JsonKey(unknownEnumValue: ZatcaStatus.notApplicable)
    @Default(ZatcaStatus.notApplicable)
    ZatcaStatus zatcaStatus,
    @Default('') String note,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? createdAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? updatedAt,
    @JsonKey(defaultValue: false) @Default(false) bool isDeleted,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? deletedAt,
  }) = _InvoiceModel;

  factory InvoiceModel.fromJson(Map<String, dynamic> json) =>
      _$InvoiceModelFromJson(json);

  factory InvoiceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return InvoiceModel.fromJson({...data, 'id': doc.id});
  }
}

extension InvoiceModelX on InvoiceModel {
  bool get isIssued => status == InvoiceStatus.issued;
  bool get isDraft => status == InvoiceStatus.draft;
  bool get isCancelled => status == InvoiceStatus.cancelled;

  /// A document that joins the ZATCA ICV/hash chain: VAT mode and a kind other
  /// than a non-VAT invoice or a cash receipt.
  bool get isVat =>
      vatMode == 'vat' &&
      kind != InvoiceKind.nonVatInvoice &&
      kind != InvoiceKind.cashReceipt;

  bool get isCreditOrDebitNote =>
      kind == InvoiceKind.creditNote || kind == InvoiceKind.debitNote;

  double get balanceDue => total - amountPaid;
  double get receivableBalanceDue =>
      (balanceDue - writtenOffAmount).clamp(0, double.infinity).toDouble();

  /// Fully settled; tolerates floating-point residue below half a cent.
  bool get isPaid => balanceDue < 0.005 && writtenOffAmount < 0.005;

  bool get isBadDebt => writtenOffAmount >= 0.005;

  InvoicePaymentState get paymentState {
    if (isBadDebt) return InvoicePaymentState.badDebt;
    if (isPaid) return InvoicePaymentState.paid;
    if (amountPaid > 0) return InvoicePaymentState.partiallyPaid;
    return InvoicePaymentState.unpaid;
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
