// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'expense_model.freezed.dart';
part 'expense_model.g.dart';

/// A single daily expense entry (food, petrol, consumables, rent, etc.).
@freezed
abstract class ExpenseModel with _$ExpenseModel {
  const factory ExpenseModel({
    @Default('') String id,
    @Default('') String category,
    @Default(0.0) double amount,
    @Default('') String note,

    /// 'work' for regular expenses, 'home' for home chores.
    @Default('work') String expenseType,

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
  }) = _ExpenseModel;

  factory ExpenseModel.fromJson(Map<String, dynamic> json) =>
      _$ExpenseModelFromJson(json);

  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ExpenseModel.fromJson({...data, 'id': doc.id});
  }
}

extension ExpenseModelX on ExpenseModel {
  bool get isHome => expenseType == 'home';

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
