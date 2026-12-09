// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'invoice_line.freezed.dart';
part 'invoice_line.g.dart';

/// One line on an invoice. Amounts are pre-rounded by `InvoiceMath`.
@freezed
abstract class InvoiceLine with _$InvoiceLine {
  const factory InvoiceLine({
    @Default('') String description,
    @Default('') String descriptionAr,

    /// Must be greater than zero.
    @Default(1.0) double quantity,
    @Default('unit') String unit,
    @Default(0.0) double unitPrice,
    @Default(0.0) double discount,
    @Default(15.0) double vatRate,

    /// ZATCA category: 'S' standard, 'Z' zero-rated, 'E' exempt, 'O' outside.
    @Default('S') String vatCategory,
    @Default('') String exemptionReason,
  }) = _InvoiceLine;

  factory InvoiceLine.fromJson(Map<String, dynamic> json) =>
      _$InvoiceLineFromJson(json);
}
