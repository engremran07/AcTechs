import 'dart:typed_data';

import 'package:excel/excel.dart' as excel_pkg;

import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// Defensive reader on top of the `excel` package.
///
/// Adds capabilities the raw package lacks for real-world company
/// workbooks:
///
/// 1. **Resilient decode** — [tryDecode] returns `null` for corrupt,
///    truncated or password-protected files instead of throwing inside a
///    compute isolate (which would surface as an opaque crash).
/// 2. **Merged-cell recovery** — [resolvedRows] propagates a merged region's
///    anchor value into every spanned cell, so vertically-merged invoice
///    numbers no longer vanish on line-item rows and horizontally-merged
///    headers are readable from any column they cover.
/// 3. **Westernized grid** — [stringGrid] converts a sheet to trimmed,
///    Western-digit strings (Arabic/Urdu/Persian numerals normalised) with
///    trailing empty rows and columns removed.
/// 4. **Guard rails and sheet access** — [readSheetNames] / [readSheet] expose
///    sheets by name with row/column limits, typed [XlsxReadException]
///    failures and a [SheetPreview] with a detected header row.
class XlsxReader {
  XlsxReader._();

  /// Hard limits protecting the UI isolate from pathological workbooks.
  /// A sheet with non-empty content beyond these bounds is rejected with
  /// [XlsxReadFailure.tooManyRows] / [XlsxReadFailure.tooManyColumns];
  /// formatted-but-empty cells past the bounds are ignored.
  static const int maxRows = 20000;
  static const int maxColumns = 200;

  /// Default number of rows kept in a [SheetPreview].
  static const int defaultPreviewRows = 15;

  /// How many leading rows [detectHeaderRow] inspects.
  static const int headerScanRows = 50;

  /// Decodes [bytes] into a workbook, returning `null` when the file cannot be
  /// read rather than throwing.
  static excel_pkg.Excel? tryDecode(Uint8List bytes) {
    try {
      return excel_pkg.Excel.decodeBytes(bytes);
    } catch (_) {
      return null;
    }
  }

  /// Names of every sheet in [bytes], in workbook order (empty sheets
  /// included). Throws [XlsxReadException] when the file cannot be decoded.
  static List<String> readSheetNames(Uint8List bytes) {
    return List<String>.unmodifiable(_decodeOrThrow(bytes).sheets.keys);
  }

  /// Reads sheet [name] as rectangular rows of trimmed Western-digit strings
  /// (merged cells resolved) together with a [SheetPreview].
  ///
  /// An empty sheet yields no rows and a preview with `headerRowIndex == -1`.
  /// Throws [XlsxReadException] for undecodable files, unknown sheets, or
  /// sheets beyond [maxRows]/[maxColumns].
  static SheetData readSheet(
    Uint8List bytes,
    String name, {
    int previewRows = defaultPreviewRows,
  }) {
    final workbook = _decodeOrThrow(bytes);
    final sheet = workbook.sheets[name];
    if (sheet == null) {
      throw XlsxReadException(XlsxReadFailure.sheetNotFound, 'Sheet "$name"');
    }
    final grid = stringGrid(sheet);
    final width = grid.fold<int>(0, (m, r) => r.length > m ? r.length : m);
    final rows = [
      for (final row in grid)
        [...row, for (var i = row.length; i < width; i++) ''],
    ];
    return SheetData(
      name: name,
      rows: rows,
      preview: buildPreview(name, rows, previewRows: previewRows),
    );
  }

  /// Builds a [SheetPreview] from already-normalized [rows].
  static SheetPreview buildPreview(
    String sheetName,
    List<List<String>> rows, {
    int previewRows = defaultPreviewRows,
  }) {
    final count = previewRows < 0 ? 0 : previewRows;
    return SheetPreview(
      sheetName: sheetName,
      rows: [for (final row in rows.take(count)) List<String>.of(row)],
      headerRowIndex: detectHeaderRow(rows),
      totalRows: rows.length,
      totalColumns: rows.fold<int>(0, (m, r) => r.length > m ? r.length : m),
    );
  }

