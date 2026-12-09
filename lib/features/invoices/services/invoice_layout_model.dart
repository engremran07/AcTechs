import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/features/invoices/domain/invoice_math.dart';
import 'package:ac_techs/features/invoices/domain/zatca_tlv.dart';
import 'package:ac_techs/features/invoices/services/invoice_labels.dart';

/// One printed line row; every figure is already formatted (Western digits).
class InvoiceLayoutLine {
  const InvoiceLayoutLine({
    required this.index,
    required this.description,
    required this.descriptionAr,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.discount,
    required this.vatRate,
    required this.vatAmount,
    required this.total,
  });

  final String index;
  final String description;
  final String descriptionAr;
  final String quantity;
  final String unit;
  final String unitPrice;
  final String discount;
  final String vatRate;
  final String vatAmount;

  /// Net of discount, plus VAT on VAT documents.
  final String total;
}

/// One row of the VAT breakdown table.
class InvoiceLayoutVatRow {
  const InvoiceLayoutVatRow({
    required this.categoryKey,
    required this.rate,
    required this.taxable,
    required this.vat,
  });

  final InvoiceLabel categoryKey;
  final String rate;
  final String taxable;
  final String vat;
}

/// Pure description of what an invoice document prints. The PDF builder only
/// renders this model, so every layout rule (no VAT number, VAT columns or QR
/// on non-VAT documents) is testable without a PDF.
class InvoiceLayoutModel {
  const InvoiceLayoutModel({
    required this.kind,
    required this.titleKey,
    required this.hasVatSection,
    required this.hasVatColumn,
    required this.hasQr,
    required this.qrBase64,
    required this.showSellerVat,
    required this.showCustomerVat,
    required this.showSupplyDate,
    required this.showDueDate,
    required this.showCustomer,
    required this.showReference,
    required this.showLinkedCompanyInvoice,
    required this.showBank,
    required this.showTerms,
    required this.showNote,
    required this.showDiscountRow,
    required this.showBalanceRow,
    required this.stamp,
    required this.number,
    required this.issueDate,
    required this.supplyDate,
    required this.dueDate,
    required this.sellerNameEn,
    required this.sellerNameAr,
    required this.sellerAddressEn,
    required this.sellerAddressAr,
    required this.sellerVat,
    required this.sellerCr,
    required this.sellerPhone,
    required this.sellerEmail,
    required this.customerName,
    required this.customerNameAr,
    required this.customerVat,
    required this.customerPhone,
    required this.customerAddress,
    required this.linkedCompanyInvoice,
    required this.referenceNumber,
    required this.referenceReason,
    required this.paymentMethodKey,
    required this.bankName,
    required this.iban,
    required this.termsEn,
    required this.termsAr,
    required this.footerEn,
    required this.footerAr,
    required this.note,
    required this.lines,
    required this.vatRows,
    required this.subtotal,
    required this.discountTotal,
    required this.taxable,
    required this.vat,
    required this.total,
    required this.paid,
    required this.balance,
  });

  final InvoiceKind kind;
  final InvoiceLabel titleKey;

  /// VAT number, VAT breakdown table and VAT totals rows are printed.
  final bool hasVatSection;

  /// Per-line VAT % and VAT amount columns are printed.
  final bool hasVatColumn;

  /// A QR code is printed ([qrBase64] holds its payload).
  final bool hasQr;
  final String qrBase64;
  final bool showSellerVat;
  final bool showCustomerVat;
  final bool showSupplyDate;
  final bool showDueDate;
  final bool showCustomer;

  /// Credit/debit note reference to the original invoice.
  final bool showReference;
  final bool showLinkedCompanyInvoice;
  final bool showBank;
  final bool showTerms;
  final bool showNote;
  final bool showDiscountRow;
  final bool showBalanceRow;

  /// `draft` or `cancelled` watermark label, or null for an issued document.
  final InvoiceLabel? stamp;

  final String number;
  final String issueDate;
  final String supplyDate;
  final String dueDate;
  final String sellerNameEn;
  final String sellerNameAr;
  final String sellerAddressEn;
  final String sellerAddressAr;
  final String sellerVat;
  final String sellerCr;
  final String sellerPhone;
  final String sellerEmail;
  final String customerName;
  final String customerNameAr;
  final String customerVat;
  final String customerPhone;
  final String customerAddress;
  final String linkedCompanyInvoice;
  final String referenceNumber;
  final String referenceReason;
  final InvoiceLabel paymentMethodKey;
  final String bankName;
  final String iban;
  final String termsEn;
  final String termsAr;
  final String footerEn;
  final String footerAr;
  final String note;
  final List<InvoiceLayoutLine> lines;
  final List<InvoiceLayoutVatRow> vatRows;
  final String subtotal;
  final String discountTotal;
  final String taxable;
  final String vat;
  final String total;
  final String paid;
  final String balance;

  /// Number of columns in the line table.
  int get lineColumnCount => hasVatColumn ? 8 : 6;

