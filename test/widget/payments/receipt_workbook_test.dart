import 'dart:async';
import 'dart:typed_data';

import 'package:ac_techs/features/payments/data/payment_repository.dart';
import 'package:ac_techs/features/payments/presentation/receipt_workbook.dart';
import 'package:excel/excel.dart' as excel;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

Uint8List _workbook(Map<String, List<List<String>>> sheets) {
  final workbook = excel.Excel.createExcel();
  for (final entry in sheets.entries) {
    final sheet = workbook[entry.key];
    for (final row in entry.value) {
      sheet.appendRow([for (final value in row) excel.TextCellValue(value)]);
    }
  }
  workbook.delete('Sheet1');
  return Uint8List.fromList(workbook.save()!);
}

Future<Completer<List<String>?>> _openWorkbook(
  WidgetTester tester,
  Uint8List bytes,
) async {
  final result = Completer<List<String>?>();
  await pumpApp(
    tester,
    Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result.complete(
              await showDialog<List<String>>(
                context: context,
                builder: (_) => ReceiptWorkbookDialog(bytes: bytes),
              ),
            );
          },
          child: const Text('Open workbook'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open workbook'));
  await tester.pumpAndSettle();
  return result;
}

Future<void> _selectSheet(WidgetTester tester, String name) async {
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

Future<void> _preview(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(FilledButton));
  await tester.tap(find.byType(FilledButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'explicit sheet selection returns merged Western invoice numbers, not payment columns',
    (tester) async {
      final workbook = excel.Excel.createExcel();
      workbook['Unrelated'].appendRow([excel.TextCellValue('WRONG-INVOICE')]);
      final sheet = workbook['Receipts'];
      for (final row in [
        ['Company receipt ٢٠٢٦'],
        ['Invoice', 'Amount', 'Status'],
        ['INV-١٢', '9999', 'Unpaid'],
        ['', '0', 'Paid'],
        ['', '', ''],
        ['', '100', 'Paid'],
        [' INV-۳۴ ', '500', 'Unpaid'],
      ]) {
        sheet.appendRow([for (final text in row) excel.TextCellValue(text)]);
      }
      sheet.merge(
        excel.CellIndex.indexByString('A3'),
        excel.CellIndex.indexByString('A4'),
      );
      workbook.delete('Sheet1');
      final result = await _openWorkbook(
        tester,
        Uint8List.fromList(workbook.save()!),
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await _selectSheet(tester, 'Receipts');
      expect(find.text('INV-12'), findsNWidgets(2));
      expect(find.text('INV-34'), findsOneWidget);
      await _preview(tester);
      expect(await result.future, ['INV-12', 'INV-12', '', 'INV-34']);
    },
  );

  testWidgets(
    'owner can override a false header guess and select a reference column',
    (tester) async {
      final result = await _openWorkbook(
        tester,
        _workbook({
          'Manual': [
            ['Report', 'Owner', 'Company'],
            ['Reference', 'Value', 'Payment'],
            ['REF-۹', '200', 'Paid'],
            ['REF-۱۰', '0', 'Unpaid'],
          ],
        }),
      );
      await _selectSheet(tester, 'Manual');
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.tap(find.byType(DropdownButtonFormField<int>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<int>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('1: Reference').last);
      await tester.pumpAndSettle();
      expect(find.text('REF-9'), findsOneWidget);
      await _preview(tester);
      expect(await result.future, ['REF-9', 'REF-10']);
    },
  );

  testWidgets(
    'switching to an empty sheet clears stale mapping and cancellation returns null',
    (tester) async {
      final result = await _openWorkbook(
        tester,
        _workbook({
          'Data': [
            ['Invoice', 'Amount', 'Status'],
            ['INV-1', '50', 'Paid'],
          ],
          'Empty': [],
        }),
      );
      await _selectSheet(tester, 'Data');
      expect(find.text('INV-1'), findsOneWidget);
      await _selectSheet(tester, 'Empty');
      expect(find.text('INV-1'), findsNothing);
      expect(find.byType(DropdownButtonFormField<int>), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await result.future, isNull);
    },
  );

  for (final count in [
    PaymentRepository.maxWorkbookRows,
    PaymentRepository.maxWorkbookRows + 1,
  ]) {
    testWidgets(
      'receipt preview enforces the $count-row boundary without truncation',
      (tester) async {
        final result = await _openWorkbook(
          tester,
          _workbook({
            'Rows': [
              ['Invoice', 'Amount', 'Status'],
              for (var i = 0; i < count; i++) ['INV-$i', '1', 'Paid'],
            ],
          }),
        );
        await _selectSheet(tester, 'Rows');
        await _preview(tester);
        final invoices = await result.future;
        if (count > PaymentRepository.maxWorkbookRows) {
          expect(invoices, isEmpty);
        } else {
          expect(invoices, hasLength(count));
          expect(invoices!.first, 'INV-0');
          expect(invoices.last, 'INV-${count - 1}');
        }
      },
    );
  }

  testWidgets(
    'unreadable oversized selected sheet returns an explicit failure sentinel',
    (tester) async {
      final result = await _openWorkbook(
        tester,
        _workbook({
          'Too wide': [
            [for (var i = 0; i < 201; i++) 'Column $i'],
          ],
        }),
      );
      await _selectSheet(tester, 'Too wide');
      expect(await result.future, isEmpty);
      expect(find.byType(ReceiptWorkbookDialog), findsNothing);
    },
  );
}
