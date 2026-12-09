import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';
import 'package:ac_techs/features/import/mapping/row_parser.dart';

/// Machine codes for why a column was suggested; the UI maps them to
/// `importMatchReason<Name>` strings.
class ColumnMatchReason {
  ColumnMatchReason._();

  static const String preset = 'preset';
  static const String exact = 'exact';
  static const String similar = 'similar';
  static const String content = 'content';
  static const String position = 'position';
  static const String none = 'none';
}

class ColumnSuggestion {
  const ColumnSuggestion({
    this.field,
    this.score = 0,
    this.reason = ColumnMatchReason.none,
    this.fromPreset = false,
  });

  /// Null when no field reached the matcher's threshold.
  final ImportField? field;
  final double score;
  final String reason;
  final bool fromPreset;

  @override
  String toString() => 'ColumnSuggestion(${field?.key}, $score, $reason)';
}

/// Suggests which [ImportField] each spreadsheet column holds, from the header
/// text (English/Arabic/Urdu synonyms, fuzzy), the sample content, and a
/// remembered [ImportPreset]. Every field goes to at most one column.
class ColumnMatcher {
  const ColumnMatcher({this.threshold = defaultThreshold});

  static const double defaultThreshold = 0.55;

  final double threshold;

  static final Map<ImportField, List<String>> _synonyms = {
    for (final field in ImportField.values)
      field: {
        for (final s in field.synonyms) normalizeHeaderText(s),
      }.where((s) => s.isNotEmpty).toList(growable: false),
  };

  static const Set<ImportField> _countFields = {
    ImportField.splitUnits,
    ImportField.windowUnits,
    ImportField.freestandingUnits,
    ImportField.cassetteUnits,
    ImportField.ductUnits,
    ImportField.uninstallUnits,
    ImportField.totalUnits,
    ImportField.bracketCount,
  };

