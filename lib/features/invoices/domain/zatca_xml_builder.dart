import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/features/invoices/domain/invoice_math.dart';
import 'package:ac_techs/features/invoices/domain/invoice_totals.dart';

/// Everything needed to render one UBL 2.1 document. All values are explicit
/// (no clock, no UUID generation) so the output is deterministic.
class InvoiceXmlInput {
  const InvoiceXmlInput({
    required this.invoice,
    required this.seller,
    required this.totals,
    required this.uuid,
    required this.icv,
    required this.previousHash,
    required this.qrBase64,
    required this.issueDateTime,
    this.customerName = '',
    this.customerNameAr = '',
    this.customerVat = '',
    this.customerAddress = '',
    this.referenceInvoiceNumber = '',
  });

  final InvoiceModel invoice;
  final InvoiceProfile seller;
  final InvoiceTotals totals;
  final String uuid;
  final int icv;

  /// Base64 hash of the previous VAT document (`ZatcaHashChain.firstInvoiceSeed`
  /// for the first one).
  final String previousHash;
  final String qrBase64;

  /// Written as given (the wall-clock date and time of issue); no timezone
  /// conversion is applied.
  final DateTime issueDateTime;
  final String customerName;
  final String customerNameAr;
  final String customerVat;
  final String customerAddress;

  /// Number of the original document for credit/debit notes (falls back to
  /// `invoice.referenceInvoiceId` when empty).
  final String referenceInvoiceNumber;
}

/// Builds Phase 1 level UBL 2.1 Invoice XML.
///
/// The output is unsigned (no XAdES, no QR tags 6-9) and is NOT accepted by
/// ZATCA clearance or reporting; see SOLO_CONTRACT section 7.1.
class ZatcaXmlBuilder {
  ZatcaXmlBuilder._();

  static const String _nsInvoice =
      'urn:oasis:names:specification:ubl:schema:xsd:Invoice-2';
  static const String _nsCac =
      'urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2';
  static const String _nsCbc =
      'urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2';
  static const String _nsExt =
      'urn:oasis:names:specification:ubl:schema:xsd:CommonExtensionComponents-2';

  /// XML for VAT documents (tax, simplified, credit and debit notes); `null`
  /// for non-VAT invoices and cash receipts.
  static String? buildOrNull(InvoiceXmlInput input) {
    final invoice = input.invoice;
    if (!invoice.isVat) return null;

    final w = _Writer();
    w.raw('<?xml version="1.0" encoding="UTF-8"?>');
    w.open(
      'Invoice',
      attrs: <String, String>{
        'xmlns': _nsInvoice,
        'xmlns:cac': _nsCac,
        'xmlns:cbc': _nsCbc,
        'xmlns:ext': _nsExt,
      },
    );
    w.leaf('cbc:ProfileID', 'reporting:1.0');
    w.leaf('cbc:ID', invoice.number);
    w.leaf('cbc:UUID', input.uuid);
    final at = input.issueDateTime;
    w.leaf('cbc:IssueDate', _date(at));
    w.leaf('cbc:IssueTime', _time(at));
    w.leaf(
      'cbc:InvoiceTypeCode',
      _typeCode(invoice.kind),
      attrs: <String, String>{'name': _subType(input)},
    );
    w.leaf('cbc:DocumentCurrencyCode', 'SAR');
    w.leaf('cbc:TaxCurrencyCode', 'SAR');

    if (invoice.isCreditOrDebitNote) {
      final reference = input.referenceInvoiceNumber.isNotEmpty
          ? input.referenceInvoiceNumber
          : invoice.referenceInvoiceId;
      w.open('cac:BillingReference');
      w.open('cac:InvoiceDocumentReference');
      w.leaf('cbc:ID', reference);
      w.close('cac:InvoiceDocumentReference');
      w.close('cac:BillingReference');
    }

    w.open('cac:AdditionalDocumentReference');
    w.leaf('cbc:ID', 'ICV');
    w.leaf('cbc:UUID', '${input.icv}');
    w.close('cac:AdditionalDocumentReference');
    _attachment(w, 'PIH', input.previousHash);
    _attachment(w, 'QR', input.qrBase64);

    _supplier(w, input.seller);
    _customer(w, input);
    _paymentMeans(w, invoice);
    _documentAllowances(w, input);
    _taxTotals(w, input);
    _monetaryTotal(w, input.totals);
    _lines(w, input);

    w.close('Invoice');
    return w.toString();
  }

  static String _typeCode(InvoiceKind kind) => switch (kind) {
    InvoiceKind.creditNote => '381',
    InvoiceKind.debitNote => '383',
    _ => '388',
  };

