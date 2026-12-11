// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InvoiceModel _$InvoiceModelFromJson(Map<String, dynamic> json) =>
    _InvoiceModel(
      id: json['id'] as String? ?? '',
      number: json['number'] as String? ?? '',
      kind:
          $enumDecodeNullable(
            _$InvoiceKindEnumMap,
            json['kind'],
            unknownValue: InvoiceKind.taxInvoice,
          ) ??
          InvoiceKind.taxInvoice,
      status:
          $enumDecodeNullable(
            _$InvoiceStatusEnumMap,
            json['status'],
            unknownValue: InvoiceStatus.draft,
          ) ??
          InvoiceStatus.draft,
      vatMode: json['vatMode'] as String? ?? 'vat',
      issueDate: timestampFromJson(json['issueDate']),
      supplyDate: timestampFromJson(json['supplyDate']),
      dueDate: timestampFromJson(json['dueDate']),
      customerName: json['customerName'] as String? ?? '',
      customerNameAr: json['customerNameAr'] as String? ?? '',
      customerVat: json['customerVat'] as String? ?? '',
      customerPhone: json['customerPhone'] as String? ?? '',
      customerAddress: json['customerAddress'] as String? ?? '',
      issuerTechnicianId: json['issuerTechnicianId'] as String? ?? '',
      issuerTechnicianName: json['issuerTechnicianName'] as String? ?? '',
      linkedJobId: json['linkedJobId'] as String? ?? '',
      linkedCompanyInvoiceNumber:
          json['linkedCompanyInvoiceNumber'] as String? ?? '',
      referenceInvoiceId: json['referenceInvoiceId'] as String? ?? '',
      referenceReason: json['referenceReason'] as String? ?? '',
      lines:
          (json['lines'] as List<dynamic>?)
              ?.map((e) => InvoiceLine.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <InvoiceLine>[],
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      discountTotal: (json['discountTotal'] as num?)?.toDouble() ?? 0.0,
      taxableAmount: (json['taxableAmount'] as num?)?.toDouble() ?? 0.0,
      vatAmount: (json['vatAmount'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      amountPaid: (json['amountPaid'] as num?)?.toDouble() ?? 0.0,
      writtenOffAmount: (json['writtenOffAmount'] as num?)?.toDouble() ?? 0.0,
      writtenOffAt: timestampFromJson(json['writtenOffAt']),
      writeOffReason: json['writeOffReason'] as String? ?? '',
      paymentMethod: json['paymentMethod'] as String? ?? 'cash',
      language: json['language'] as String? ?? 'ar',
      uuid: json['uuid'] as String? ?? '',
      icv: (json['icv'] as num?)?.toInt() ?? 0,
      previousHash: json['previousHash'] as String? ?? '',
      invoiceHash: json['invoiceHash'] as String? ?? '',
      qrBase64: json['qrBase64'] as String? ?? '',
      zatcaStatus:
          $enumDecodeNullable(
            _$ZatcaStatusEnumMap,
            json['zatcaStatus'],
            unknownValue: ZatcaStatus.notApplicable,
          ) ??
          ZatcaStatus.notApplicable,
      note: json['note'] as String? ?? '',
      createdAt: timestampFromJson(json['createdAt']),
      updatedAt: timestampFromJson(json['updatedAt']),
      isDeleted: json['isDeleted'] as bool? ?? false,
      deletedAt: timestampFromJson(json['deletedAt']),
    );

Map<String, dynamic> _$InvoiceModelToJson(_InvoiceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'kind': _$InvoiceKindEnumMap[instance.kind]!,
      'status': _$InvoiceStatusEnumMap[instance.status]!,
      'vatMode': instance.vatMode,
      'issueDate': timestampToJson(instance.issueDate),
      'supplyDate': timestampToJson(instance.supplyDate),
      'dueDate': timestampToJson(instance.dueDate),
      'customerName': instance.customerName,
      'customerNameAr': instance.customerNameAr,
      'customerVat': instance.customerVat,
      'customerPhone': instance.customerPhone,
      'customerAddress': instance.customerAddress,
      'issuerTechnicianId': instance.issuerTechnicianId,
      'issuerTechnicianName': instance.issuerTechnicianName,
      'linkedJobId': instance.linkedJobId,
      'linkedCompanyInvoiceNumber': instance.linkedCompanyInvoiceNumber,
      'referenceInvoiceId': instance.referenceInvoiceId,
      'referenceReason': instance.referenceReason,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'subtotal': instance.subtotal,
      'discountTotal': instance.discountTotal,
      'taxableAmount': instance.taxableAmount,
      'vatAmount': instance.vatAmount,
      'total': instance.total,
      'amountPaid': instance.amountPaid,
      'writtenOffAmount': instance.writtenOffAmount,
      'writtenOffAt': timestampToJson(instance.writtenOffAt),
      'writeOffReason': instance.writeOffReason,
      'paymentMethod': instance.paymentMethod,
      'language': instance.language,
      'uuid': instance.uuid,
      'icv': instance.icv,
      'previousHash': instance.previousHash,
      'invoiceHash': instance.invoiceHash,
      'qrBase64': instance.qrBase64,
      'zatcaStatus': _$ZatcaStatusEnumMap[instance.zatcaStatus]!,
      'note': instance.note,
      'createdAt': timestampToJson(instance.createdAt),
      'updatedAt': timestampToJson(instance.updatedAt),
      'isDeleted': instance.isDeleted,
      'deletedAt': timestampToJson(instance.deletedAt),
    };

const _$InvoiceKindEnumMap = {
  InvoiceKind.taxInvoice: 'taxInvoice',
  InvoiceKind.simplifiedInvoice: 'simplifiedInvoice',
  InvoiceKind.nonVatInvoice: 'nonVatInvoice',
  InvoiceKind.creditNote: 'creditNote',
  InvoiceKind.debitNote: 'debitNote',
  InvoiceKind.cashReceipt: 'cashReceipt',
};

const _$InvoiceStatusEnumMap = {
  InvoiceStatus.draft: 'draft',
  InvoiceStatus.issued: 'issued',
  InvoiceStatus.cancelled: 'cancelled',
};

const _$ZatcaStatusEnumMap = {
  ZatcaStatus.notApplicable: 'notApplicable',
  ZatcaStatus.ready: 'ready',
  ZatcaStatus.pendingClearance: 'pendingClearance',
  ZatcaStatus.cleared: 'cleared',
  ZatcaStatus.reported: 'reported',
  ZatcaStatus.rejected: 'rejected',
};
