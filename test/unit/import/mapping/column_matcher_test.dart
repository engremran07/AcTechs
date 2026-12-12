import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/import/mapping/column_matcher.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';

import '../fixtures.dart';

Map<int, ImportField?> _suggest(
  List<List<String>> rows, {
  ImportPreset? preset,
}) {
  final sheet = const HeaderScanner().scan('S', rows)!;
  return ColumnMatcher.toMapping(
    const ColumnMatcher().suggest(
      sheet.headers,
      preset: preset,
      sampleRows: sheet.sampleRows,
    ),
  );
}

void main() {
  const matcher = ColumnMatcher();

  group('three differently arranged company sheets', () {
    test('English sheet with banner rows', () {
      expect(_suggest(companyASheet()), {
        0: ImportField.date,
        1: ImportField.invoiceNumber,
        2: ImportField.clientName,
        3: ImportField.clientContact,
        4: ImportField.technicianName,
        5: ImportField.splitUnits,
        6: ImportField.windowUnits,
        7: ImportField.deliveryAmount,
        8: ImportField.status,
        9: ImportField.paymentStatus,
        10: ImportField.note,
      });
    });

    test('Arabic sheet without optional columns', () {
      expect(_suggest(companyBSheet()), {
        0: ImportField.date,
        1: ImportField.invoiceNumber,
        2: ImportField.clientName,
        3: ImportField.clientContact,
        4: ImportField.technicianName,
        5: ImportField.splitUnits,
        6: ImportField.windowUnits,
        7: ImportField.paymentStatus,
        8: ImportField.status,
      });
    });

    test(
      'Urdu sheet: blank split header guessed by position, duplicate left',
      () {
        final sheet = const HeaderScanner().scan('C', companyCSheet())!;
        final suggestions = matcher.suggest(
          sheet.headers,
          sampleRows: sheet.sampleRows,
        );

        expect(ColumnMatcher.toMapping(suggestions), {
          0: ImportField.date,
          1: ImportField.invoiceNumber,
          2: ImportField.clientName,
          3: ImportField.clientContact,
          4: ImportField.technicianName,
          5: ImportField.splitUnits,
          6: ImportField.windowUnits,
          7: ImportField.note,
          8: null,
        });
        expect(suggestions[5]!.reason, ColumnMatchReason.position);
        expect(suggestions[0]!.reason, ColumnMatchReason.exact);
      },
    );

    test('a reordered later file maps to the same fields by header', () {
      final mapping = _suggest(companyAReorderedSheet());

      expect(mapping[0], ImportField.invoiceNumber);
      expect(mapping[1], ImportField.date);
      expect(mapping[2], ImportField.technicianName);
      expect(mapping[6], ImportField.clientContact);
      expect(mapping[7], ImportField.paymentStatus);
      expect(mapping[8], ImportField.status);
    });
  });

  group('scoring', () {
    test('typos still match, unrelated headers do not', () {
      final suggestions = matcher.suggest(['Invoce No', 'Zebra']);

      expect(suggestions[0]!.field, ImportField.invoiceNumber);
      expect(suggestions[0]!.reason, ColumnMatchReason.similar);
      expect(suggestions[1]!.field, isNull);
      expect(suggestions[1]!.score, lessThan(0.55));
    });

    test('a field goes to only one column; the best score wins', () {
      final suggestions = matcher.suggest(['Dates', 'Date', 'Invoice']);

      expect(suggestions[1]!.field, ImportField.date);
      expect(suggestions[0]!.field, isNull);
    });

    test('the specific synonym beats a generic word inside the header', () {
      final suggestions = matcher.suggest(['Installer Name', 'Name']);

      expect(suggestions[0]!.field, ImportField.technicianName);
      expect(suggestions[1]!.field, ImportField.clientName);
    });

    test('content sniffing identifies dates, phones and status words', () {
      final suggestions = matcher.suggest(
        ['Qz', 'Wx', 'Er', 'Ty'],
        sampleRows: [
          ['08/12/2026', '0300 1234567', 'Completed', 'Paid'],
          ['09/12/2026', '0311 7654321', 'Pending', 'Unpaid'],
          ['10/12/2026', '0501234567', 'Done', 'paid'],
        ],
      );

      expect(suggestions[0]!.field, ImportField.date);
      expect(suggestions[0]!.reason, ColumnMatchReason.content);
      expect(suggestions[1]!.field, ImportField.clientContact);
      expect(suggestions[2]!.field, ImportField.status);
      expect(suggestions[3]!.field, ImportField.paymentStatus);
    });

    test(
      'a unit header over non-numeric text is penalised below threshold',
      () {
        final suggestions = matcher.suggest(
          ['Split'],
          sampleRows: [
            ['maybe'],
            ['later'],
          ],
        );

        expect(suggestions[0]!.score, lessThan(0.7));
      },
    );

    test('Dolab matches freestanding units', () {
      final suggestions = matcher.suggest(['Dolab']);

      expect(suggestions[0]!.field, ImportField.freestandingUnits);
    });

    test('ERP order-number headers map to the invoice claim field', () {
      for (final header in ['ORNO', 'tdsls855.orno', 'رقم الأمر']) {
        expect(matcher.suggest([header])[0]!.field, ImportField.invoiceNumber);
      }
    });
  });

  group('presets', () {
    final preset = ImportPreset(
      companyId: 'c1',
      mappings: {
        ImportField.invoiceNumber.key: 'Bill Ref',
        ImportField.date.key: 'When',
        ImportField.splitUnits.key: 'Column C',
        ImportField.clientName.key: 'Customer Nme',
      },
    );

    test('apply first by header text, even when headers are unknown words', () {
      final suggestions = matcher.suggest([
        'When',
        'Bill Ref',
        'Column C',
        'Customer Name',
      ], preset: preset);

      expect(suggestions[0]!.field, ImportField.date);
      expect(suggestions[1]!.field, ImportField.invoiceNumber);
      expect(suggestions[2]!.field, ImportField.splitUnits);
      expect(suggestions[3]!.field, ImportField.clientName);
      expect(suggestions.values.every((s) => s.fromPreset), isTrue);
      expect(suggestions[0]!.reason, ColumnMatchReason.preset);
    });

    test(
      'a preset still maps a reordered file and leaves new columns to the matcher',
      () {
        final suggestions = matcher.suggest([
          'Bill Ref',
          'Mobile',
          'When',
        ], preset: preset);

        expect(suggestions[0]!.field, ImportField.invoiceNumber);
        expect(suggestions[2]!.field, ImportField.date);
        expect(suggestions[1]!.field, ImportField.clientContact);
        expect(suggestions[1]!.fromPreset, isFalse);
      },
    );

    test('stale preset keys are ignored', () {
      const stale = ImportPreset(mappings: {'retiredField': 'Date'});

      expect(matcher.suggest(['Date'], preset: stale)[0]!.fromPreset, isFalse);
    });

    test('presetMappings stores the confirmed header per field', () {
      final headers = ['When', 'Bill Ref', 'Extra'];
      final mapping = {
        0: ImportField.date,
        1: ImportField.invoiceNumber,
        2: null,
      };

      expect(ColumnMatcher.presetMappings(headers, mapping), {
        'date': 'When',
        'invoiceNumber': 'Bill Ref',
      });
    });
  });
}
