import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_sequence.dart';
import 'package:ac_techs/features/invoices/domain/invoice_numbering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('format and parse', () {
    expect(InvoiceNumbering.format('INV', 2026, 123, 6), 'INV-2026-000123');
    expect(
      InvoiceNumbering.format('INV', 2026, 1234567, 6),
      'INV-2026-1234567',
    );
    final p = InvoiceNumbering.parse('INV-2026-000123')!;
    expect((p.prefix, p.year, p.sequence), ('INV', 2026, 123));
    expect(InvoiceNumbering.parse('MY-INV-2026-000009')!.prefix, 'MY-INV');
    expect(InvoiceNumbering.parse('INV-2026-٠٠٠٠١٢')!.sequence, 12);
    expect(InvoiceNumbering.parse('garbage'), isNull);
    expect(InvoiceNumbering.parse('INV-26-000001'), isNull);
  });

  group('nextSequence', () {
    const seq = InvoiceSequence(
      invoiceNext: 5,
      receiptNext: 3,
      creditNext: 2,
      debitNext: 9,
      icv: 10,
      lastHash: 'h',
      year: 2025,
    );

    test('invoice kinds share the invoice counter', () {
      for (final kind in [
        InvoiceKind.taxInvoice,
        InvoiceKind.simplifiedInvoice,
        InvoiceKind.nonVatInvoice,
      ]) {
        final a = InvoiceNumbering.nextSequence(
          seq,
          kind,
          prefix: 'INV',
          year: 2026,
        );
        expect(a.number, 'INV-2026-000005');
        expect(a.updatedSequence.invoiceNext, 6);
        expect(a.updatedSequence.receiptNext, 3);
      }
    });

    test('receipt, credit and debit use their own counters', () {
      final r = InvoiceNumbering.nextSequence(
        seq,
        InvoiceKind.cashReceipt,
        prefix: 'RCT',
        year: 2026,
      );
      expect(r.number, 'RCT-2026-000003');
      expect(r.updatedSequence.receiptNext, 4);
      expect(r.updatedSequence.invoiceNext, 5);

      final c = InvoiceNumbering.nextSequence(
        seq,
        InvoiceKind.creditNote,
        prefix: 'CN',
        year: 2026,
      );
      expect(c.number, 'CN-2026-000002');
      expect(c.updatedSequence.creditNext, 3);

      final d = InvoiceNumbering.nextSequence(
        seq,
        InvoiceKind.debitNote,
        prefix: 'DN',
        year: 2026,
      );
      expect(d.number, 'DN-2026-000009');
      expect(d.updatedSequence.debitNext, 10);
    });

    test('icv advances only for VAT kinds and lastHash is untouched', () {
      int icvAfter(InvoiceKind k) => InvoiceNumbering.nextSequence(
        seq,
        k,
        prefix: 'X',
        year: 2026,
      ).updatedSequence.icv;
      expect(icvAfter(InvoiceKind.taxInvoice), 11);
      expect(icvAfter(InvoiceKind.simplifiedInvoice), 11);
      expect(icvAfter(InvoiceKind.creditNote), 11);
      expect(icvAfter(InvoiceKind.debitNote), 11);
      expect(icvAfter(InvoiceKind.nonVatInvoice), 10);
      expect(icvAfter(InvoiceKind.cashReceipt), 10);
      final a = InvoiceNumbering.nextSequence(
        seq,
        InvoiceKind.taxInvoice,
        prefix: 'X',
        year: 2026,
      );
      expect(a.updatedSequence.lastHash, 'h');
    });

    test('counters do not reset when the year changes', () {
      final a = InvoiceNumbering.nextSequence(
        seq,
        InvoiceKind.taxInvoice,
        prefix: 'INV',
        year: 2027,
      );
      expect(a.number, 'INV-2027-000005');
      expect(a.updatedSequence.year, 2027);
      expect(a.updatedSequence.invoiceNext, 6);
    });

    test('rejects an empty prefix', () {
      expect(
        () => InvoiceNumbering.nextSequence(
          seq,
          InvoiceKind.taxInvoice,
          prefix: ' ',
          year: 2026,
        ),
        throwsA(isA<InvoiceException>()),
      );
    });
  });
}
