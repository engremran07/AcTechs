// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'invoice_sequence.freezed.dart';
part 'invoice_sequence.g.dart';

/// Gap-free number counters and the ZATCA hash chain head
/// (`settings/invoice_sequence`). Only advanced inside the transaction that
/// writes the invoice.
@freezed
abstract class InvoiceSequence with _$InvoiceSequence {
  const factory InvoiceSequence({
    @Default(1) int invoiceNext,
    @Default(1) int receiptNext,
    @Default(1) int creditNext,
    @Default(1) int debitNext,

    /// Counter of the last issued VAT document.
    @Default(0) int icv,

    /// Base64 SHA-256 of the last issued VAT document; '' before the first.
    @Default('') String lastHash,

    /// Calendar year the counters belong to (0 = not yet started).
    @Default(0) int year,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? updatedAt,
  }) = _InvoiceSequence;

  factory InvoiceSequence.fromJson(Map<String, dynamic> json) =>
      _$InvoiceSequenceFromJson(json);

  factory InvoiceSequence.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return InvoiceSequence.fromJson(data);
  }
}

extension InvoiceSequenceX on InvoiceSequence {
  Map<String, dynamic> toFirestore() => toJson();
}
