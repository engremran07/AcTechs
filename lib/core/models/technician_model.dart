// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'technician_model.freezed.dart';
part 'technician_model.g.dart';

/// One phone number on a technician profile (E.164, PK or SA only).
@freezed
abstract class TechnicianPhone with _$TechnicianPhone {
  const factory TechnicianPhone({
    @Default('') String e164,

    /// 'PK' or 'SA'.
    @Default('SA') String country,
    @Default(false) bool isPrimary,
  }) = _TechnicianPhone;

  factory TechnicianPhone.fromJson(Map<String, dynamic> json) =>
      _$TechnicianPhoneFromJson(json);
}

/// A roster entry for a technician (name + phones). Not a login account.
/// Names may repeat; [id] is the unique key.
@freezed
abstract class TechnicianProfile with _$TechnicianProfile {
  @JsonSerializable(explicitToJson: true)
  const factory TechnicianProfile({
    @Default('') String id,
    @Default('') String name,
    @Default(<TechnicianPhone>[]) List<TechnicianPhone> phones,
    @Default('') String note,
    @Default(false) bool archived,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? createdAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? updatedAt,
  }) = _TechnicianProfile;

  factory TechnicianProfile.fromJson(Map<String, dynamic> json) =>
      _$TechnicianProfileFromJson(json);

  factory TechnicianProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TechnicianProfile.fromJson({...data, 'id': doc.id});
  }
}

extension TechnicianProfileX on TechnicianProfile {
  /// The primary phone, else the first phone, else ''.
  String get primaryPhone {
    if (phones.isEmpty) return '';
    for (final phone in phones) {
      if (phone.isPrimary) return phone.e164;
    }
    return phones.first.e164;
  }

  bool get hasPhone => phones.any((phone) => phone.e164.trim().isNotEmpty);

  /// Name for lists and pickers; falls back to the phone for unnamed entries.
  String get displayName {
    final trimmed = name.trim();
    return trimmed.isNotEmpty ? trimmed : primaryPhone;
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
