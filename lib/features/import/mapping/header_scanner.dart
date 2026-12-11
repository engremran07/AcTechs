import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// Rows of normalized cell strings for every sheet of a workbook. Injectable so
/// the mapping engine never depends on a concrete spreadsheet reader; the
/// import screen adapts `XlsxReader.readSheetNames` / `readSheet` to it.
abstract interface class SheetSource {
  List<String> get sheetNames;

  List<List<String>> rowsOf(String sheetName);

  List<SourceCellPosition> formulaCellsOf(String sheetName);
}

/// A [SheetSource] backed by plain lists (CSV adapters and tests).
class MemorySheetSource implements SheetSource {
  const MemorySheetSource(this.sheets, {this.formulaCells = const {}});

  final Map<String, List<List<String>>> sheets;
  final Map<String, List<SourceCellPosition>> formulaCells;

  @override
  List<String> get sheetNames => sheets.keys.toList(growable: false);

  @override
  List<List<String>> rowsOf(String sheetName) =>
      sheets[sheetName] ?? const <List<String>>[];

  @override
  List<SourceCellPosition> formulaCellsOf(String sheetName) =>
      formulaCells[sheetName] ?? const <SourceCellPosition>[];
}

/// Zero-based worksheet cell coordinate.
class SourceCellPosition {
  const SourceCellPosition({required this.rowIndex, required this.columnIndex});

  final int rowIndex;
  final int columnIndex;
}

/// Scanned workbook results, including sheets that cannot be mapped yet.
class WorkbookScanResult {
  const WorkbookScanResult({
    required this.sheets,
    required this.emptySheetNames,
    required this.sheetsWithoutHeaders,
  });

  final List<ScannedSheet> sheets;
  final List<String> emptySheetNames;
  final List<String> sheetsWithoutHeaders;
}

const Map<String, String> _latinFolds = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ä': 'a',
  'ã': 'a',
  'å': 'a',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'ö': 'o',
  'õ': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
};

final RegExp _invisibleMarks = RegExp(
  '[\u064B-\u065F\u0670\u06D6-\u06ED\u0640'
  '\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]',
);
final RegExp _nonWord = RegExp(r'[^\p{L}\p{N}\s]', unicode: true);
final RegExp _spaces = RegExp(r'\s+');
final RegExp _latinAccents = RegExp('[àáâäãåçèéêëìíîïñòóôöõùúûüýÿ]');

/// Canonical comparison form of a header or vocabulary word: lower-case,
/// Western digits, no punctuation/diacritics/tatweel, one space between
/// words, and the common Arabic/Urdu letter variants unified
/// (ي ى ی ے, ك ک, ه ة ہ ھ, أ إ آ).
String normalizeHeaderText(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  var text = NumeralNormalizer.toWesternDigits(raw).toLowerCase();
  text = text.replaceAll(_invisibleMarks, '');
  text = text.replaceAllMapped(
    _latinAccents,
    (m) => _latinFolds[m[0]] ?? m[0]!,
  );
  final folded = StringBuffer();
  for (final rune in text.runes) {
    folded.writeCharCode(_foldLetter(rune));
  }
  return folded
      .toString()
      .replaceAll(_nonWord, ' ')
      .replaceAll(_spaces, ' ')
      .trim();
}

int _foldLetter(int rune) {
  switch (rune) {
    case 0x0649: // ى
    case 0x06CC: // ی
    case 0x06D2: // ے
    case 0x06D3: // ۓ
      return 0x064A; // ي
    case 0x06A9: // ک
      return 0x0643; // ك
    case 0x0629: // ة
    case 0x06C1: // ہ
    case 0x06BE: // ھ
    case 0x06D5: // ە
    case 0x06C3: // ۃ
      return 0x0647; // ه
    case 0x0623: // أ
    case 0x0625: // إ
    case 0x0622: // آ
    case 0x0671: // ٱ
      return 0x0627; // ا
    default:
      return rune;
  }
}

/// Spreadsheet column letters: 0 → A, 25 → Z, 26 → AA.
String columnLetter(int index) {
  var n = index;
  final letters = <String>[];
  do {
    letters.add(String.fromCharCode(65 + n % 26));
    n = n ~/ 26 - 1;
  } while (n >= 0);
  return letters.reversed.join();
}

/// Header shown for a column whose header cell is blank, e.g. `Column C`.
String fallbackHeader(int index) => 'Column ${columnLetter(index)}';

final RegExp _fallbackHeaderPattern = RegExp(r'^column [a-z]{1,3}$');

/// True for headers produced by [fallbackHeader] (blank source header).
bool isFallbackHeader(String header) =>
    _fallbackHeaderPattern.hasMatch(normalizeHeaderText(header));

