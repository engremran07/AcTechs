// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// The signed-in owner's profile (`users/{uid}`).
@freezed
abstract class UserModel with _$UserModel {
  const factory UserModel({
    required String uid,
    @Default('') String name,
    @Default('') String email,
    @Default('en') String language,
    @Default('dark') String themeMode,
    @Default('') String phone,

    /// '' normally; 'wiping' while an account-data wipe is in progress.
    @Default('') String deletionState,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel.fromJson({...data, 'uid': doc.id});
  }
}

extension UserModelX on UserModel {
  bool get isWiping => deletionState == 'wiping';

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('uid');
    return json;
  }
}
