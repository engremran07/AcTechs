// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
abstract class UserModel with _$UserModel {
  const factory UserModel({
    required String uid,
    required String name,
    required String email,
    @Default('technician') String role,
    @Default(true) bool isActive,
    @Default('en') String language,
    @Default('dark') String themeMode,
    @Default('') String phone,
    @Default(<String>[]) List<String> supervisorCompanyIds,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final rawRole = (data['role'] as String? ?? 'technician').trim();
    final role = rawRole.toLowerCase();
    final normalizedRole = switch (role) {
      'admin' || 'administrator' => 'admin',
      'supervisor' => 'supervisor',
      _ => 'technician',
    };
    return UserModel.fromJson({'uid': doc.id, ...data, 'role': normalizedRole});
  }
}

DateTime? _timestampFromJson(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value);
  return null;
}

dynamic _timestampToJson(DateTime? date) {
  if (date == null) return null;
  return Timestamp.fromDate(date);
}

extension UserModelX on UserModel {
  bool get isAdmin {
    final normalized = role.trim().toLowerCase();
    return normalized == 'admin' || normalized == 'administrator';
  }

  bool get isSupervisor => role.trim().toLowerCase() == 'supervisor';

  bool get isTechnician => !isAdmin && !isSupervisor;

  bool get isAdminOrSupervisor => isAdmin || isSupervisor;

  bool canAccessCompany(String companyId) =>
      isAdmin || supervisorCompanyIds.contains(companyId.trim());

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('uid');
    return json;
  }
}