  /// `0100000` standard (B2B), `0200000` simplified (B2C). Notes follow
  /// whether the buyer has a VAT number.
  static String _subType(InvoiceXmlInput input) {
    switch (input.invoice.kind) {
      case InvoiceKind.simplifiedInvoice:
        return '0200000';
      case InvoiceKind.taxInvoice:
        return '0100000';
      default:
        return _text(input.customerVat).isNotEmpty ? '0100000' : '0200000';
    }
  }

  static void _attachment(_Writer w, String id, String value) {
    w.open('cac:AdditionalDocumentReference');
    w.leaf('cbc:ID', id);
    w.open('cac:Attachment');
    w.leaf(
      'cbc:EmbeddedDocumentBinaryObject',
      value,
      attrs: <String, String>{'mimeCode': 'text/plain'},
    );
    w.close('cac:Attachment');
    w.close('cac:AdditionalDocumentReference');
  }

  static void _supplier(_Writer w, InvoiceProfile s) {
    final name = s.sellerNameAr.trim().isNotEmpty
        ? s.sellerNameAr
        : s.sellerNameEn;
    final street = s.streetAr.trim().isNotEmpty ? s.streetAr : s.streetEn;
    final district = s.districtAr.trim().isNotEmpty
        ? s.districtAr
        : s.districtEn;
    final city = s.cityAr.trim().isNotEmpty ? s.cityAr : s.cityEn;

    w.open('cac:AccountingSupplierParty');
    w.open('cac:Party');
    if (s.crNumber.trim().isNotEmpty) {
      w.open('cac:PartyIdentification');
      w.leaf('cbc:ID', s.crNumber, attrs: <String, String>{'schemeID': 'CRN'});
      w.close('cac:PartyIdentification');
    }
    _address(
      w,
      street: street,
      building: s.buildingNumber,
      district: district,
      city: city,
      postal: s.postalCode,
      country: s.country,
    );
    w.open('cac:PartyTaxScheme');
    w.leaf('cbc:CompanyID', s.vatNumber);
    _taxScheme(w);
    w.close('cac:PartyTaxScheme');
    w.open('cac:PartyLegalEntity');
    w.leaf('cbc:RegistrationName', name);
    w.close('cac:PartyLegalEntity');
    w.close('cac:Party');
    w.close('cac:AccountingSupplierParty');
  }

  static void _customer(_Writer w, InvoiceXmlInput input) {
    final name = input.customerNameAr.trim().isNotEmpty
        ? input.customerNameAr
        : input.customerName;
    w.open('cac:AccountingCustomerParty');
    w.open('cac:Party');
    if (input.customerAddress.trim().isNotEmpty) {
      w.open('cac:PostalAddress');
      w.leaf('cbc:StreetName', input.customerAddress);
      w.open('cac:Country');
      w.leaf('cbc:IdentificationCode', 'SA');
      w.close('cac:Country');
      w.close('cac:PostalAddress');
    }
    if (_text(input.customerVat).isNotEmpty) {
      w.open('cac:PartyTaxScheme');
      w.leaf('cbc:CompanyID', input.customerVat);
      _taxScheme(w);
      w.close('cac:PartyTaxScheme');
    }
    w.open('cac:PartyLegalEntity');
    w.leaf('cbc:RegistrationName', name);
    w.close('cac:PartyLegalEntity');
    w.close('cac:Party');
    w.close('cac:AccountingCustomerParty');
  }

  static void _address(
    _Writer w, {
    required String street,
    required String building,
    required String district,
    required String city,
    required String postal,
    required String country,
  }) {
    w.open('cac:PostalAddress');
    w.leaf('cbc:StreetName', street);
    if (building.trim().isNotEmpty) w.leaf('cbc:BuildingNumber', building);
    if (district.trim().isNotEmpty) {
      w.leaf('cbc:CitySubdivisionName', district);
    }
    w.leaf('cbc:CityName', city);
    w.leaf('cbc:PostalZone', postal);
    w.open('cac:Country');
    w.leaf('cbc:IdentificationCode', country.isEmpty ? 'SA' : country);
    w.close('cac:Country');
    w.close('cac:PostalAddress');
  }

  static void _taxScheme(_Writer w) {
    w.open('cac:TaxScheme');
    w.leaf('cbc:ID', 'VAT');
    w.close('cac:TaxScheme');
  }

  static void _paymentMeans(_Writer w, InvoiceModel invoice) {
    final code = switch (invoice.paymentMethod) {
      'cash' => '10',
      'bank' => '42',
      'card' => '48',
      _ => '1',
    };
    w.open('cac:PaymentMeans');
    w.leaf('cbc:PaymentMeansCode', code);
    if (invoice.isCreditOrDebitNote && invoice.referenceReason.isNotEmpty) {
      w.leaf('cbc:InstructionNote', invoice.referenceReason);
    }
    w.close('cac:PaymentMeans');
  }

