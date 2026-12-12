// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_batch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ImportBatch _$ImportBatchFromJson(Map<String, dynamic> json) => _ImportBatch(
  id: json['id'] as String? ?? '',
  companyId: json['companyId'] as String? ?? '',
  companyName: json['companyName'] as String? ?? '',
  fileName: json['fileName'] as String? ?? '',
  fileSha: json['fileSha'] as String? ?? '',
  presetId: json['presetId'] as String? ?? '',
  rowCount: (json['rowCount'] as num?)?.toInt() ?? 0,
  importedCount: (json['importedCount'] as num?)?.toInt() ?? 0,
  skippedCount: (json['skippedCount'] as num?)?.toInt() ?? 0,
  jobIds:
      (json['jobIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  rolledBack: json['rolledBack'] as bool? ?? false,
  createdAt: timestampFromJson(json['createdAt']),
  rolledBackAt: timestampFromJson(json['rolledBackAt']),
);

Map<String, dynamic> _$ImportBatchToJson(_ImportBatch instance) =>
    <String, dynamic>{
      'id': instance.id,
      'companyId': instance.companyId,
      'companyName': instance.companyName,
      'fileName': instance.fileName,
      'fileSha': instance.fileSha,
      'presetId': instance.presetId,
      'rowCount': instance.rowCount,
      'importedCount': instance.importedCount,
      'skippedCount': instance.skippedCount,
      'jobIds': instance.jobIds,
      'rolledBack': instance.rolledBack,
      'createdAt': timestampToJson(instance.createdAt),
      'rolledBackAt': timestampToJson(instance.rolledBackAt),
    };
