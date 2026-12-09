// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ac_install_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AcInstallModel _$AcInstallModelFromJson(Map<String, dynamic> json) =>
    _AcInstallModel(
      id: json['id'] as String? ?? '',
      splitTotal: (json['splitTotal'] as num?)?.toInt() ?? 0,
      splitShare: (json['splitShare'] as num?)?.toInt() ?? 0,
      windowTotal: (json['windowTotal'] as num?)?.toInt() ?? 0,
      windowShare: (json['windowShare'] as num?)?.toInt() ?? 0,
      freestandingTotal: (json['freestandingTotal'] as num?)?.toInt() ?? 0,
      freestandingShare: (json['freestandingShare'] as num?)?.toInt() ?? 0,
      note: json['note'] as String? ?? '',
      technicianId: json['technicianId'] as String? ?? '',
      technicianName: json['technicianName'] as String? ?? '',
      date: timestampFromJson(json['date']),
      createdAt: timestampFromJson(json['createdAt']),
      updatedAt: timestampFromJson(json['updatedAt']),
      isDeleted: json['isDeleted'] as bool? ?? false,
      deletedAt: timestampFromJson(json['deletedAt']),
    );

Map<String, dynamic> _$AcInstallModelToJson(_AcInstallModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'splitTotal': instance.splitTotal,
      'splitShare': instance.splitShare,
      'windowTotal': instance.windowTotal,
      'windowShare': instance.windowShare,
      'freestandingTotal': instance.freestandingTotal,
      'freestandingShare': instance.freestandingShare,
      'note': instance.note,
      'technicianId': instance.technicianId,
      'technicianName': instance.technicianName,
      'date': timestampToJson(instance.date),
      'createdAt': timestampToJson(instance.createdAt),
      'updatedAt': timestampToJson(instance.updatedAt),
      'isDeleted': instance.isDeleted,
      'deletedAt': timestampToJson(instance.deletedAt),
    };
