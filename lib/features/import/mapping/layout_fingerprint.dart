import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';

/// How a new file's header row relates to a remembered layout.
enum LayoutMatch {
  /// Same headers in the same order.
  identical,

  /// Same headers (or every mapped header present) in a different order.
  reordered,

  /// Most headers shared; the mapping needs a quick review.
  partial,

  /// Unrelated layout.
  different,
}

/// Order-sensitive identity of a sheet's header row, built from normalized
/// headers so case, punctuation, digit script and spacing never matter.
class LayoutFingerprint {
  const LayoutFingerprint._(this.headers);

  factory LayoutFingerprint.of(Iterable<String> headers) => LayoutFingerprint._(
    List.unmodifiable(
      headers.map(normalizeHeaderText).where((h) => h.isNotEmpty),
    ),
  );

  /// Normalized headers in sheet order.
  final List<String> headers;

  /// Stable 16-hex-digit hash (stored in `ImportPreset.fingerprint`).
  String get hash => hashOf(headers);

  /// Set overlap in 0..1; the same headers in another order score 0.95.
  double similarity(LayoutFingerprint other) {
    if (_sameOrder(headers, other.headers)) return 1;
    if (_sameMultiset(headers, other.headers)) return 0.95;
    final a = headers.toSet();
    final b = other.headers.toSet();
    final union = a.union(b).length;
    return union == 0 ? 0 : a.intersection(b).length / union;
  }

  LayoutMatch compare(LayoutFingerprint other) {
    if (_sameOrder(headers, other.headers)) return LayoutMatch.identical;
    if (_sameMultiset(headers, other.headers)) return LayoutMatch.reordered;
    return similarity(other) >= 0.5
        ? LayoutMatch.partial
        : LayoutMatch.different;
  }

  static String hashOf(Iterable<String> headers) {
    final text = headers
        .map(normalizeHeaderText)
        .where((h) => h.isNotEmpty)
        .join('\u0001');
    return _fnv(text, 0x811C9DC5) + _fnv(text, 0x5BD1E995);
  }

  /// Relation of a sheet's [headers] to the layout [preset] was saved from.
  /// A matching stored hash is `identical`; otherwise it is `reordered` when
  /// every mapped header is still present, `partial` when at least half are.
  static LayoutMatch compareToPreset(
    ImportPreset preset,
    Iterable<String> headers,
  ) {
    if (preset.fingerprint.isNotEmpty &&
        preset.fingerprint == hashOf(headers)) {
      return LayoutMatch.identical;
    }
    final coverage = presetCoverage(preset, headers);
    if (coverage >= 1) return LayoutMatch.reordered;
    return coverage >= 0.5 ? LayoutMatch.partial : LayoutMatch.different;
  }

  /// Fraction (0..1) of the preset's mapped headers present in [headers].
  static double presetCoverage(ImportPreset preset, Iterable<String> headers) {
    final mapped = preset.mappings.values
        .map(normalizeHeaderText)
        .where((h) => h.isNotEmpty)
        .toSet();
    if (mapped.isEmpty) return 0;
    final present = headers.map(normalizeHeaderText).toSet();
    return mapped.where(present.contains).length / mapped.length;
  }

  /// The preset that best fits [headers]: identical beats reordered beats
  /// partial; ties go to the most recently used. Null when none is related.
  static ImportPreset? bestPreset(
    Iterable<ImportPreset> presets,
    Iterable<String> headers,
  ) {
    ImportPreset? best;
    var bestRank = 0;
    for (final preset in presets) {
      final rank = switch (compareToPreset(preset, headers)) {
        LayoutMatch.identical => 3,
        LayoutMatch.reordered => 2,
        LayoutMatch.partial => 1,
        LayoutMatch.different => 0,
      };
      if (rank == 0) continue;
      if (rank > bestRank || (rank == bestRank && _newer(preset, best))) {
        best = preset;
        bestRank = rank;
      }
    }
    return best;
  }

  static DateTime? _lastTouched(ImportPreset p) =>
      p.lastUsedAt ?? p.updatedAt ?? p.createdAt;

  static bool _newer(ImportPreset a, ImportPreset? b) {
    final aTime = _lastTouched(a);
    final bTime = b == null ? null : _lastTouched(b);
    if (aTime == null) return false;
    return bTime == null || aTime.isAfter(bTime);
  }

  static bool _sameOrder(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _sameMultiset(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    final x = [...a]..sort();
    final y = [...b]..sort();
    return _sameOrder(x, y);
  }

  /// 32-bit FNV-1a over UTF-16 code units; the multiply is split so it stays
  /// exact on the web where integers are 53-bit doubles.
  static String _fnv(String text, int seed) {
    var hash = seed & 0xFFFFFFFF;
    for (final unit in text.codeUnits) {
      hash = _mul32((hash ^ unit) & 0xFFFFFFFF, 0x01000193);
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  static int _mul32(int a, int b) {
    final low = (a * (b & 0xFFFF)) & 0xFFFFFFFF;
    final high = ((a * (b >> 16)) & 0xFFFF) << 16;
    return (low + high) & 0xFFFFFFFF;
  }
}