/// Zero-based column index of a `Column X` fallback header, else null.
int? fallbackHeaderIndex(String header) {
  final text = normalizeHeaderText(header);
  if (!_fallbackHeaderPattern.hasMatch(text)) return null;
  var index = 0;
  for (final unit in text.substring(7).toUpperCase().codeUnits) {
    index = index * 26 + (unit - 64);
  }
  return index - 1;
}

String cleanCell(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  return raw
      .replaceAll(RegExp('[\u00A0\u2007\u202F]'), ' ')
      .replaceAll(RegExp('[\u200B\u200C\u200D\uFEFF]'), '')
      .replaceAll(_spaces, ' ')
      .trim();
}

/// One worksheet after header detection.
class ScannedSheet {
  const ScannedSheet({
    required this.sheetName,
    required this.headerRowIndex,
    required this.headers,
    required this.sampleRows,
    required this.totalRows,
    this.formulaCells = const <SourceCellPosition>[],
    this.repeatedHeaderRows = const <int>[],
    this.rowsWithExtraValues = const <int>[],
    this.rows = const <List<String>>[],
  });

  final String sheetName;

  /// Zero-based index of the header row inside [rows].
  final int headerRowIndex;

  /// One unique, non-empty label per column (blank → `Column C`, repeats →
  /// `Split (2)`).
  final List<String> headers;

  /// First (up to 5) non-empty data rows, padded to [headers] width.
  final List<List<String>> sampleRows;

  /// Number of non-empty data rows below the header.
  final int totalRows;

  /// Formula/error cells, by zero-based worksheet coordinates.
  final List<SourceCellPosition> formulaCells;

  /// 1-based data-row numbers that repeat the detected header.
  final List<int> repeatedHeaderRows;

  /// 1-based data-row numbers with non-empty values beyond detected headers.
  final List<int> rowsWithExtraValues;

  /// Every raw row of the sheet (banner rows included).
  final List<List<String>> rows;

  /// Sheet row number (1-based) of the first data row.
  int get firstDataRowNumber => headerRowIndex + 2;

  /// Raw rows below the header (blank rows included, so index math with
  /// [firstDataRowNumber] stays exact).
  List<List<String>> get dataRows => headerRowIndex + 1 >= rows.length
      ? const <List<String>>[]
      : rows.sublist(headerRowIndex + 1);
}

/// Finds the header row of each sheet and prepares it for column matching.
class HeaderScanner {
  const HeaderScanner({this.maxHeaderSearchRows = 30, this.sampleCount = 5});

  final int maxHeaderSearchRows;
  final int sampleCount;

  static final RegExp _numericLike = RegExp(r'^[\d\s.,:/\-+%]+$');

  /// Every sheet that has a detectable header row, in workbook order.
  List<ScannedSheet> scanAll(SheetSource source) => scanWorkbook(source).sheets;

  /// Scans every worksheet and accounts for empty/unrecognized sheets.
  WorkbookScanResult scanWorkbook(SheetSource source) {
    final sheets = <ScannedSheet>[];
    final emptySheetNames = <String>[];
    final sheetsWithoutHeaders = <String>[];
    for (final name in source.sheetNames) {
      final rows = source.rowsOf(name);
      if (rows.isEmpty || rows.every(_isBlankRow)) {
        emptySheetNames.add(name);
        continue;
      }
      final sheet = scan(name, rows, formulaCells: source.formulaCellsOf(name));
      if (sheet == null) {
        sheetsWithoutHeaders.add(name);
      } else {
        sheets.add(sheet);
      }
    }
    return WorkbookScanResult(
      sheets: List.unmodifiable(sheets),
      emptySheetNames: List.unmodifiable(emptySheetNames),
      sheetsWithoutHeaders: List.unmodifiable(sheetsWithoutHeaders),
    );
  }

