// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_sequence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InvoiceSequence _$InvoiceSequenceFromJson(Map<String, dynamic> json) =>
    _InvoiceSequence(
      invoiceNext: (json['invoiceNext'] as num?)?.toInt() ?? 1,
      receiptNext: (json['receiptNext'] as num?)?.toInt() ?? 1,
      creditNext: (json['creditNext'] as num?)?.toInt() ?? 1,
      debitNext: (json['debitNext'] as num?)?.toInt() ?? 1,
      icv: (json['icv'] as num?)?.toInt() ?? 0,
      lastHash: json['lastHash'] as String? ?? '',
      year: (json['year'] as num?)?.toInt() ?? 0,
      updatedAt: timestampFromJson(json['updatedAt']),
    );

Map<String, dynamic> _$InvoiceSequenceToJson(_InvoiceSequence instance) =>
    <String, dynamic>{
      'invoiceNext': instance.invoiceNext,
      'receiptNext': instance.receiptNext,
      'creditNext': instance.creditNext,
      'debitNext': instance.debitNext,
      'icv': instance.icv,
      'lastHash': instance.lastHash,
      'year': instance.year,
      'updatedAt': timestampToJson(instance.updatedAt),
    };