  /// Document-level allowances: one per VAT category/rate, carrying the
  /// discounts of that bucket. Only written when the document has discounts.
  static void _documentAllowances(_Writer w, InvoiceXmlInput input) {
    final totals = input.totals;
    if (totals.discountTotal <= 0) return;

    final buckets = _discountBuckets(input);
    for (final b in buckets) {
      w.open('cac:AllowanceCharge');
      w.leaf('cbc:ChargeIndicator', 'false');
      w.leaf('cbc:AllowanceChargeReason', 'discount');
      w.leaf('cbc:Amount', _money(b.amount), attrs: _sar);
      _taxCategory(w, b.category, b.rate);
      w.close('cac:AllowanceCharge');
    }
  }

  static List<_Bucket> _discountBuckets(InvoiceXmlInput input) {
    final totals = input.totals;
    final lines = input.invoice.lines;
    final buckets = <_Bucket>[];
    if (totals.breakdown.isEmpty) {
      return <_Bucket>[_Bucket('O', 0, totals.discountTotal)];
    }
    for (final item in totals.breakdown) {
      buckets.add(_Bucket(item.category, item.rate, 0));
    }
    var assigned = 0.0;
    for (final line in lines) {
      final rate = line.vatCategory == 'S' ? line.vatRate : 0.0;
      final bucket = buckets.firstWhere(
        (b) => b.category == line.vatCategory && b.rate == rate,
        orElse: () => buckets.first,
      );
      bucket.amount = InvoiceMath.round2(bucket.amount + line.discount);
      assigned = InvoiceMath.round2(assigned + line.discount);
    }
    final drift = InvoiceMath.round2(totals.discountTotal - assigned);
    if (drift != 0) {
      buckets.last.amount = InvoiceMath.round2(buckets.last.amount + drift);
    }
    return buckets.where((b) => b.amount > 0).toList();
  }

  static void _taxTotals(_Writer w, InvoiceXmlInput input) {
    final totals = input.totals;
    final reasons = <String, String>{};
    for (final line in input.invoice.lines) {
      if (line.vatCategory != 'S' && line.exemptionReason.trim().isNotEmpty) {
        reasons.putIfAbsent(line.vatCategory, () => line.exemptionReason);
      }
    }

    w.open('cac:TaxTotal');
    w.leaf('cbc:TaxAmount', _money(totals.vatAmount), attrs: _sar);
    w.close('cac:TaxTotal');

    w.open('cac:TaxTotal');
    w.leaf('cbc:TaxAmount', _money(totals.vatAmount), attrs: _sar);
    for (final item in totals.breakdown) {
      w.open('cac:TaxSubtotal');
      w.leaf('cbc:TaxableAmount', _money(item.taxable), attrs: _sar);
      w.leaf('cbc:TaxAmount', _money(item.vat), attrs: _sar);
      _taxCategory(w, item.category, item.rate, reason: reasons[item.category]);
      w.close('cac:TaxSubtotal');
    }
    w.close('cac:TaxTotal');
  }

  static void _taxCategory(
    _Writer w,
    String category,
    double rate, {
    String? reason,
    String tag = 'cac:TaxCategory',
  }) {
    w.open(tag);
    w.leaf('cbc:ID', category);
    w.leaf('cbc:Percent', _percent(rate));
    if (reason != null && reason.trim().isNotEmpty) {
      w.leaf('cbc:TaxExemptionReason', reason);
    }
    _taxScheme(w);
    w.close(tag);
  }

  static void _monetaryTotal(_Writer w, InvoiceTotals t) {
    w.open('cac:LegalMonetaryTotal');
    w.leaf('cbc:LineExtensionAmount', _money(t.subtotal), attrs: _sar);
    w.leaf('cbc:TaxExclusiveAmount', _money(t.taxableAmount), attrs: _sar);
    w.leaf('cbc:TaxInclusiveAmount', _money(t.total), attrs: _sar);
    w.leaf('cbc:AllowanceTotalAmount', _money(t.discountTotal), attrs: _sar);
    w.leaf('cbc:PrepaidAmount', _money(0), attrs: _sar);
    w.leaf('cbc:PayableAmount', _money(t.total), attrs: _sar);
    w.close('cac:LegalMonetaryTotal');
  }

