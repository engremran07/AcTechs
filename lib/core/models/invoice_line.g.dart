// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_line.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InvoiceLine _$InvoiceLineFromJson(Map<String, dynamic> json) => _InvoiceLine(
  description: json['description'] as String? ?? '',
  descriptionAr: json['descriptionAr'] as String? ?? '',
  quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
  unit: json['unit'] as String? ?? 'unit',
  unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
  discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
  vatRate: (json['vatRate'] as num?)?.toDouble() ?? 15.0,
  vatCategory: json['vatCategory'] as String? ?? 'S',
  exemptionReason: json['exemptionReason'] as String? ?? '',
);

Map<String, dynamic> _$InvoiceLineToJson(_InvoiceLine instance) =>
    <String, dynamic>{
      'description': instance.description,
      'descriptionAr': instance.descriptionAr,
      'quantity': instance.quantity,
      'unit': instance.unit,
      'unitPrice': instance.unitPrice,
      'discount': instance.discount,
      'vatRate': instance.vatRate,
      'vatCategory': instance.vatCategory,
      'exemptionReason': instance.exemptionReason,
    };
