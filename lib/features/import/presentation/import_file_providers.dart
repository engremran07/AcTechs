import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/services/xlsx_reader.dart';
import 'package:ac_techs/core/utils/picked_file_bytes.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';

/// A picked workbook: display name plus its raw bytes.
class PickedExcelFile {
  const PickedExcelFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Opens the platform picker for one `.xlsx`/`.xls` file; null on cancel.
typedef ExcelFilePicker = Future<PickedExcelFile?> Function();

/// Decodes a workbook into scanned sheets and diagnostic counts.
/// Throws [XlsxReadException] for unreadable or oversized files.
typedef WorkbookScanner = Future<WorkbookScanResult> Function(Uint8List bytes);

/// Injectable so widget tests never open a native dialog.
final excelFilePickerProvider = Provider<ExcelFilePicker>(
  (ref) => _pickExcelFile,
);

/// Injectable so widget tests can feed in-memory sheets.
final workbookScannerProvider = Provider<WorkbookScanner>(
  (ref) => _scanWorkbook,
);

Future<PickedExcelFile?> _pickExcelFile() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['xlsx', 'xls'],
  );
  if (file == null) return null;
  final bytes = await loadPickedFileBytes(file);
  await cleanupPickedFile(file);
  if (bytes == null) return null;
  return PickedExcelFile(name: file.name, bytes: bytes);
}

Future<WorkbookScanResult> _scanWorkbook(Uint8List bytes) async {
  final workbook = XlsxReader.tryDecode(bytes);
  if (workbook == null) {
    throw const XlsxReadException(XlsxReadFailure.unreadable);
  }
  final sheets = <String, List<List<String>>>{};
  final formulaCells = <String, List<SourceCellPosition>>{};
  for (final entry in workbook.sheets.entries) {
    final grid = XlsxReader.readGrid(entry.value);
    sheets[entry.key] = grid.rows;
    formulaCells[entry.key] = [
      for (final cell in grid.formulaCells)
        SourceCellPosition(
          rowIndex: cell.rowIndex,
          columnIndex: cell.columnIndex,
        ),
    ];
  }
  return const HeaderScanner().scanWorkbook(
    MemorySheetSource(sheets, formulaCells: formulaCells),
  );
}
