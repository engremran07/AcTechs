// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'technician_payout_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TechnicianPayoutHistory _$TechnicianPayoutHistoryFromJson(
  Map<String, dynamic> json,
) => _TechnicianPayoutHistory(
  id: json['id'] as String? ?? '',
  jobId: json['jobId'] as String? ?? '',
  technicianId: json['technicianId'] as String? ?? '',
  paidAt: timestampFromJson(json['paidAt']),
  createdAt: timestampFromJson(json['createdAt']),
  updatedAt: timestampFromJson(json['updatedAt']),
);

Map<String, dynamic> _$TechnicianPayoutHistoryToJson(
  _TechnicianPayoutHistory instance,
) => <String, dynamic>{
  'id': instance.id,
  'jobId': instance.jobId,
  'technicianId': instance.technicianId,
  'paidAt': timestampToJson(instance.paidAt),
  'createdAt': timestampToJson(instance.createdAt),
  'updatedAt': timestampToJson(instance.updatedAt),
};