  /// Builds the layout of [invoice] for [seller]. [fallbackSellerName] and
  /// [fallbackSellerPhone] (the app branding) fill an empty seller profile.
  /// [referenceNumber] is the number of the original invoice for credit and
  /// debit notes. A VAT document without a stored QR gets a Phase 1 TLV
  /// payload.
  factory InvoiceLayoutModel.from(
    InvoiceModel invoice,
    InvoiceProfile seller, {
    String fallbackSellerName = '',
    String fallbackSellerPhone = '',
    String referenceNumber = '',
  }) {
    final isVat = invoice.isVat;
    final sellerNameEn = _clean(
      seller.sellerNameEn.trim().isNotEmpty
          ? seller.sellerNameEn
          : fallbackSellerName,
    );
    final sellerNameAr = _clean(seller.sellerNameAr);
    final sellerVat = isVat ? _clean(seller.vatNumber) : '';

    final figures = _lineFigures(invoice, isVat);

    final storedQr = invoice.qrBase64.trim();
    var qr = '';
    if (isVat) {
      qr = storedQr.isNotEmpty
          ? storedQr
          : _fallbackQr(
              sellerName: sellerNameAr.isNotEmpty ? sellerNameAr : sellerNameEn,
              vatNumber: sellerVat,
              timestamp:
                  invoice.issueDate ?? invoice.createdAt ?? DateTime.now(),
              total: invoice.total,
              vatAmount: invoice.vatAmount,
            );
    }

    final customerName = _clean(invoice.customerName);
    final customerNameAr = _clean(invoice.customerNameAr);
    final customerPhone = _clean(invoice.customerPhone);
    final customerAddress = _clean(invoice.customerAddress);
    final customerVat = isVat ? _clean(invoice.customerVat) : '';

    final bankName = _clean(seller.bankName);
    final iban = _clean(seller.iban);
    final termsEn = _paragraph(seller.termsEn);
    final termsAr = _paragraph(seller.termsAr);
    final isReceipt = invoice.kind == InvoiceKind.cashReceipt;
    final supplyDate = _date(invoice.supplyDate);
    final dueDate = _date(invoice.dueDate);
    final issueDate = _date(invoice.issueDate);

    return InvoiceLayoutModel(
      kind: invoice.kind,
      titleKey: InvoiceLabels.titleKey(invoice.kind),
      hasVatSection: isVat,
      hasVatColumn: isVat,
      hasQr: isVat && qr.isNotEmpty,
      qrBase64: qr,
      showSellerVat: isVat && sellerVat.isNotEmpty,
      showCustomerVat: customerVat.isNotEmpty,
      showSupplyDate: supplyDate.isNotEmpty && supplyDate != issueDate,
      showDueDate: dueDate.isNotEmpty,
      showCustomer:
          customerName.isNotEmpty ||
          customerNameAr.isNotEmpty ||
          customerPhone.isNotEmpty ||
          customerAddress.isNotEmpty ||
          customerVat.isNotEmpty,
      showReference: invoice.isCreditOrDebitNote,
      showLinkedCompanyInvoice: invoice.linkedCompanyInvoiceNumber
          .trim()
          .isNotEmpty,
      showBank: iban.isNotEmpty || bankName.isNotEmpty,
      showTerms: termsEn.isNotEmpty || termsAr.isNotEmpty,
      showNote: _clean(invoice.note).isNotEmpty,
      showDiscountRow: invoice.discountTotal > 0.004,
      showBalanceRow: !isReceipt,
      stamp: switch (invoice.status) {
        InvoiceStatus.draft => InvoiceLabel.draft,
        InvoiceStatus.cancelled => InvoiceLabel.cancelled,
        InvoiceStatus.issued => null,
      },
      number: _clean(invoice.number),
      issueDate: issueDate,
      supplyDate: supplyDate,
      dueDate: dueDate,
      sellerNameEn: sellerNameEn,
      sellerNameAr: sellerNameAr,
      sellerAddressEn: _address([
        seller.buildingNumber,
        seller.streetEn,
        seller.districtEn,
        seller.cityEn,
        seller.postalCode,
        seller.country,
      ], ', '),
      sellerAddressAr: _address([
        seller.buildingNumber,
        seller.streetAr,
        seller.districtAr,
        seller.cityAr,
        seller.postalCode,
      ], '، '),
      sellerVat: sellerVat,
      sellerCr: _clean(seller.crNumber),
      sellerPhone: _clean(
        seller.phone.trim().isNotEmpty ? seller.phone : fallbackSellerPhone,
      ),
      sellerEmail: _clean(seller.email),
      customerName: customerName,
      customerNameAr: customerNameAr,
      customerVat: customerVat,
      customerPhone: customerPhone,
      customerAddress: customerAddress,
      linkedCompanyInvoice: _clean(invoice.linkedCompanyInvoiceNumber),
      referenceNumber: _clean(referenceNumber),
      referenceReason: _clean(invoice.referenceReason),
      paymentMethodKey: InvoiceLabels.paymentMethodKey(invoice.paymentMethod),
      bankName: bankName,
      iban: iban,
      termsEn: termsEn,
      termsAr: termsAr,
      footerEn: _paragraph(seller.footerEn),
      footerAr: _paragraph(seller.footerAr),
      note: _clean(invoice.note),
      lines: figures.lines,
      vatRows: figures.vatRows,
      subtotal: money(invoice.subtotal),
      discountTotal: money(invoice.discountTotal),
      taxable: money(invoice.taxableAmount),
      vat: money(invoice.vatAmount),
      total: money(invoice.total),
      paid: money(invoice.amountPaid),
      balance: money(invoice.balanceDue),
    );
  }

