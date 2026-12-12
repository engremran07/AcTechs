import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/import_field.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';
import 'package:ac_techs/features/import/mapping/row_parser.dart';

void main() {
  const scanner = HeaderScanner();
  const mapping = {
    0: ImportField.date,
    1: ImportField.invoiceNumber,
    2: ImportField.clientContact,
    3: ImportField.splitUnits,
  };

  test('mapped formula cells are blanked and block the source row', () {
    final sheet = scanner.scan(
      'History',
      const [
        ['Date', 'Invoice', 'Client Contact', 'Split'],
        ['12/01/2024', '=CONCAT("INV-",1)', '03001234567', '1'],
      ],
      formulaCells: const [SourceCellPosition(rowIndex: 1, columnIndex: 1)],
    )!;

    final row = RowParser(mapping: mapping).parseSheet(sheet).single;

    expect(row.values[ImportField.invoiceNumber], isNull);
    expect(
      row.issues.map((issue) => issue.type),
      contains(RowIssueType.formulaRequiresReview),
    );
    expect(row.isValid, isFalse);
  });

  test('repeated header rows are retained but blocked from import', () {
    final sheet = scanner.scan('History', const [
      ['Date', 'Invoice', 'Client Contact', 'Split'],
      ['12/01/2024', 'INV-1', '03001234567', '1'],
      ['Date', 'Invoice', 'Client Contact', 'Split'],
    ])!;

    final rows = RowParser(mapping: mapping).parseSheet(sheet);

    expect(rows, hasLength(2));
    expect(rows.last.rowNumber, 3);
    expect(
      rows.last.issues.map((issue) => issue.type),
      contains(RowIssueType.repeatedHeader),
    );
    expect(rows.last.isValid, isFalse);
  });

  test('values beyond the detected header width are blocked by source row', () {
    final rows = <List<String>>[
      const ['Date', 'Invoice', 'Client Contact'],
      for (var i = 0; i < 300; i++) ['12/01/2024', 'INV-$i', '03001234567'],
      const ['12/01/2024', 'INV-300', '03001234567', 'unmapped'],
    ];
    final sheet = scanner.scan('History', rows)!;

    expect(sheet.rowsWithExtraValues, [302]);
    final parsed = RowParser(
      mapping: const {
        0: ImportField.date,
        1: ImportField.invoiceNumber,
        2: ImportField.clientContact,
      },
      requireUnits: false,
    ).parseSheet(sheet);

    expect(parsed.last.rowNumber, 302);
    expect(
      parsed.last.issues.map((issue) => issue.type),
      contains(RowIssueType.unmappedExtraValues),
    );
    expect(parsed.last.isValid, isFalse);
  });

  test('ambiguous numeric dates are warnings for owner review', () {
    final result = ImportValueParsers.parseDate(
      '12/01/2024',
      order: DateOrder.dayFirst,
    );

    expect(result.value, DateTime(2024, 1, 12));
    expect(result.issue, RowIssueType.ambiguousDate);
  });

  test(
    'future-year dates are blocked instead of importing drag-fill values',
    () {
      final nextYear = DateTime.now().year + 1;
      final result = ImportValueParsers.parseDate(
        '$nextYear-01-15',
        strictOrder: true,
      );

      expect(result.value, isNull);
      expect(result.issue, RowIssueType.invalidDate);
    },
  );

  test('parsed rows retain the source worksheet name', () {
    final sheet = scanner.scan('February', const [
      ['Date', 'Invoice', 'Client Contact', 'Split'],
      ['12/01/2024', 'INV-1', '03001234567', '1'],
    ])!;

    final row = RowParser(mapping: mapping).parseSheet(sheet).single;

    expect(row.sourceSheetName, 'February');
  });
}
