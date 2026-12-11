import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/features/import/mapping/header_scanner.dart';

import '../fixtures.dart';

void main() {
  const scanner = HeaderScanner();

  group('header detection', () {
    test('skips banner and title rows above the header', () {
      final sheet = scanner.scan('A', companyASheet())!;

      expect(sheet.headerRowIndex, 3);
      expect(sheet.headers.first, 'Date');
      expect(sheet.headers, hasLength(11));
      expect(sheet.totalRows, 3);
      expect(sheet.firstDataRowNumber, 5);
    });

    test('finds an Arabic header under a title row', () {
      final sheet = scanner.scan('B', companyBSheet())!;

      expect(sheet.headerRowIndex, 1);
      expect(sheet.headers[1], 'رقم الفاتورة');
      expect(sheet.sampleRows, hasLength(2));
    });

    test('names blank headers by column letter and numbers duplicates', () {
      final sheet = scanner.scan('C', companyCSheet())!;

      expect(sheet.headers[5], 'Column F');
      expect(sheet.headers[7], 'نوٹ');
      expect(sheet.headers[8], 'نوٹ (2)');
    });

    test('keeps at most five sample rows but counts every data row', () {
      final rows = [
        ['Date', 'Invoice', 'Client'],
        for (var i = 0; i < 12; i++) ['0${i % 9 + 1}/01/2027', 'I$i', 'C$i'],
      ];

      final sheet = scanner.scan('Big', rows)!;

      expect(sheet.sampleRows, hasLength(5));
      expect(sheet.totalRows, 12);
    });

    test('a manual header row index overrides detection', () {
      final sheet = scanner.scan('A', companyASheet(), headerRowIndex: 0)!;

      expect(sheet.headerRowIndex, 0);
      expect(sheet.headers.first, 'Cool Breeze Trading Co.');
      expect(sheet.headers[1], 'Column B');
    });

    test('returns null when nothing looks like a header', () {
      expect(
        scanner.scan('Empty', [
          ['Only a title'],
          [],
        ]),
        isNull,
      );
      expect(scanner.scan('Empty', const []), isNull);
      expect(scanner.scan('X', companyASheet(), headerRowIndex: 99), isNull);
    });

    test('scanAll walks every sheet of an injected source', () {
      final sheets = scanner.scanAll(
        MemorySheetSource({
          'Dec': companyASheet(),
          'Blank': const [],
          'Arabic': companyBSheet(),
        }),
      );

      expect(sheets.map((s) => s.sheetName), ['Dec', 'Arabic']);
    });

    test('accounts for empty and unrecognized worksheets', () {
      final result = scanner.scanWorkbook(
        MemorySheetSource({
          'Dec': companyASheet(),
          'Blank': const [],
          'Notes': const [
            ['company records'],
            ['no recognizable columns'],
          ],
        }),
      );

      expect(result.sheets.map((s) => s.sheetName), ['Dec']);
      expect(result.emptySheetNames, ['Blank']);
      expect(result.sheetsWithoutHeaders, ['Notes']);
    });
  });

  group('header text normalization', () {
    test(
      'unifies case, punctuation, digits and Arabic/Urdu letter variants',
      () {
        expect(normalizeHeaderText('  Invoice  No. '), 'invoice no');
        expect(normalizeHeaderText('رقم الفاتورة'), 'رقم الفاتوره');
        expect(
          normalizeHeaderText('رقم الفاتورة'),
          normalizeHeaderText('رقم الفاتوره'),
        );
        expect(normalizeHeaderText('کمپنی'), normalizeHeaderText('كمپني'));
        expect(normalizeHeaderText('مـــدفوع'), 'مدفوع');
        expect(normalizeHeaderText('Qty ٢'), 'qty 2');
        expect(normalizeHeaderText('Café'), 'cafe');
      },
    );

    test('column letters continue past Z', () {
      expect(columnLetter(0), 'A');
      expect(columnLetter(25), 'Z');
      expect(columnLetter(26), 'AA');
      expect(fallbackHeaderIndex('Column AB'), 27);
      expect(fallbackHeaderIndex('Date'), isNull);
    });
  });
}