  /// Index of the first row (within the first [headerScanRows]) holding at
  /// least three non-empty, distinct, non-numeric text cells, or `-1`.
  static int detectHeaderRow(List<List<String>> rows) {
    final limit = rows.length < headerScanRows ? rows.length : headerScanRows;
    for (var i = 0; i < limit; i++) {
      final distinct = <String>{};
      for (final cell in rows[i]) {
        final text = cell.trim();
        if (text.isEmpty || double.tryParse(text) != null) continue;
        distinct.add(text.toLowerCase());
      }
      if (distinct.length >= 3) return i;
    }
    return -1;
  }

  static excel_pkg.Excel _decodeOrThrow(Uint8List bytes) {
    final workbook = tryDecode(bytes);
    if (workbook == null) {
      throw const XlsxReadException(
        XlsxReadFailure.unreadable,
        'The workbook could not be decoded',
      );
    }
    return workbook;
  }

  /// Returns the rows of [sheet] with every merged region filled from its
  /// anchor (top-left) cell.
  ///
  /// Only previously-`null` spanned cells are populated; cells that already
  /// hold a value are never overwritten. The original [excel_pkg.Data] objects
  /// are reused so downstream typed reads (numbers, dates) keep working.
  static List<List<excel_pkg.Data?>> resolvedRows(excel_pkg.Sheet sheet) {
    final rows = sheet.rows;
    if (rows.isEmpty) return rows;

    // Mutable copy so we can fill spanned cells without mutating package state.
    final grid = [for (final row in rows) List<excel_pkg.Data?>.from(row)];

    for (final span in sheet.spannedItems) {
      final bounds = _spanBounds(span);
      if (bounds == null) continue;
      final (startRow, startCol, endRow, endCol) = bounds;
      if (startRow < 0 || startRow >= grid.length) continue;
      final anchorRow = grid[startRow];
      if (startCol < 0 || startCol >= anchorRow.length) continue;
      final anchor = anchorRow[startCol];
      if (anchor == null) continue;

      for (var r = startRow; r <= endRow && r < grid.length; r++) {
        final cols = grid[r];
        for (var c = startCol; c <= endCol && c < cols.length; c++) {
          if (r == startRow && c == startCol) continue;
          cols[c] ??= anchor;
        }
      }
    }

    return grid;
  }

  /// Parses a span range such as `A1:C3` into 0-based
  /// `(startRow, startCol, endRow, endCol)`. Returns `null` when the range is
  /// malformed.
  static (int, int, int, int)? _spanBounds(String span) {
    final parts = span.split(':');
    if (parts.isEmpty) return null;
    try {
      final start = excel_pkg.CellIndex.indexByString(parts.first.trim());
      final end = parts.length > 1
          ? excel_pkg.CellIndex.indexByString(parts[1].trim())
          : start;
      final startRow = start.rowIndex < end.rowIndex
          ? start.rowIndex
          : end.rowIndex;
      final endRow = start.rowIndex < end.rowIndex
          ? end.rowIndex
          : start.rowIndex;
      final startCol = start.columnIndex < end.columnIndex
          ? start.columnIndex
          : end.columnIndex;
      final endCol = start.columnIndex < end.columnIndex
          ? end.columnIndex
          : start.columnIndex;
      return (startRow, startCol, endRow, endCol);
    } catch (_) {
      return null;
    }
  }

  /// Converts [sheet] to a trimmed grid of Western-digit strings, with
  /// merged cells resolved and trailing empty rows/columns dropped.
  ///
  /// Throws [XlsxReadException] when non-empty content lies beyond
  /// [maxRows] rows or [maxColumns] columns.
  static List<List<String>> stringGrid(
    excel_pkg.Sheet sheet, {
    int maxRows = XlsxReader.maxRows,
    int maxColumns = XlsxReader.maxColumns,
  }) => readGrid(sheet, maxRows: maxRows, maxColumns: maxColumns).rows;

