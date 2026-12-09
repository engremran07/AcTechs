// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExpenseModel _$ExpenseModelFromJson(Map<String, dynamic> json) =>
    _ExpenseModel(
      id: json['id'] as String? ?? '',
      category: json['category'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      note: json['note'] as String? ?? '',
      expenseType: json['expenseType'] as String? ?? 'work',
      technicianId: json['technicianId'] as String? ?? '',
      technicianName: json['technicianName'] as String? ?? '',
      date: timestampFromJson(json['date']),
      createdAt: timestampFromJson(json['createdAt']),
      updatedAt: timestampFromJson(json['updatedAt']),
      isDeleted: json['isDeleted'] as bool? ?? false,
      deletedAt: timestampFromJson(json['deletedAt']),
    );

Map<String, dynamic> _$ExpenseModelToJson(_ExpenseModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'amount': instance.amount,
      'note': instance.note,
      'expenseType': instance.expenseType,
      'technicianId': instance.technicianId,
      'technicianName': instance.technicianName,
      'date': timestampToJson(instance.date),
      'createdAt': timestampToJson(instance.createdAt),
      'updatedAt': timestampToJson(instance.updatedAt),
      'isDeleted': instance.isDeleted,
      'deletedAt': timestampToJson(instance.deletedAt),
    };
