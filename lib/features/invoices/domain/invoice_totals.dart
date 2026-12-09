/// One VAT category/rate bucket of an invoice (ZATCA `TaxSubtotal`).
class VatBreakdown {
  const VatBreakdown({
    required this.category,
    required this.rate,
    required this.taxable,
    required this.vat,
  });

  /// ZATCA category: 'S' standard, 'Z' zero-rated, 'E' exempt, 'O' outside.
  final String category;

  /// Percent. Always 0 for Z/E/O.
  final double rate;
  final double taxable;
  final double vat;

  @override
  bool operator ==(Object other) =>
      other is VatBreakdown &&
      other.category == category &&
      other.rate == rate &&
      other.taxable == taxable &&
      other.vat == vat;

  @override
  int get hashCode => Object.hash(category, rate, taxable, vat);

  @override
  String toString() =>
      'VatBreakdown($category, rate: $rate, taxable: $taxable, vat: $vat)';
}

/// Document figures computed by `InvoiceMath.compute`, rounded half-up to
/// 2 dp. `lineNet`/`lineVat` are per-line display figures (each rounded to 2 dp
/// on its own); the document figures are rounded from unrounded sums.
class InvoiceTotals {
  const InvoiceTotals({
    required this.subtotal,
    required this.discountTotal,
    required this.taxableAmount,
    required this.vatAmount,
    required this.total,
    required this.breakdown,
    required this.lineNet,
    required this.lineVat,
  });

  /// Sum of quantity * unit price, before discounts.
  final double subtotal;
  final double discountTotal;

  /// subtotal - discountTotal.
  final double taxableAmount;

  /// Sum of the (rounded) per-category VAT amounts in [breakdown].
  final double vatAmount;

  /// taxableAmount + vatAmount.
  final double total;
  final List<VatBreakdown> breakdown;
  final List<double> lineNet;
  final List<double> lineVat;
}
