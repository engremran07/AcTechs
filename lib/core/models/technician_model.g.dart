// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'technician_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TechnicianPhone _$TechnicianPhoneFromJson(Map<String, dynamic> json) =>
    _TechnicianPhone(
      e164: json['e164'] as String? ?? '',
      country: json['country'] as String? ?? 'SA',
      isPrimary: json['isPrimary'] as bool? ?? false,
    );

Map<String, dynamic> _$TechnicianPhoneToJson(_TechnicianPhone instance) =>
    <String, dynamic>{
      'e164': instance.e164,
      'country': instance.country,
      'isPrimary': instance.isPrimary,
    };

_TechnicianProfile _$TechnicianProfileFromJson(Map<String, dynamic> json) =>
    _TechnicianProfile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phones:
          (json['phones'] as List<dynamic>?)
              ?.map((e) => TechnicianPhone.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TechnicianPhone>[],
      note: json['note'] as String? ?? '',
      archived: json['archived'] as bool? ?? false,
      createdAt: timestampFromJson(json['createdAt']),
      updatedAt: timestampFromJson(json['updatedAt']),
    );

Map<String, dynamic> _$TechnicianProfileToJson(_TechnicianProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phones': instance.phones.map((e) => e.toJson()).toList(),
      'note': instance.note,
      'archived': instance.archived,
      'createdAt': timestampToJson(instance.createdAt),
      'updatedAt': timestampToJson(instance.updatedAt),
    };
