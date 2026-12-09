// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'technician_payout_history.freezed.dart';
part 'technician_payout_history.g.dart';

@freezed
abstract class TechnicianPayoutHistory with _$TechnicianPayoutHistory {
  const factory TechnicianPayoutHistory({
    @Default('') String id,
    @Default('') String jobId,
    @Default('') String technicianId,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? paidAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? createdAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? updatedAt,
  }) = _TechnicianPayoutHistory;

  factory TechnicianPayoutHistory.fromJson(Map<String, dynamic> json) =>
      _$TechnicianPayoutHistoryFromJson(json);

  factory TechnicianPayoutHistory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TechnicianPayoutHistory.fromJson({...data, 'id': doc.id});
  }
}

extension TechnicianPayoutHistoryX on TechnicianPayoutHistory {
  Map<String, dynamic> toFirestore() => toJson()..remove('id');
}