  /// Scans [rows]; [headerRowIndex] (zero-based) overrides detection. Returns
  /// null when no header row can be found.
  ScannedSheet? scan(
    String sheetName,
    List<List<String>> rows, {
    int? headerRowIndex,
    List<SourceCellPosition> formulaCells = const <SourceCellPosition>[],
  }) {
    final index = headerRowIndex != null
        ? (headerRowIndex >= 0 && headerRowIndex < rows.length
              ? headerRowIndex
              : null)
        : detectHeaderRow(rows);
    if (index == null) return null;

    final data = rows.sublist(index + 1);
    final nonEmpty = data.where((r) => !_isBlankRow(r)).toList();

    var width = 0;
    for (final row in [rows[index], ...nonEmpty.take(300)]) {
      for (var c = row.length - 1; c >= width; c--) {
        if (cleanCell(row[c]).isNotEmpty) {
          width = c + 1;
          break;
        }
      }
    }
    if (width == 0) return null;

    final headers = _buildHeaders(rows[index], width);
    final repeatedHeaderRows = <int>[
      for (var i = index + 1; i < rows.length; i++)
        if (_isRepeatedHeader(rows[index], rows[i])) i + 1,
    ];
    final rowsWithExtraValues = <int>[
      for (var i = index + 1; i < rows.length; i++)
        if (rows[i].asMap().entries.any(
          (entry) => entry.key >= width && cleanCell(entry.value).isNotEmpty,
        ))
          i + 1,
    ];
    final samples = nonEmpty
        .take(sampleCount)
        .map((r) => [for (var c = 0; c < width; c++) _cellAt(r, c)])
        .toList(growable: false);

    return ScannedSheet(
      sheetName: sheetName,
      headerRowIndex: index,
      headers: headers,
      sampleRows: samples,
      totalRows: nonEmpty.length,
      formulaCells: List.unmodifiable(formulaCells),
      repeatedHeaderRows: List.unmodifiable(repeatedHeaderRows),
      rowsWithExtraValues: List.unmodifiable(rowsWithExtraValues),
      rows: rows,
    );
  }

  bool _isRepeatedHeader(List<String> header, List<String> candidate) {
    var nonEmptyHeaders = 0;
    for (var c = 0; c < header.length; c++) {
      final expected = c < header.length ? cleanCell(header[c]) : '';
      final actual = c < candidate.length ? cleanCell(candidate[c]) : '';
      if (expected.isEmpty && actual.isEmpty) continue;
      if (expected.isEmpty || actual.isEmpty) return false;
      nonEmptyHeaders++;
      if (normalizeHeaderText(expected) != normalizeHeaderText(actual)) {
        return false;
      }
    }
    return nonEmptyHeaders >= 3;
  }

  /// First row with at least three distinct text cells that is followed by a
  /// data-like row. A banner/title row (few cells) is skipped, and when the
  /// next row is an even wider text row it wins (the banner carried labels).
  int? detectHeaderRow(List<List<String>> rows) {
    final limit = rows.length < maxHeaderSearchRows
        ? rows.length
        : maxHeaderSearchRows;
    for (var i = 0; i < limit; i++) {
      if (!_isHeaderCandidate(rows[i]) || !_hasDataBelow(rows, i)) continue;
      final next = _nextNonBlank(rows, i + 1);
      if (next != null &&
          _isHeaderCandidate(rows[next]) &&
          _distinctTextCount(rows[next]) > _distinctTextCount(rows[i]) &&
          _hasDataBelow(rows, next)) {
        return next;
      }
      return i;
    }
    return null;
  }

  List<String> _buildHeaders(List<String> headerRow, int width) {
    final seen = <String, int>{};
    final headers = <String>[];
    for (var c = 0; c < width; c++) {
      var text = _cellAt(headerRow, c);
      if (text.isEmpty) text = fallbackHeader(c);
      final key = normalizeHeaderText(text);
      final count = (seen[key] ?? 0) + 1;
      seen[key] = count;
      headers.add(count == 1 ? text : '$text ($count)');
    }
    return headers;
  }

  String _cellAt(List<String> row, int index) =>
      index < row.length ? cleanCell(row[index]) : '';

  bool _isBlankRow(List<String> row) => row.every((c) => cleanCell(c).isEmpty);

  bool _isTextCell(String cell) {
    final text = cleanCell(cell);
    if (text.isEmpty) return false;
    return !_numericLike.hasMatch(NumeralNormalizer.toWesternDigits(text));
  }

  int _distinctTextCount(List<String> row) => row
      .where(_isTextCell)
      .map(normalizeHeaderText)
      .where((t) => t.isNotEmpty)
      .toSet()
      .length;

  bool _isHeaderCandidate(List<String> row) {
    if (_distinctTextCount(row) < 3) return false;
    final filled = row.where((c) => cleanCell(c).isNotEmpty).length;
    final text = row.where(_isTextCell).length;
    return text * 10 >= filled * 6;
  }

  int? _nextNonBlank(List<List<String>> rows, int from) {
    for (var i = from; i < rows.length; i++) {
      if (!_isBlankRow(rows[i])) return i;
    }
    return null;
  }

  bool _hasDataBelow(List<List<String>> rows, int index) {
    var seen = 0;
    for (var i = index + 1; i < rows.length && seen < 5; i++) {
      if (_isBlankRow(rows[i])) continue;
      seen++;
      if (rows[i].where((c) => cleanCell(c).isNotEmpty).length >= 2) {
        return true;
      }
    }
    return false;
  }
}
