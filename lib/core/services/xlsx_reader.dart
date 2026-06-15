import 'dart:typed_data';

import 'package:excel/excel.dart' as excel_pkg;

import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// Defensive reader on top of the `excel` package.
///
/// Adds three capabilities the raw package lacks for real-world company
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
class XlsxReader {
  XlsxReader._();

  /// Decodes [bytes] into a workbook, returning `null` when the file cannot be
  /// read rather than throwing.
  static excel_pkg.Excel? tryDecode(Uint8List bytes) {
    try {
      return excel_pkg.Excel.decodeBytes(bytes);
    } catch (_) {
      return null;
    }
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
    final grid = [
      for (final row in rows) List<excel_pkg.Data?>.from(row),
    ];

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
  static List<List<String>> stringGrid(excel_pkg.Sheet sheet) {
    final resolved = resolvedRows(sheet);
    final grid = <List<String>>[];
    for (final row in resolved) {
      final cells = [
        for (final cell in row)
          NumeralNormalizer.normalizeForDisplay(
            cell?.value?.toString().trim() ?? '',
          ),
      ];
      grid.add(cells);
    }
    _trimTrailingEmpty(grid);
    return grid;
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