  Map<int, ColumnSuggestion> suggest(
    List<String> headers, {
    ImportPreset? preset,
    List<List<String>> sampleRows = const [],
  }) {
    final normalized = [for (final h in headers) normalizeHeaderText(h)];
    final values = _columnValues(headers.length, sampleRows);
    final result = <int, ColumnSuggestion>{};
    final claimed = <ImportField>{};

    if (preset != null) {
      _applyPreset(preset, headers, normalized, result, claimed);
    }

    final candidates = <_Candidate>[];
    final rejected = <int, double>{};
    for (var c = 0; c < headers.length; c++) {
      if (result.containsKey(c)) continue;
      for (final field in ImportField.values) {
        if (claimed.contains(field)) continue;
        final candidate = _score(c, normalized[c], field, values[c]);
        if (candidate.score >= threshold) {
          candidates.add(candidate);
        } else if (candidate.score > (rejected[c] ?? 0)) {
          rejected[c] = candidate.score;
        }
      }
    }
    candidates.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      final byColumn = a.column.compareTo(b.column);
      return byColumn != 0 ? byColumn : a.field.index.compareTo(b.field.index);
    });
    for (final candidate in candidates) {
      if (result.containsKey(candidate.column) ||
          claimed.contains(candidate.field)) {
        continue;
      }
      result[candidate.column] = ColumnSuggestion(
        field: candidate.field,
        score: candidate.score,
        reason: candidate.reason,
      );
      claimed.add(candidate.field);
    }

    _guessSplitByPosition(headers, values, result, claimed);

    return {
      for (var c = 0; c < headers.length; c++)
        c: result[c] ?? ColumnSuggestion(score: rejected[c] ?? 0),
    };
  }

  List<List<String>> _columnValues(int width, List<List<String>> sampleRows) {
    return [
      for (var c = 0; c < width; c++)
        [
          for (final row in sampleRows)
            if (c < row.length && !ImportValueParsers.isBlankCell(row[c]))
              cleanCell(row[c]),
        ],
    ];
  }

  void _applyPreset(
    ImportPreset preset,
    List<String> headers,
    List<String> normalized,
    Map<int, ColumnSuggestion> result,
    Set<ImportField> claimed,
  ) {
    ColumnSuggestion fromPreset(ImportField field, double score) =>
        ColumnSuggestion(
          field: field,
          score: score,
          reason: ColumnMatchReason.preset,
          fromPreset: true,
        );

    // By header text first (exact), so a reordered file keeps its mapping.
    final pending = <ImportField, String>{};
    for (final entry in preset.mappings.entries) {
      final field = ImportField.fromKey(entry.key);
      if (field == null || claimed.contains(field)) continue;
      final target = normalizeHeaderText(entry.value);
      if (target.isEmpty) continue;
      final column = normalized.indexOf(target);
      if (column >= 0 && !result.containsKey(column)) {
        result[column] = fromPreset(field, 1);
        claimed.add(field);
      } else {
        pending[field] = entry.value;
      }
    }

    // Then a near-identical header (typo / trailing note), then the stored
    // column position of a blank-header column ("Column C").
    for (final entry in pending.entries) {
      final target = normalizeHeaderText(entry.value);
      var bestColumn = -1;
      var best = 0.0;
      for (var c = 0; c < headers.length; c++) {
        if (result.containsKey(c)) continue;
        final ratio = _levenshteinRatio(target, normalized[c]);
        if (ratio > best) {
          best = ratio;
          bestColumn = c;
        }
      }
      if (bestColumn >= 0 && best >= 0.85) {
        result[bestColumn] = fromPreset(entry.key, 0.9);
        claimed.add(entry.key);
        continue;
      }
      final stored = fallbackHeaderIndex(entry.value);
      if (stored != null &&
          stored < headers.length &&
          !result.containsKey(stored) &&
          isFallbackHeader(headers[stored])) {
        result[stored] = fromPreset(entry.key, 0.9);
        claimed.add(entry.key);
      }
    }
  }

  _Candidate _score(
    int column,
    String header,
    ImportField field,
    List<String> values,
  ) {
    final headerScore = _headerScore(header, field);
    final sniff = _sniff(field, values);
    if (headerScore >= threshold) {
      var score = headerScore;
      if (_contradicts(field, values)) score *= 0.6;
      return _Candidate(
        column,
        field,
        score,
        headerScore >= 1 ? ColumnMatchReason.exact : ColumnMatchReason.similar,
      );
    }
    return _Candidate(
      column,
      field,
      sniff > headerScore ? sniff : headerScore,
      sniff > headerScore ? ColumnMatchReason.content : ColumnMatchReason.none,
    );
  }

  double _headerScore(String header, ImportField field) {
    if (header.isEmpty || isFallbackHeader(header)) return 0;
    final headerTokens = header.split(' ').toSet();
    var best = 0.0;
    for (final synonym in _synonyms[field]!) {
      if (synonym == header) return 1;
      var score = 0.0;
      if (' $header '.contains(' $synonym ')) {
        score = 0.5 + 0.4 * synonym.length / header.length;
      } else if (' $synonym '.contains(' $header ')) {
        score = 0.4 + 0.4 * header.length / synonym.length;
      }
      final synonymTokens = synonym.split(' ').toSet();
      final shared = headerTokens.intersection(synonymTokens).length;
      final union = headerTokens.union(synonymTokens).length;
      final jaccard = union == 0 ? 0.0 : shared / union;
      if (jaccard * 0.95 > score) score = jaccard * 0.95;
      if (header.length >= 4 && synonym.length >= 4) {
        final ratio = _levenshteinRatio(header, synonym);
        if (ratio >= 0.7 && ratio * 0.95 > score) score = ratio * 0.95;
      }
      if (score > best) best = score;
    }
    return best > 0.95 ? 0.95 : best;
  }

  /// Strength (≤ 0.6) of the evidence that [values] hold [field].
  double _sniff(ImportField field, List<String> values) {
    if (values.isEmpty) return 0;
    double ratio(bool Function(String) test) =>
        values.where(test).length / values.length;
    switch (field) {
      case ImportField.date:
        return ratio(_isDate) >= 0.8 ? 0.6 : 0;
      case ImportField.clientContact:
        return ratio((v) => ImportValueParsers.parsePhone(v) != null) >= 0.8
            ? 0.58
            : 0;
      case ImportField.status:
        return ratio((v) => ImportValueParsers.parseStatus(v) != null) >= 0.8
            ? 0.58
            : 0;
      case ImportField.paymentStatus:
        return ratio((v) => ImportValueParsers.parsePayment(v) != null) >= 0.8
            ? 0.57
            : 0;
      default:
        return 0;
    }
  }

  bool _contradicts(ImportField field, List<String> values) {
    if (values.length < 2) return false;
    if (field == ImportField.date) {
      return values.where(_isDate).length / values.length < 0.3;
    }
    if (_countFields.contains(field)) {
      final numeric = values
          .where((v) => !ImportValueParsers.parseCount(v).invalid)
          .length;
      return numeric / values.length < 0.5;
    }
    return false;
  }

  bool _isDate(String value) {
    final parsed = ImportValueParsers.parseDate(value, allowSerial: false);
    return parsed.value != null;
  }

  /// A blank-header column of small whole numbers sitting left of the window
  /// column is the split-units column (a common layout where the first unit
  /// column has no title).
  void _guessSplitByPosition(
    List<String> headers,
    List<List<String>> values,
    Map<int, ColumnSuggestion> result,
    Set<ImportField> claimed,
  ) {
    if (claimed.contains(ImportField.splitUnits)) return;
    final window = result.entries
        .where((e) => e.value.field == ImportField.windowUnits)
        .map((e) => e.key)
        .firstOrNull;
    if (window == null) return;
    for (var c = window - 1; c >= 0; c--) {
      if (result.containsKey(c) || !isFallbackHeader(headers[c])) continue;
      final cells = values[c];
      final smallInts =
          cells.isNotEmpty &&
          cells.every((v) {
            final n = ImportValueParsers.parseCount(v);
            return !n.invalid && n.value != null && n.value! < 100;
          });
      if (!smallInts) continue;
      result[c] = const ColumnSuggestion(
        field: ImportField.splitUnits,
        score: 0.6,
        reason: ColumnMatchReason.position,
      );
      claimed.add(ImportField.splitUnits);
      return;
    }
  }

  /// Column → field map ready for the validator/row parser.
  static Map<int, ImportField?> toMapping(
    Map<int, ColumnSuggestion> suggestions,
  ) => {for (final e in suggestions.entries) e.key: e.value.field};

  /// `ImportPreset.mappings` content (field key → source header) for the
  /// confirmed [mapping]; unmapped columns are left out.
  static Map<String, String> presetMappings(
    List<String> headers,
    Map<int, ImportField?> mapping,
  ) {
    final result = <String, String>{};
    final columns = mapping.keys.toList()..sort();
    for (final column in columns) {
      final field = mapping[column];
      if (field == null || column < 0 || column >= headers.length) continue;
      result.putIfAbsent(field.key, () => headers[column]);
    }
    return result;
  }
}

class _Candidate {
  const _Candidate(this.column, this.field, this.score, this.reason);

  final int column;
  final ImportField field;
  final double score;
  final String reason;
}

double _levenshteinRatio(String a, String b) {
  if (a == b) return 1;
  if (a.isEmpty || b.isEmpty) return 0;
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      var best = previous[j - 1] + cost;
      if (previous[j] + 1 < best) best = previous[j] + 1;
      if (current[j - 1] + 1 < best) best = current[j - 1] + 1;
      current[j] = best;
    }
    previous = current;
  }
  final longest = a.length > b.length ? a.length : b.length;
  return 1 - previous[b.length] / longest;
}
