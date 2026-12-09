// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'import_field.dart';
import 'model_json.dart';

part 'import_preset.freezed.dart';
part 'import_preset.g.dart';

Map<String, String> _stringMapFromJson(dynamic value) {
  if (value is! Map) return const <String, String>{};
  final result = <String, String>{};
  value.forEach((key, entry) {
    if (key is String && entry != null) result[key] = entry.toString();
  });
  return result;
}

/// A remembered column mapping for one company's spreadsheet layout
/// (`import_presets/{id}`). Keys of [mappings] and [defaults] are
/// [ImportField.key] values; [mappings] values are source header strings and
/// [defaults] values are literal fallbacks.
@freezed
abstract class ImportPreset with _$ImportPreset {
  const factory ImportPreset({
    @Default('') String id,
    @Default('') String companyId,
    @Default('') String companyName,
    @Default('') String name,
    @Default('') String sheetName,
    @Default(0) int headerRow,

    /// Hash of the normalized header row, used to auto-select this preset.
    @Default('') String fingerprint,
    @JsonKey(fromJson: _stringMapFromJson)
    @Default(<String, String>{})
    Map<String, String> mappings,
    @JsonKey(fromJson: _stringMapFromJson)
    @Default(<String, String>{})
    Map<String, String> defaults,
    @Default('auto') String dateFormat,
    @Default(false) bool hasTotalsRow,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? createdAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? updatedAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? lastUsedAt,
  }) = _ImportPreset;

  factory ImportPreset.fromJson(Map<String, dynamic> json) =>
      _$ImportPresetFromJson(json);

  factory ImportPreset.fromMap(Map<String, dynamic> map, {String? id}) =>
      ImportPreset.fromJson({...map, 'id': ?id});

  factory ImportPreset.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ImportPreset.fromJson({...data, 'id': doc.id});
  }
}

extension ImportPresetX on ImportPreset {
  /// Document data (omits `id`).
  Map<String, dynamic> toMap() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  Map<String, dynamic> toFirestore() => toMap();

  /// Source header mapped to [field], or null when unmapped.
  String? headerFor(ImportField field) {
    final header = mappings[field.key];
    return header == null || header.isEmpty ? null : header;
  }
}
