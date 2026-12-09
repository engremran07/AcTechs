// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_invoice_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailyInvoiceModel _$DailyInvoiceModelFromJson(Map<String, dynamic> json) =>
    _DailyInvoiceModel(
      id: json['id'] as String? ?? '',
      companyId: json['companyId'] as String? ?? '',
      companyName: json['companyName'] as String? ?? '',
      invoiceNumber: json['invoiceNumber'] as String? ?? '',
      clientName: json['clientName'] as String? ?? '',
      clientContact: json['clientContact'] as String? ?? '',
      customerCity: json['customerCity'] as String? ?? '',
      customerArea: json['customerArea'] as String? ?? '',
      jobType:
          $enumDecodeNullable(
            _$JobTypeEnumMap,
            json['jobType'],
            unknownValue: JobType.installation,
          ) ??
          JobType.installation,
      acUnits:
          (json['acUnits'] as List<dynamic>?)
              ?.map((e) => AcUnit.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AcUnit>[],
      unitsExpected: (json['unitsExpected'] as num?)?.toInt() ?? 0,
      date: timestampFromJson(json['date']),
      technicianId: json['technicianId'] as String? ?? '',
      technicianName: json['technicianName'] as String? ?? '',
      technicianPhone: json['technicianPhone'] as String? ?? '',
      status:
          $enumDecodeNullable(
            _$DailyInvoiceStatusEnumMap,
            json['status'],
            unknownValue: DailyInvoiceStatus.pending,
          ) ??
          DailyInvoiceStatus.pending,
      jobId: json['jobId'] as String? ?? '',
      source: json['source'] as String? ?? 'manual',
      note: json['note'] as String? ?? '',
      createdAt: timestampFromJson(json['createdAt']),
      updatedAt: timestampFromJson(json['updatedAt']),
    );

Map<String, dynamic> _$DailyInvoiceModelToJson(_DailyInvoiceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'companyId': instance.companyId,
      'companyName': instance.companyName,
      'invoiceNumber': instance.invoiceNumber,
      'clientName': instance.clientName,
      'clientContact': instance.clientContact,
      'customerCity': instance.customerCity,
      'customerArea': instance.customerArea,
      'jobType': _$JobTypeEnumMap[instance.jobType]!,
      'acUnits': instance.acUnits.map((e) => e.toJson()).toList(),
      'unitsExpected': instance.unitsExpected,
      'date': timestampToJson(instance.date),
      'technicianId': instance.technicianId,
      'technicianName': instance.technicianName,
      'technicianPhone': instance.technicianPhone,
      'status': _$DailyInvoiceStatusEnumMap[instance.status]!,
      'jobId': instance.jobId,
      'source': instance.source,
      'note': instance.note,
      'createdAt': timestampToJson(instance.createdAt),
      'updatedAt': timestampToJson(instance.updatedAt),
    };

const _$JobTypeEnumMap = {
  JobType.installation: 'installation',
  JobType.maintenance: 'maintenance',
};

const _$DailyInvoiceStatusEnumMap = {
  DailyInvoiceStatus.pending: 'pending',
  DailyInvoiceStatus.converted: 'converted',
  DailyInvoiceStatus.dismissed: 'dismissed',
};
