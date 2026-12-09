import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/features/invoices/domain/invoice_math.dart';
import 'package:flutter_test/flutter_test.dart';

InvoiceLine line(
  double price, {
  double qty = 1,
  double discount = 0,
  String category = 'S',
  double rate = 15,
}) => InvoiceLine(
  description: 'x',
  quantity: qty,
  unitPrice: price,
  discount: discount,
  vatCategory: category,
  vatRate: rate,
);

void main() {
  group('InvoiceMath.round2', () {
    test('rounds half-up on decimal text, not binary value', () {
      expect(InvoiceMath.round2(1.005), 1.01);
      expect(InvoiceMath.round2(2.675), 2.68);
      expect(InvoiceMath.round2(0.145), 0.15);
      expect(InvoiceMath.round2(1.004), 1.0);
      expect(InvoiceMath.round2(0), 0);
      expect(InvoiceMath.round2(-1.005), -1.01);
      expect(InvoiceMath.round2(1e-9), 0);
    });
  });

  group('InvoiceMath.compute', () {
    test('standard-rated lines at 15%', () {
      final t = InvoiceMath.compute([line(100, qty: 2)], vat: true);
      expect(t.subtotal, 200);
      expect(t.discountTotal, 0);
      expect(t.taxableAmount, 200);
      expect(t.vatAmount, 30);
      expect(t.total, 230);
      expect(t.breakdown, hasLength(1));
      expect(t.breakdown.single.category, 'S');
      expect(t.breakdown.single.rate, 15);
      expect(t.lineNet, [200]);
      expect(t.lineVat, [30]);
    });

    test('VAT is rounded half-up from the exact amount', () {
      // 0.07 * 15% = 0.0105 -> 0.01; 0.10 * 15% = 0.015 -> 0.02
      expect(InvoiceMath.compute([line(0.07)], vat: true).vatAmount, 0.01);
      final t = InvoiceMath.compute([line(0.10)], vat: true);
      expect(t.vatAmount, 0.02);
      expect(t.total, 0.12);
    });

    test('sums unrounded lines before rounding the document', () {
      final t = InvoiceMath.compute([
        line(0.333, qty: 3),
        line(0.1005),
      ], vat: false);
      expect(t.taxableAmount, 1.1);
      expect(t.total, 1.1);
    });

    test('discounts reduce the taxable amount', () {
      final t = InvoiceMath.compute([
        line(100, discount: 10),
        line(50, qty: 2, discount: 0.5),
      ], vat: true);
      expect(t.subtotal, 200);
      expect(t.discountTotal, 10.5);
      expect(t.taxableAmount, 189.5);
      expect(t.vatAmount, 28.43); // 28.425 half-up
      expect(t.total, 217.93);
      expect(t.lineNet, [90, 99.5]);
    });

    test('mixed categories only tax S and break down per category', () {
      final t = InvoiceMath.compute([
        line(100),
        line(50, category: 'Z', rate: 0),
        line(20, category: 'E', rate: 15),
        line(10, category: 'S', rate: 5),
      ], vat: true);
      expect(t.taxableAmount, 180);
      expect(t.vatAmount, 15.5);
      expect(t.total, 195.5);
      expect(t.breakdown.map((b) => b.category), ['S', 'S', 'Z', 'E']);
      expect(t.breakdown.map((b) => b.rate), [5, 15, 0, 0]);
      expect(t.breakdown.map((b) => b.vat), [0.5, 15, 0, 0]);
      expect(t.lineVat, [15, 0, 0, 0.5]);
    });

    test('non-VAT mode has no VAT and no breakdown', () {
      final t = InvoiceMath.compute([line(100, qty: 3)], vat: false);
      expect(t.vatAmount, 0);
      expect(t.total, 300);
      expect(t.breakdown, isEmpty);
      expect(t.lineVat, [0]);
    });

    test('fractional quantity is exact', () {
      final t = InvoiceMath.compute([line(10.1, qty: 1.5)], vat: false);
      expect(t.subtotal, 15.15);
    });

    test('rejects empty and invalid lines', () {
      expect(
        () => InvoiceMath.compute([], vat: true),
        throwsA(isA<InvoiceException>()),
      );
      for (final bad in [
        line(10, qty: 0),
        line(-1),
        line(10, discount: 10.01),
        line(10, discount: -1),
        line(10, category: 'X'),
        line(10, rate: 101),
        line(double.nan),
      ]) {
        expect(
          () => InvoiceMath.compute([bad], vat: true),
          throwsA(
            isA<InvoiceException>().having(
              (e) => e.code,
              'code',
              'invoice_save_failed',
            ),
          ),
        );
      }
    });

    test('discount equal to gross is allowed', () {
      final t = InvoiceMath.compute([line(10, discount: 10)], vat: true);
      expect(t.total, 0);
    });
  });
}