  /// Converts [sheet] to normalized rows and records formula-derived cells.
  ///
  /// Formula values are not calculated by this reader. Callers must not treat
  /// them as verified source values.
  static XlsxGrid readGrid(
    excel_pkg.Sheet sheet, {
    int maxRows = XlsxReader.maxRows,
    int maxColumns = XlsxReader.maxColumns,
  }) {
    final resolved = resolvedRows(sheet);
    final grid = <List<String>>[];
    final formulaCells = <XlsxCellPosition>[];
    for (var r = 0; r < resolved.length; r++) {
      final row = resolved[r];
      final cells = <String>[];
      for (var c = 0; c < row.length; c++) {
        final value = row[c]?.value;
        if (value is excel_pkg.FormulaCellValue) {
          formulaCells.add(XlsxCellPosition(rowIndex: r, columnIndex: c));
        }
        final text = NumeralNormalizer.normalizeForDisplay(
          value?.toString().trim() ?? '',
        );
        if (text.isNotEmpty) {
          if (r >= maxRows) {
            throw XlsxReadException(
              XlsxReadFailure.tooManyRows,
              'More than $maxRows rows',
            );
          }
          if (c >= maxColumns) {
            throw XlsxReadException(
              XlsxReadFailure.tooManyColumns,
              'More than $maxColumns columns',
            );
          }
        }
        if (r < maxRows && c < maxColumns) cells.add(text);
      }
      if (r < maxRows) grid.add(cells);
    }
    _trimTrailingEmpty(grid);
    return XlsxGrid(rows: grid, formulaCells: formulaCells);
  }

  static void _trimTrailingEmpty(List<List<String>> grid) {
    while (grid.isNotEmpty && grid.last.every((c) => c.isEmpty)) {
      grid.removeLast();
    }
    if (grid.isEmpty) return;
    var maxLen = 0;
    for (final row in grid) {
      var len = row.length;
      while (len > 0 && row[len - 1].isEmpty) {
        len--;
      }
      if (len > maxLen) maxLen = len;
    }
    for (final row in grid) {
      if (row.length > maxLen) {
        row.removeRange(maxLen, row.length);
      }
    }
  }
}

/// Zero-based source position of a formula-derived cell.
class XlsxCellPosition {
  const XlsxCellPosition({required this.rowIndex, required this.columnIndex});

  final int rowIndex;
  final int columnIndex;
}

/// Normalized workbook rows plus cells whose values are not calculated.
class XlsxGrid {
  XlsxGrid({required this.rows, required List<XlsxCellPosition> formulaCells})
    : formulaCells = List.unmodifiable(formulaCells);

  final List<List<String>> rows;
  final List<XlsxCellPosition> formulaCells;
}

/// Why an [XlsxReader] call failed.
enum XlsxReadFailure { unreadable, sheetNotFound, tooManyRows, tooManyColumns }

/// Thrown by [XlsxReader.readSheetNames]/[XlsxReader.readSheet] and by
/// [XlsxReader.stringGrid] guard rails. Callers map [failure] to a localized
/// message; [detail] is diagnostic only and must not be shown to the user.
class XlsxReadException implements Exception {
  const XlsxReadException(this.failure, [this.detail = '']);

  final XlsxReadFailure failure;
  final String detail;

  @override
  String toString() => 'XlsxReadException($failure): $detail';
}

/// First rows of a sheet plus a guess of where the header row is.
class SheetPreview {
  const SheetPreview({
    required this.sheetName,
    required this.rows,
    required this.headerRowIndex,
    required this.totalRows,
    required this.totalColumns,
  });

  final String sheetName;

  /// The first N rows (normalized strings).
  final List<List<String>> rows;

  /// Index of the detected header row within the whole sheet, or `-1`.
  final int headerRowIndex;

  /// Row/column counts of the whole sheet after trimming empty edges.
  final int totalRows;
  final int totalColumns;

  bool get isEmpty => totalRows == 0;
  bool get hasHeader => headerRowIndex >= 0;
}

/// A fully read sheet: rectangular normalized rows plus its [SheetPreview].
class SheetData {
  const SheetData({
    required this.name,
    required this.rows,
    required this.preview,
  });

  final String name;
  final List<List<String>> rows;
  final SheetPreview preview;
}