  /// Lines carry the gross amount (quantity x price); discounts appear once, as
  /// the document-level allowances. Line tax is on the discounted net.
  static void _lines(_Writer w, InvoiceXmlInput input) {
    final lines = input.invoice.lines;
    final totals = input.totals;
    for (var i = 0; i < lines.length; i++) {
      final InvoiceLine line = lines[i];
      final gross = InvoiceMath.round2(line.quantity * line.unitPrice);
      final net = i < totals.lineNet.length ? totals.lineNet[i] : gross;
      final vat = i < totals.lineVat.length ? totals.lineVat[i] : 0.0;
      final rate = line.vatCategory == 'S' ? line.vatRate : 0.0;
      final name = line.description.trim().isNotEmpty
          ? line.description
          : line.descriptionAr;

      w.open('cac:InvoiceLine');
      w.leaf('cbc:ID', '${i + 1}');
      w.leaf(
        'cbc:InvoicedQuantity',
        _quantity(line.quantity),
        attrs: <String, String>{'unitCode': _unitCode(line.unit)},
      );
      w.leaf('cbc:LineExtensionAmount', _money(gross), attrs: _sar);
      w.open('cac:TaxTotal');
      w.leaf('cbc:TaxAmount', _money(vat), attrs: _sar);
      w.leaf('cbc:RoundingAmount', _money(net + vat), attrs: _sar);
      w.close('cac:TaxTotal');
      w.open('cac:Item');
      w.leaf('cbc:Name', name);
      _taxCategory(w, line.vatCategory, rate, tag: 'cac:ClassifiedTaxCategory');
      w.close('cac:Item');
      w.open('cac:Price');
      w.leaf('cbc:PriceAmount', _price(line.unitPrice), attrs: _sar);
      w.close('cac:Price');
      w.close('cac:InvoiceLine');
    }
  }

  static const Map<String, String> _sar = <String, String>{'currencyID': 'SAR'};

  static String _unitCode(String unit) => switch (unit.trim().toLowerCase()) {
    'hour' || 'hr' || 'h' => 'HUR',
    'day' => 'DAY',
    'month' => 'MON',
    'm' || 'meter' || 'metre' => 'MTR',
    'kg' => 'KGM',
    _ => 'PCE',
  };

  static String _date(DateTime v) =>
      '${v.year.toString().padLeft(4, '0')}-${_two(v.month)}-${_two(v.day)}';

  static String _time(DateTime v) =>
      '${_two(v.hour)}:${_two(v.minute)}:${_two(v.second)}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _money(double v) => InvoiceMath.round2(v).toStringAsFixed(2);

  static String _percent(double rate) => _trimmed(rate, 2, 2);

  static String _quantity(double v) => _trimmed(v, 4, 2);

  static String _price(double v) => _trimmed(v, 4, 2);

  /// Fixed-point text with at most [max] and at least [min] decimals.
  static String _trimmed(double v, int max, int min) {
    var s = v.toStringAsFixed(max);
    final dot = s.indexOf('.');
    var end = s.length;
    while (end - dot - 1 > min && s.codeUnitAt(end - 1) == 0x30) {
      end--;
    }
    s = s.substring(0, end);
    return s;
  }

  /// Escaped text content / attribute value: Western digits, no characters
  /// that are illegal in XML 1.0, and the five predefined entities escaped.
  static String _text(String raw) => _escape(raw);
}

class _Bucket {
  _Bucket(this.category, this.rate, this.amount);

  final String category;
  final double rate;
  double amount;
}

String _escape(String raw) {
  final source = NumeralNormalizer.toWesternDigits(raw);
  final out = StringBuffer();
  for (final r in source.runes) {
    final legal =
        r == 0x9 ||
        r == 0xA ||
        r == 0xD ||
        (r >= 0x20 && r <= 0xD7FF) ||
        (r >= 0xE000 && r <= 0xFFFD) ||
        (r >= 0x10000 && r <= 0x10FFFF);
    if (!legal) continue;
    switch (r) {
      case 0x26:
        out.write('&amp;');
      case 0x3C:
        out.write('&lt;');
      case 0x3E:
        out.write('&gt;');
      case 0x22:
        out.write('&quot;');
      case 0x27:
        out.write('&apos;');
      default:
        out.writeCharCode(r);
    }
  }
  return out.toString();
}

/// Minimal indented XML writer with escaping.
class _Writer {
  final StringBuffer _buffer = StringBuffer();
  int _depth = 0;

  void raw(String line) => _buffer.write('$line\n');

  void _indent() {
    for (var i = 0; i < _depth; i++) {
      _buffer.write('  ');
    }
  }

  String _attrs(Map<String, String>? attrs) {
    if (attrs == null || attrs.isEmpty) return '';
    final out = StringBuffer();
    attrs.forEach((k, v) => out.write(' $k="${_escape(v)}"'));
    return out.toString();
  }

  void open(String tag, {Map<String, String>? attrs}) {
    _indent();
    _buffer.write('<$tag${_attrs(attrs)}>\n');
    _depth++;
  }

  void close(String tag) {
    _depth--;
    _indent();
    _buffer.write('</$tag>\n');
  }

  void leaf(String tag, String value, {Map<String, String>? attrs}) {
    _indent();
    _buffer.write('<$tag${_attrs(attrs)}>${_escape(value)}</$tag>\n');
  }

  @override
  String toString() => _buffer.toString();
}