  /// Two-decimal amount with Western digits.
  static String money(double value) {
    final text = (value.abs() < 0.005 ? 0.0 : value).toStringAsFixed(2);
    return NumeralNormalizer.normalizeForDisplay(text);
  }

  /// Quantity without trailing zeros (at most 4 decimals).
  static String quantityText(double value) {
    var text = value.toStringAsFixed(4);
    if (text.contains('.')) {
      text = text.replaceFirst(RegExp(r'0+$'), '');
      text = text.replaceFirst(RegExp(r'\.$'), '');
    }
    return NumeralNormalizer.normalizeForDisplay(text);
  }

  static String _clean(String? value) {
    if (value == null) return '';
    return NumeralNormalizer.normalizeForDisplay(
      value.replaceAll(RegExp(r'\s+'), ' ').trim(),
    );
  }

  /// Preserve the owner's header/footer builder paragraphs in both scripts.
  static String _paragraph(String value) =>
      NumeralNormalizer.normalizeForDisplay(
        value
            .replaceAll('\r\n', '\n')
            .replaceAll('\r', '\n')
            .split('\n')
            .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
            .join('\n')
            .trim(),
      );

  static String _address(List<String> parts, String separator) =>
      parts.map(_clean).where((p) => p.isNotEmpty).join(separator);

  static String _date(DateTime? value) {
    if (value == null) return '';
    final d = value.day.toString().padLeft(2, '0');
    final m = value.month.toString().padLeft(2, '0');
    return '$d/$m/${value.year}';
  }

  /// Phase 1 TLV payload for a VAT document without a stored QR, or '' when
  /// a field exceeds the TLV limit (e.g. a very long seller name); the PDF
  /// then omits the QR instead of failing.
  static String _fallbackQr({
    required String sellerName,
    required String vatNumber,
    required DateTime timestamp,
    required double total,
    required double vatAmount,
  }) {
    try {
      return ZatcaTlv.buildQrBase64(
        sellerName: sellerName,
        vatNumber: vatNumber,
        timestampUtc: timestamp.toUtc(),
        total: total,
        vatAmount: vatAmount,
      );
    } on InvoiceException {
      return '';
    }
  }

  static ({List<InvoiceLayoutLine> lines, List<InvoiceLayoutVatRow> vatRows})
  _lineFigures(InvoiceModel invoice, bool isVat) {
    final nets = <double>[];
    final vats = <double>[];
    var vatRows = <InvoiceLayoutVatRow>[];
    try {
      final totals = InvoiceMath.compute(invoice.lines, vat: isVat);
      nets.addAll(totals.lineNet);
      vats.addAll(totals.lineVat);
      if (isVat) {
        vatRows = [
          for (final b in totals.breakdown)
            InvoiceLayoutVatRow(
              categoryKey: InvoiceLabels.categoryKey(b.category),
              rate: quantityText(b.rate),
              taxable: money(b.taxable),
              vat: money(b.vat),
            ),
        ];
      }
    } on Object {
      // Legacy or hand-edited lines that fail validation still print with the
      // stored document totals and plain per-line arithmetic.
      for (final line in invoice.lines) {
        final net = InvoiceMath.round2(
          line.quantity * line.unitPrice - line.discount,
        );
        nets.add(net);
        vats.add(
          isVat && line.vatCategory == 'S'
              ? InvoiceMath.round2(net * line.vatRate / 100)
              : 0,
        );
      }
    }

    final lines = <InvoiceLayoutLine>[];
    for (var i = 0; i < invoice.lines.length; i++) {
      final line = invoice.lines[i];
      final net = nets[i];
      final vat = vats[i];
      lines.add(
        InvoiceLayoutLine(
          index: '${i + 1}',
          description: _clean(line.description),
          descriptionAr: _clean(line.descriptionAr),
          quantity: quantityText(line.quantity),
          unit: _clean(line.unit),
          unitPrice: money(line.unitPrice),
          discount: money(line.discount),
          vatRate: line.vatCategory == 'S' ? quantityText(line.vatRate) : '0',
          vatAmount: money(vat),
          total: money(isVat ? net + vat : net),
        ),
      );
    }
    return (lines: lines, vatRows: vatRows);
  }
}
