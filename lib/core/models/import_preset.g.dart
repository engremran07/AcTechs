// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_preset.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ImportPreset _$ImportPresetFromJson(Map<String, dynamic> json) =>
    _ImportPreset(
      id: json['id'] as String? ?? '',
      companyId: json['companyId'] as String? ?? '',
      companyName: json['companyName'] as String? ?? '',
      name: json['name'] as String? ?? '',
      sheetName: json['sheetName'] as String? ?? '',
      headerRow: (json['headerRow'] as num?)?.toInt() ?? 0,
      fingerprint: json['fingerprint'] as String? ?? '',
      mappings: json['mappings'] == null
          ? const <String, String>{}
          : _stringMapFromJson(json['mappings']),
      defaults: json['defaults'] == null
          ? const <String, String>{}
          : _stringMapFromJson(json['defaults']),
      dateFormat: json['dateFormat'] as String? ?? 'auto',
      hasTotalsRow: json['hasTotalsRow'] as bool? ?? false,
      createdAt: timestampFromJson(json['createdAt']),
      updatedAt: timestampFromJson(json['updatedAt']),
      lastUsedAt: timestampFromJson(json['lastUsedAt']),
    );

Map<String, dynamic> _$ImportPresetToJson(_ImportPreset instance) =>
    <String, dynamic>{
      'id': instance.id,
      'companyId': instance.companyId,
      'companyName': instance.companyName,
      'name': instance.name,
      'sheetName': instance.sheetName,
      'headerRow': instance.headerRow,
      'fingerprint': instance.fingerprint,
      'mappings': instance.mappings,
      'defaults': instance.defaults,
      'dateFormat': instance.dateFormat,
      'hasTotalsRow': instance.hasTotalsRow,
      'createdAt': timestampToJson(instance.createdAt),
      'updatedAt': timestampToJson(instance.updatedAt),
      'lastUsedAt': timestampToJson(instance.lastUsedAt),
    };
