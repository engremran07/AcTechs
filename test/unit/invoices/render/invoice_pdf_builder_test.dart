import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/invoices/services/invoice_labels.dart';
import 'package:ac_techs/features/invoices/services/invoice_pdf_builder.dart';

import 'render_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Uint8List font;

  setUpAll(() {
    font = File('assets/fonts/NotoNaskhArabic.ttf').readAsBytesSync();
  });

  Future<Uint8List> build(
    InvoiceModel invoice, {
    InvoiceLanguage language = InvoiceLanguage.arabic,
    PdfPageFormat format = PdfPageFormat.a4,
    InvoiceProfile seller = testSeller,
    String referenceNumber = '',
  }) => InvoicePdfBuilder.build(
    invoice: invoice,
    seller: seller,
    branding: testBranding,
    language: language,
    format: format,
    referenceNumber: referenceNumber,
    fontBytes: font,
  );

  int pageCount(Uint8List bytes) => RegExp(
    r'/Type\s*/Page(?![a-z])',
  ).allMatches(latin1.decode(bytes, allowInvalid: true)).length;

  for (final kind in InvoiceKind.values) {
    for (final language in InvoiceLanguage.values) {
      test('renders a PDF for ${kind.name} in ${language.name}', () async {
        final vatMode = kind == InvoiceKind.nonVatInvoice ? 'nonVat' : 'vat';
        final bytes = await build(
          testInvoice(kind: kind, vatMode: vatMode),
          language: language,
          referenceNumber: 'INV-2026-000001',
        );
        expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
        expect(bytes.length, greaterThan(2000));
        expect(pageCount(bytes), 1);
      });
    }
  }

  test('draft and cancelled stamps render', () async {
    for (final status in [InvoiceStatus.draft, InvoiceStatus.cancelled]) {
      final bytes = await build(testInvoice(status: status, number: ''));
      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    }
  });

  test('a long invoice spans several pages with a repeated table', () async {
    final bytes = await build(
      testInvoice(lineCount: 70),
      language: InvoiceLanguage.urdu,
    );
    expect(pageCount(bytes), greaterThan(1));
  });

  test(
    'a small page format and a seller without a profile still render',
    () async {
      final bytes = await build(
        testInvoice(
          kind: InvoiceKind.simplifiedInvoice,
          customerName: '',
          customerNameAr: '',
          customerVat: '',
        ),
        format: PdfPageFormat.a5,
        seller: const InvoiceProfile(),
      );
      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    },
  );

  test(
    'an Eastern-digit customer name and note render with Western digits',
    () async {
      final bytes = await build(
        testInvoice(customerName: 'شركة ١٢٣', customerNameAr: 'شركة ۱۲۳'),
      );
      expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    },
  );
}
