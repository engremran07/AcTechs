// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AcUnit _$AcUnitFromJson(Map<String, dynamic> json) => _AcUnit(
  type: json['type'] as String,
  quantity: (json['quantity'] as num?)?.toInt() ?? 1,
);

Map<String, dynamic> _$AcUnitToJson(_AcUnit instance) => <String, dynamic>{
  'type': instance.type,
  'quantity': instance.quantity,
};

_InvoiceCharges _$InvoiceChargesFromJson(Map<String, dynamic> json) =>
    _InvoiceCharges(
      acBracket: json['acBracket'] as bool? ?? false,
      bracketCount: (json['bracketCount'] as num?)?.toInt() ?? 0,
      bracketAmount: (json['bracketAmount'] as num?)?.toDouble() ?? 0.0,
      deliveryCharge: json['deliveryCharge'] as bool? ?? false,
      deliveryAmount: (json['deliveryAmount'] as num?)?.toDouble() ?? 0.0,
      deliveryNote: json['deliveryNote'] as String? ?? '',
    );

Map<String, dynamic> _$InvoiceChargesToJson(_InvoiceCharges instance) =>
    <String, dynamic>{
      'acBracket': instance.acBracket,
      'bracketCount': instance.bracketCount,
      'bracketAmount': instance.bracketAmount,
      'deliveryCharge': instance.deliveryCharge,
      'deliveryAmount': instance.deliveryAmount,
      'deliveryNote': instance.deliveryNote,
    };

_JobVisit _$JobVisitFromJson(Map<String, dynamic> json) => _JobVisit(
  at: timestampFromJson(json['at']),
  technicianId: json['technicianId'] as String? ?? '',
  technicianName: json['technicianName'] as String? ?? '',
  kind: json['kind'] as String? ?? 'install',
  unitsDone: (json['unitsDone'] as num?)?.toInt() ?? 0,
  note: json['note'] as String? ?? '',
);

Map<String, dynamic> _$JobVisitToJson(_JobVisit instance) => <String, dynamic>{
  'at': timestampToJson(instance.at),
  'technicianId': instance.technicianId,
  'technicianName': instance.technicianName,
  'kind': instance.kind,
  'unitsDone': instance.unitsDone,
  'note': instance.note,
};

_TechnicianAssignmentEntry _$TechnicianAssignmentEntryFromJson(
  Map<String, dynamic> json,
) => _TechnicianAssignmentEntry(
  at: timestampFromJson(json['at']),
  fromTechnicianId: json['fromTechnicianId'] as String? ?? '',
  fromTechnicianName: json['fromTechnicianName'] as String? ?? '',
  toTechnicianId: json['toTechnicianId'] as String? ?? '',
  toTechnicianName: json['toTechnicianName'] as String? ?? '',
);

Map<String, dynamic> _$TechnicianAssignmentEntryToJson(
  _TechnicianAssignmentEntry instance,
) => <String, dynamic>{
  'at': timestampToJson(instance.at),
  'fromTechnicianId': instance.fromTechnicianId,
  'fromTechnicianName': instance.fromTechnicianName,
  'toTechnicianId': instance.toTechnicianId,
  'toTechnicianName': instance.toTechnicianName,
};

