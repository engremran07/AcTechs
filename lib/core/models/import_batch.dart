// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'import_batch.freezed.dart';
part 'import_batch.g.dart';

/// One committed spreadsheet import (`import_batches/{id}`); [jobIds] let a
/// rollback delete exactly the jobs it created and release their claims.
@freezed
abstract class ImportBatch with _$ImportBatch {
  const factory ImportBatch({
    @Default('') String id,
    @Default('') String companyId,
    @Default('') String companyName,
    @Default('') String fileName,
    @Default('') String fileSha,
    @Default('') String presetId,
    @Default(0) int rowCount,
    @Default(0) int importedCount,
    @Default(0) int skippedCount,
    @Default(<String>[]) List<String> jobIds,
    @JsonKey(defaultValue: false) @Default(false) bool rolledBack,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? createdAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? rolledBackAt,
  }) = _ImportBatch;

  factory ImportBatch.fromJson(Map<String, dynamic> json) =>
      _$ImportBatchFromJson(json);

  factory ImportBatch.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ImportBatch.fromJson({...data, 'id': doc.id});
  }
}

extension ImportBatchX on ImportBatch {
  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  bool get canRollback => !rolledBack && jobIds.isNotEmpty;
}
