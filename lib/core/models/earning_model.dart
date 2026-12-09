// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'earning_model.freezed.dart';
part 'earning_model.g.dart';

/// A single earning entry (bracket work, sold old AC, sold scrap, etc.).
@freezed
abstract class EarningModel with _$EarningModel {
  const factory EarningModel({
    @Default('') String id,
    @Default('') String category,
    @Default(0.0) double amount,
    @Default('') String note,

    /// Optional attribution to a roster technician; '' means the owner.
    @Default('') String technicianId,
    @Default('') String technicianName,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? date,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? createdAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? updatedAt,
    @JsonKey(defaultValue: false) @Default(false) bool isDeleted,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? deletedAt,
  }) = _EarningModel;

  factory EarningModel.fromJson(Map<String, dynamic> json) =>
      _$EarningModelFromJson(json);

  factory EarningModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return EarningModel.fromJson({...data, 'id': doc.id});
  }
}

extension EarningModelX on EarningModel {
  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
