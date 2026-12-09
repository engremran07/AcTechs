// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserModel _$UserModelFromJson(Map<String, dynamic> json) => _UserModel(
  uid: json['uid'] as String,
  name: json['name'] as String? ?? '',
  email: json['email'] as String? ?? '',
  language: json['language'] as String? ?? 'en',
  themeMode: json['themeMode'] as String? ?? 'dark',
  phone: json['phone'] as String? ?? '',
  deletionState: json['deletionState'] as String? ?? '',
  createdAt: timestampFromJson(json['createdAt']),
);

Map<String, dynamic> _$UserModelToJson(_UserModel instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'name': instance.name,
      'email': instance.email,
      'language': instance.language,
      'themeMode': instance.themeMode,
      'phone': instance.phone,
      'deletionState': instance.deletionState,
      'createdAt': timestampToJson(instance.createdAt),
    };
