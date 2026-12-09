// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'ac_install_model.freezed.dart';
part 'ac_install_model.g.dart';

/// A daily AC installation record — tracks unit counts (not SAR amounts).
/// Separate from earnings/expenses: the invoice total per AC type and the
/// share personally installed.
@freezed
abstract class AcInstallModel with _$AcInstallModel {
  const factory AcInstallModel({
    @Default('') String id,
    @Default(0) int splitTotal,
    @Default(0) int splitShare,
    @Default(0) int windowTotal,
    @Default(0) int windowShare,
    @Default(0) int freestandingTotal,
    @Default(0) int freestandingShare,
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
  }) = _AcInstallModel;

  factory AcInstallModel.fromJson(Map<String, dynamic> json) =>
      _$AcInstallModelFromJson(json);

  factory AcInstallModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AcInstallModel.fromJson({...data, 'id': doc.id});
  }
}

extension AcInstallModelX on AcInstallModel {
  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  /// Units personally installed across all types.
  int get totalPersonalUnits => splitShare + windowShare + freestandingShare;

  /// Units on the full invoice across all types.
  int get totalInvoiceUnits => splitTotal + windowTotal + freestandingTotal;
}
