import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/services/xlsx_reader.dart';

void main() {
  group('XlsxReader.tryDecode', () {
    test('returns null for non-xlsx bytes instead of throwing', () {
      final garbage = Uint8List.fromList(
        List<int>.generate(64, (i) => i % 256),
      );
      expect(XlsxReader.tryDecode(garbage), isNull);
    });
  });

  group('XlsxReader.resolvedRows', () {
    test('fills a vertically merged cell into the rows below the anchor', () {
      final excel = Excel.createExcel();
      final sheet = excel['Sheet1'];
      sheet.updateCell(CellIndex.indexByString('A1'), TextCellValue('INV-100'));
      sheet.updateCell(CellIndex.indexByString('B1'), TextCellValue('Split'));
      sheet.updateCell(CellIndex.indexByString('B2'), TextCellValue('Window'));
      // Merge A1:A2 (invoice spans two line-item rows).
      sheet.merge(CellIndex.indexByString('A1'), CellIndex.indexByString('A2'));

      final rows = XlsxReader.resolvedRows(sheet);
      expect(rows.length, greaterThanOrEqualTo(2));
      expect(rows[0][0]?.value?.toString(), 'INV-100');
      // Previously-null A2 now carries the anchor invoice number.
      expect(rows[1][0]?.value?.toString(), 'INV-100');
    });

    test('does not overwrite existing values', () {
      final excel = Excel.createExcel();
      final sheet = excel['Sheet1'];
      sheet.updateCell(CellIndex.indexByString('A1'), TextCellValue('keep'));
      sheet.updateCell(CellIndex.indexByString('A2'), TextCellValue('stay'));

      final rows = XlsxReader.resolvedRows(sheet);
      expect(rows[0][0]?.value?.toString(), 'keep');
      expect(rows[1][0]?.value?.toString(), 'stay');
    });
  });

  group('XlsxReader.stringGrid', () {
    test('westernizes digits and trims trailing empty rows', () {
      final excel = Excel.createExcel();
      final sheet = excel['Sheet1'];
      sheet.updateCell(
        CellIndex.indexByString('A1'),
        TextCellValue('\u0661\u0662\u0663'),
      );

      final grid = XlsxReader.stringGrid(sheet);
      expect(grid.isNotEmpty, isTrue);
      expect(grid.first.first, '123');
    });

    test(
      'reports formula cell coordinates without treating them as values',
      () {
        final excel = Excel.createExcel();
        final sheet = excel['Sheet1'];
        sheet.updateCell(
          CellIndex.indexByString('B3'),
          const FormulaCellValue('=1+2'),
        );

        final grid = XlsxReader.readGrid(sheet);

        expect(grid.rows[2][1], '=1+2');
        expect(grid.formulaCells, hasLength(1));
        expect(grid.formulaCells.single.rowIndex, 2);
        expect(grid.formulaCells.single.columnIndex, 1);
      },
    );
  });
}