_TechnicianShare _$TechnicianShareFromJson(Map<String, dynamic> json) =>
    _TechnicianShare(
      technicianId: json['technicianId'] as String? ?? '',
      technicianName: json['technicianName'] as String? ?? '',
      technicianPhone: json['technicianPhone'] as String? ?? '',
      units:
          (json['units'] as List<dynamic>?)
              ?.map((e) => AcUnit.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AcUnit>[],
      bracketCount: (json['bracketCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$TechnicianShareToJson(_TechnicianShare instance) =>
    <String, dynamic>{
      'technicianId': instance.technicianId,
      'technicianName': instance.technicianName,
      'technicianPhone': instance.technicianPhone,
      'units': instance.units.map((e) => e.toJson()).toList(),
      'bracketCount': instance.bracketCount,
    };

_JobModel _$JobModelFromJson(Map<String, dynamic> json) => _JobModel(
  id: json['id'] as String? ?? '',
  companyId: json['companyId'] as String? ?? '',
  companyName: json['companyName'] as String? ?? '',
  invoiceNumber: json['invoiceNumber'] as String,
  clientName: json['clientName'] as String,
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
  charges: json['charges'] == null
      ? null
      : InvoiceCharges.fromJson(json['charges'] as Map<String, dynamic>),
  date: timestampFromJson(json['date']),
  technicianId: json['technicianId'] as String? ?? '',
  technicianName: json['technicianName'] as String? ?? '',
  technicianPhone: json['technicianPhone'] as String? ?? '',
  status:
      $enumDecodeNullable(
        _$JobStatusEnumMap,
        json['status'],
        unknownValue: JobStatus.open,
      ) ??
      JobStatus.open,
  paymentStatus:
      $enumDecodeNullable(
        _$JobPaymentStatusEnumMap,
        json['paymentStatus'],
        unknownValue: JobPaymentStatus.unpaid,
      ) ??
      JobPaymentStatus.unpaid,
  technicianPayouts:
      json['technicianPayouts'] as Map<String, dynamic>? ??
      const <String, dynamic>{},
  activeTechnicianPayouts:
      json['activeTechnicianPayouts'] as Map<String, dynamic>? ??
      const <String, dynamic>{},
  payoutsVersioned: json['payoutsVersioned'] as bool? ?? false,
  paidTechnicianIds:
      (json['paidTechnicianIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  companyReceivedAt: timestampFromJson(json['companyReceivedAt']),
  companyReceiptReference: json['companyReceiptReference'] as String? ?? '',
  paidAt: timestampFromJson(json['paidAt']),
  unitsPending: (json['unitsPending'] as num?)?.toInt() ?? 0,
  pendingReason: json['pendingReason'] as String? ?? '',
  visits:
      (json['visits'] as List<dynamic>?)
          ?.map((e) => JobVisit.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <JobVisit>[],
  assignmentLog:
      (json['assignmentLog'] as List<dynamic>?)
          ?.map(
            (e) =>
                TechnicianAssignmentEntry.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <TechnicianAssignmentEntry>[],
  technicianShares:
      (json['technicianShares'] as List<dynamic>?)
          ?.map((e) => TechnicianShare.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TechnicianShare>[],
  expenses: (json['expenses'] as num?)?.toDouble() ?? 0.0,
  expenseNote: json['expenseNote'] as String? ?? '',
  note: json['note'] as String? ?? '',
  sourceDailyInvoiceId: json['sourceDailyInvoiceId'] as String? ?? '',
  importMeta:
      json['importMeta'] as Map<String, dynamic>? ?? const <String, dynamic>{},
  createdAt: timestampFromJson(json['createdAt']),
  updatedAt: timestampFromJson(json['updatedAt']),
  isDeleted: json['isDeleted'] as bool? ?? false,
  deletedAt: timestampFromJson(json['deletedAt']),
);

Map<String, dynamic> _$JobModelToJson(_JobModel instance) => <String, dynamic>{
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
  'charges': instance.charges?.toJson(),
  'date': timestampToJson(instance.date),
  'technicianId': instance.technicianId,
  'technicianName': instance.technicianName,
  'technicianPhone': instance.technicianPhone,
  'status': _$JobStatusEnumMap[instance.status]!,
  'paymentStatus': _$JobPaymentStatusEnumMap[instance.paymentStatus]!,
  'technicianPayouts': instance.technicianPayouts,
  'activeTechnicianPayouts': instance.activeTechnicianPayouts,
  'payoutsVersioned': instance.payoutsVersioned,
  'paidTechnicianIds': instance.paidTechnicianIds,
  'companyReceivedAt': timestampToJson(instance.companyReceivedAt),
  'companyReceiptReference': instance.companyReceiptReference,
  'paidAt': timestampToJson(instance.paidAt),
  'unitsPending': instance.unitsPending,
  'pendingReason': instance.pendingReason,
  'visits': instance.visits.map((e) => e.toJson()).toList(),
  'assignmentLog': instance.assignmentLog.map((e) => e.toJson()).toList(),
  'technicianShares': instance.technicianShares.map((e) => e.toJson()).toList(),
  'expenses': instance.expenses,
  'expenseNote': instance.expenseNote,
  'note': instance.note,
  'sourceDailyInvoiceId': instance.sourceDailyInvoiceId,
  'importMeta': instance.importMeta,
  'createdAt': timestampToJson(instance.createdAt),
  'updatedAt': timestampToJson(instance.updatedAt),
  'isDeleted': instance.isDeleted,
  'deletedAt': timestampToJson(instance.deletedAt),
};

const _$JobTypeEnumMap = {
  JobType.installation: 'installation',
  JobType.maintenance: 'maintenance',
};

const _$JobStatusEnumMap = {
  JobStatus.open: 'open',
  JobStatus.completed: 'completed',
  JobStatus.partial: 'partial',
  JobStatus.postponed: 'postponed',
  JobStatus.cancelled: 'cancelled',
};

const _$JobPaymentStatusEnumMap = {
  JobPaymentStatus.unpaid: 'unpaid',
  JobPaymentStatus.paid: 'paid',
};
