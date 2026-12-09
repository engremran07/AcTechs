import 'package:cloud_firestore/cloud_firestore.dart';

/// Shared Firestore JSON converters for the model layer.
DateTime? timestampFromJson(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value);
  return null;
}

dynamic timestampToJson(DateTime? date) {
  if (date == null) return null;
  return Timestamp.fromDate(date);
}

/// Replaces missing or wrongly typed `required` string fields so legacy or
/// partial documents deserialize instead of throwing.
Map<String, dynamic> withStringDefaults(
  Map<String, dynamic> data,
  Iterable<String> keys,
) {
  final patched = Map<String, dynamic>.from(data);
  for (final key in keys) {
    if (patched[key] is! String) patched[key] = '';
  }
  return patched;
}
