import 'package:ac_techs/core/services/invoice_ocr_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InvoiceOcrParser — Al Amoudi thermal receipt', () {
    // Simulated ML Kit text for invoice 2601011189 (thermal receipt format).
    const thermal = '''
ALAMOUDI
لمندوب: ماجد سمير
Customer Vat Inf
Name: Khalid Al Khazwani
Phone No 0557710111
Invoice Number 2601011189
Item 1 Split AC
Item 2 Bracket
Item 3 Pipe
Total 1500
''';

    test('extracts invoice number', () {
      final r = InvoiceOcrParser.parse(thermal);
      expect(r.invoiceNumber, '2601011189');
    });

    test('extracts Saudi phone', () {
      final r = InvoiceOcrParser.parse(thermal);
      expect(r.clientPhone, '0557710111');
    });

    test('extracts Latin name', () {
      final r = InvoiceOcrParser.parse(thermal);
      expect(r.clientName.toLowerCase(), contains('khalid'));
    });

    test('detects al amoudi company pattern', () {
      final r = InvoiceOcrParser.parse(thermal);
      expect(r.matchedCompanyPattern, 'al amoudi');
    });
  });

  group('InvoiceOcrParser — Al Amoudi A4 tax invoice', () {
    const a4 = '''
شركة محمد حسن عمر العمودي التجارية
ALAMOUDI
Tax Invoice
Invoice Number 2601011592
Customer Name: Muhammad Breek
Phone No: 0533133801
Description Qty Amount
Split AC 1 2000
''';

    test('extracts invoice number from labelled line', () {
      final r = InvoiceOcrParser.parse(a4);
      expect(r.invoiceNumber, '2601011592');
    });

    test('extracts phone with colon separator', () {
      final r = InvoiceOcrParser.parse(a4);
      expect(r.clientPhone, '0533133801');
    });

    test('does not confuse phone with invoice number', () {
      final r = InvoiceOcrParser.parse(a4);
      expect(r.invoiceNumber, isNot('0533133801'));
    });

    test('extracts customer name', () {
      final r = InvoiceOcrParser.parse(a4);
      expect(r.clientName.toLowerCase(), contains('muhammad'));
    });
  });

  group('InvoiceOcrParser — robustness', () {
    test('empty text returns empty result', () {
      final r = InvoiceOcrParser.parse('');
      expect(r.hasAnyField, isFalse);
    });

    test('normalises Eastern-Arabic digits to Western', () {
      // ٢٦٠١٠١١٥٩٢ == 2601011592, ٠٥٣٣١٣٣٨٠١ == 0533133801
      const eastern = '''
Invoice Number ٢٦٠١٠١١٥٩٢
Phone No ٠٥٣٣١٣٣٨٠١
''';
      final r = InvoiceOcrParser.parse(eastern);
      expect(r.invoiceNumber, '2601011592');
      expect(r.clientPhone, '0533133801');
    });

    test('normalises international 966 phone to local 05 form', () {
      final r = InvoiceOcrParser.parse('Mobile +966557710111');
      expect(r.clientPhone, '0557710111');
    });

    test('picks 10-digit invoice when unlabelled', () {
      final r = InvoiceOcrParser.parse('2601011189\nsome other text');
      expect(r.invoiceNumber, '2601011189');
    });

    test('company hint biases detection when text is ambiguous', () {
      final r = InvoiceOcrParser.parse(
        'Invoice Number 2601011189',
        companyHint: 'Al Amoudi',
      );
      expect(r.matchedCompanyPattern, 'al amoudi');
    });
  });
}
