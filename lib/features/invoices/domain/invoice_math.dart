import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/features/invoices/domain/invoice_totals.dart';

/// The single place invoice money is computed (never re-rounded per UI).
///
/// Every figure is derived from exact decimal (integer-scaled) arithmetic, so
/// half-way cases such as 1.005 round to 1.01 even though the nearest double is
/// 1.00499999999999989. Rounding is half-up (away from zero) to 2 dp and is
/// applied only to final document figures.
class InvoiceMath {
  InvoiceMath._();

  static const List<String> _categories = <String>['S', 'Z', 'E', 'O'];

  // Quantity, price and discount are read with 6 decimals; products use 12.
  static const int _inScale = 6;
  static final BigInt _inFactor = BigInt.from(1000000);

  /// Rounds [value] half-up to 2 decimals using its shortest decimal form.
  static double round2(double value) {
    if (value.isNaN || value.isInfinite) return value;
    final cents = _scaled(value, 2);
    return cents.toInt() / 100;
  }

  /// Computes the document totals for [lines]. With `vat: false` every VAT
  /// figure is zero and there is no breakdown.
  ///
  /// Throws [InvoiceException.emptyLines] for no lines and
  /// [InvoiceException.saveFailed] for an invalid line (quantity <= 0, negative
  /// price, discount below zero or above the gross, unknown VAT category, VAT
  /// rate outside 0-100, or a non-finite number).
  static InvoiceTotals compute(List<InvoiceLine> lines, {required bool vat}) {
    if (lines.isEmpty) throw InvoiceException.emptyLines();

    var gross = BigInt.zero; // scale 12
    var discount = BigInt.zero; // scale 12
    final lineNets = <BigInt>[]; // scale 12
    final lineRates = <BigInt>[]; // percent, scale 6
    final groups = <String, _Group>{};

    for (final line in lines) {
      _validate(line);
      final qty = _scaled(line.quantity, _inScale);
      final price = _scaled(line.unitPrice, _inScale);
      final lineGross = qty * price;
      final lineDiscount = _scaled(line.discount, _inScale) * _inFactor;
      if (lineDiscount > lineGross) throw InvoiceException.saveFailed();
      final net = lineGross - lineDiscount;
      gross += lineGross;
      discount += lineDiscount;
      lineNets.add(net);

      final taxed = vat && line.vatCategory == 'S';
      final rate = taxed ? _scaled(line.vatRate, _inScale) : BigInt.zero;
      lineRates.add(rate);
      if (vat) {
        final key = '${line.vatCategory}|$rate';
        final group = groups.putIfAbsent(
          key,
          () => _Group(line.vatCategory, rate),
        );
        group.net += net;
      }
    }

    final net12 = gross - discount;
    final subtotalCents = _roundDiv(gross, _pow10(10));
    final discountCents = _roundDiv(discount, _pow10(10));
    final taxableCents = _roundDiv(net12, _pow10(10));

    final sortedGroups = groups.values.toList()
      ..sort((a, b) {
        final byCategory = _categories
            .indexOf(a.category)
            .compareTo(_categories.indexOf(b.category));
        return byCategory != 0 ? byCategory : a.rate.compareTo(b.rate);
      });

    var vatCents = BigInt.zero;
    final breakdown = <VatBreakdown>[];
    for (final group in sortedGroups) {
      final groupTaxable = _roundDiv(group.net, _pow10(10));
      final groupVat = _vatCents(group.net, group.rate);
      vatCents += groupVat;
      breakdown.add(
        VatBreakdown(
          category: group.category,
          rate: group.rate.toInt() / 1000000,
          taxable: groupTaxable.toInt() / 100,
          vat: groupVat.toInt() / 100,
        ),
      );
    }

    final lineNet = <double>[];
    final lineVat = <double>[];
    for (var i = 0; i < lines.length; i++) {
      lineNet.add(_roundDiv(lineNets[i], _pow10(10)).toInt() / 100);
      lineVat.add(
        vat && lines[i].vatCategory == 'S'
            ? _vatCents(lineNets[i], lineRates[i]).toInt() / 100
            : 0,
      );
    }

    return InvoiceTotals(
      subtotal: subtotalCents.toInt() / 100,
      discountTotal: discountCents.toInt() / 100,
      taxableAmount: taxableCents.toInt() / 100,
      vatAmount: vatCents.toInt() / 100,
      total: (taxableCents + vatCents).toInt() / 100,
      breakdown: List<VatBreakdown>.unmodifiable(breakdown),
      lineNet: List<double>.unmodifiable(lineNet),
      lineVat: List<double>.unmodifiable(lineVat),
    );
  }

  static void _validate(InvoiceLine line) {
    final numbers = <double>[
      line.quantity,
      line.unitPrice,
      line.discount,
      line.vatRate,
    ];
    if (numbers.any((n) => n.isNaN || n.isInfinite)) {
      throw InvoiceException.saveFailed();
    }
    if (line.quantity <= 0 ||
        line.unitPrice < 0 ||
        line.discount < 0 ||
        line.vatRate < 0 ||
        line.vatRate > 100 ||
        !_categories.contains(line.vatCategory)) {
      throw InvoiceException.saveFailed();
    }
  }

  /// VAT in cents for a net of scale 12 and a percent rate of scale 6.
  static BigInt _vatCents(BigInt net12, BigInt rate6) =>
      _roundDiv(net12 * rate6, _pow10(18));

  static BigInt _pow10(int n) => BigInt.from(10).pow(n);

  /// Half-up division of a non-negative [n] by a positive [d].
  static BigInt _roundDiv(BigInt n, BigInt d) {
    final doubled = n * BigInt.two + d;
    return doubled ~/ (d * BigInt.two);
  }

  /// [value] as an integer with [scale] decimals, half-up away from zero,
  /// read from the shortest round-trip decimal text of the double.
  static BigInt _scaled(double value, int scale) {
    final negative = value < 0;
    var text = value.abs().toString();
    if (text.contains('e') || text.contains('E')) {
      text = value.abs().toStringAsFixed(scale + 6);
    }
    final dot = text.indexOf('.');
    final whole = dot < 0 ? text : text.substring(0, dot);
    final frac = dot < 0 ? '' : text.substring(dot + 1);
    final kept = frac.padRight(scale, '0').substring(0, scale);
    var result = BigInt.parse('$whole$kept');
    if (frac.length > scale && frac.codeUnitAt(scale) >= 0x35) {
      result += BigInt.one;
    }
    return negative ? -result : result;
  }
}

class _Group {
  _Group(this.category, this.rate);

  final String category;
  final BigInt rate; // percent, scale 6
  BigInt net = BigInt.zero; // scale 12
}
