import 'package:ac_techs/core/models/models.dart';

/// Legacy print supplement, never a choice between English and Arabic.
/// Both are always printed; Urdu can add a third language for existing records.
enum InvoiceLanguage {
  arabic,
  urdu;

  /// Persisted code, matching `InvoiceModel.language` ('ar' | 'ur').
  String get code => this == InvoiceLanguage.urdu ? 'ur' : 'ar';

  static InvoiceLanguage fromCode(String? code) =>
      code == 'ur' ? InvoiceLanguage.urdu : InvoiceLanguage.arabic;
}

/// Every printed string key. Strings live in the const maps of
/// [InvoiceLabels]; they are embedded (not ARB) because they are printed on
/// documents regardless of the app language.
enum InvoiceLabel {
  taxInvoice,
  simplifiedInvoice,
  invoice,
  creditNote,
  debitNote,
  cashReceipt,
  draft,
  cancelled,
  invoiceNumber,
  issueDate,
  supplyDate,
  dueDate,
  seller,
  customer,
  vatNumber,
  customerVatNumber,
  crNumber,
  address,
  phone,
  email,
  itemNumber,
  description,
  quantity,
  unitPrice,
  discount,
  vatRate,
  vatAmount,
  lineTotal,
  vatBreakdown,
  category,
  taxableAmount,
  subtotal,
  discountTotal,
  totalVat,
  total,
  amountPaid,
  balanceDue,
  paymentMethod,
  cash,
  bank,
  card,
  other,
  bankDetails,
  bankName,
  iban,
  terms,
  notes,
  companyInvoiceNumber,
  referenceInvoice,
  reason,
  qrCode,
  currencyNote,
  disclaimer,
  page,
  pageOf,
  standardRated,
  zeroRated,
  exempt,
  outOfScope,
}

/// Embedded English / Arabic / Urdu print labels.
class InvoiceLabels {
  const InvoiceLabels._();

  static const String disclaimerEn =
      'Not a ZATCA-certified e-invoicing solution; Phase 1 level output';

  static const Map<InvoiceLabel, String> en = {
    InvoiceLabel.taxInvoice: 'Tax Invoice',
    InvoiceLabel.simplifiedInvoice: 'Simplified Tax Invoice',
    InvoiceLabel.invoice: 'Invoice',
    InvoiceLabel.creditNote: 'Credit Note',
    InvoiceLabel.debitNote: 'Debit Note',
    InvoiceLabel.cashReceipt: 'Cash Receipt',
    InvoiceLabel.draft: 'DRAFT',
    InvoiceLabel.cancelled: 'CANCELLED',
    InvoiceLabel.invoiceNumber: 'Number',
    InvoiceLabel.issueDate: 'Issue date',
    InvoiceLabel.supplyDate: 'Supply date',
    InvoiceLabel.dueDate: 'Due date',
    InvoiceLabel.seller: 'Seller',
    InvoiceLabel.customer: 'Customer',
    InvoiceLabel.vatNumber: 'VAT No.',
    InvoiceLabel.customerVatNumber: 'Customer VAT No.',
    InvoiceLabel.crNumber: 'CR No.',
    InvoiceLabel.address: 'Address',
    InvoiceLabel.phone: 'Phone',
    InvoiceLabel.email: 'Email',
    InvoiceLabel.itemNumber: '#',
    InvoiceLabel.description: 'Description',
    InvoiceLabel.quantity: 'Qty',
    InvoiceLabel.unitPrice: 'Unit price',
    InvoiceLabel.discount: 'Discount',
    InvoiceLabel.vatRate: 'VAT %',
    InvoiceLabel.vatAmount: 'VAT',
    InvoiceLabel.lineTotal: 'Total',
    InvoiceLabel.vatBreakdown: 'VAT breakdown',
    InvoiceLabel.category: 'Category',
    InvoiceLabel.taxableAmount: 'Taxable amount',
    InvoiceLabel.subtotal: 'Subtotal',
    InvoiceLabel.discountTotal: 'Total discount',
    InvoiceLabel.totalVat: 'Total VAT',
    InvoiceLabel.total: 'Total',
    InvoiceLabel.amountPaid: 'Amount paid',
    InvoiceLabel.balanceDue: 'Balance due',
    InvoiceLabel.paymentMethod: 'Payment method',
    InvoiceLabel.cash: 'Cash',
    InvoiceLabel.bank: 'Bank transfer',
    InvoiceLabel.card: 'Card',
    InvoiceLabel.other: 'Other',
    InvoiceLabel.bankDetails: 'Bank details',
    InvoiceLabel.bankName: 'Bank',
    InvoiceLabel.iban: 'IBAN',
    InvoiceLabel.terms: 'Terms and conditions',
    InvoiceLabel.notes: 'Notes',
    InvoiceLabel.companyInvoiceNumber: 'Company invoice no.',
    InvoiceLabel.referenceInvoice: 'Original invoice',
    InvoiceLabel.reason: 'Reason',
    InvoiceLabel.qrCode: 'QR code',
    InvoiceLabel.currencyNote: 'All amounts in Saudi Riyal (SAR)',
    InvoiceLabel.disclaimer: disclaimerEn,
    InvoiceLabel.page: 'Page',
    InvoiceLabel.pageOf: 'of',
    InvoiceLabel.standardRated: 'Standard rated',
    InvoiceLabel.zeroRated: 'Zero rated',
    InvoiceLabel.exempt: 'Exempt',
    InvoiceLabel.outOfScope: 'Outside scope',
  };

  static const Map<InvoiceLabel, String> ar = {
    InvoiceLabel.taxInvoice: 'فاتورة ضريبية',
    InvoiceLabel.simplifiedInvoice: 'فاتورة ضريبية مبسطة',
    InvoiceLabel.invoice: 'فاتورة',
    InvoiceLabel.creditNote: 'إشعار دائن',
    InvoiceLabel.debitNote: 'إشعار مدين',
    InvoiceLabel.cashReceipt: 'سند قبض نقدي',
    InvoiceLabel.draft: 'مسودة',
    InvoiceLabel.cancelled: 'ملغاة',
    InvoiceLabel.invoiceNumber: 'الرقم',
    InvoiceLabel.issueDate: 'تاريخ الإصدار',
    InvoiceLabel.supplyDate: 'تاريخ التوريد',
    InvoiceLabel.dueDate: 'تاريخ الاستحقاق',
    InvoiceLabel.seller: 'البائع',
    InvoiceLabel.customer: 'العميل',
    InvoiceLabel.vatNumber: 'الرقم الضريبي',
    InvoiceLabel.customerVatNumber: 'الرقم الضريبي للعميل',
    InvoiceLabel.crNumber: 'السجل التجاري',
    InvoiceLabel.address: 'العنوان',
    InvoiceLabel.phone: 'الهاتف',
    InvoiceLabel.email: 'البريد الإلكتروني',
    InvoiceLabel.itemNumber: '#',
    InvoiceLabel.description: 'الوصف',
    InvoiceLabel.quantity: 'الكمية',
    InvoiceLabel.unitPrice: 'سعر الوحدة',
    InvoiceLabel.discount: 'الخصم',
    InvoiceLabel.vatRate: 'الضريبة %',
    InvoiceLabel.vatAmount: 'الضريبة',
    InvoiceLabel.lineTotal: 'الإجمالي',
    InvoiceLabel.vatBreakdown: 'تفاصيل ضريبة القيمة المضافة',
    InvoiceLabel.category: 'الفئة',
    InvoiceLabel.taxableAmount: 'المبلغ الخاضع للضريبة',
    InvoiceLabel.subtotal: 'المجموع الفرعي',
    InvoiceLabel.discountTotal: 'إجمالي الخصم',
    InvoiceLabel.totalVat: 'إجمالي الضريبة',
    InvoiceLabel.total: 'الإجمالي',
    InvoiceLabel.amountPaid: 'المبلغ المدفوع',
    InvoiceLabel.balanceDue: 'المبلغ المتبقي',
    InvoiceLabel.paymentMethod: 'طريقة الدفع',
    InvoiceLabel.cash: 'نقداً',
    InvoiceLabel.bank: 'تحويل بنكي',
    InvoiceLabel.card: 'بطاقة',
    InvoiceLabel.other: 'أخرى',
    InvoiceLabel.bankDetails: 'البيانات البنكية',
    InvoiceLabel.bankName: 'البنك',
    InvoiceLabel.iban: 'الآيبان',
    InvoiceLabel.terms: 'الشروط والأحكام',
    InvoiceLabel.notes: 'ملاحظات',
    InvoiceLabel.companyInvoiceNumber: 'رقم فاتورة الشركة',
    InvoiceLabel.referenceInvoice: 'الفاتورة الأصلية',
    InvoiceLabel.reason: 'السبب',
    InvoiceLabel.qrCode: 'رمز الاستجابة السريعة',
    InvoiceLabel.currencyNote: 'جميع المبالغ بالريال السعودي',
    InvoiceLabel.disclaimer:
        'ليس حلاً معتمداً من هيئة الزكاة والضريبة والجمارك للفوترة '
        'الإلكترونية؛ مخرجات بمستوى المرحلة الأولى',
    InvoiceLabel.page: 'صفحة',
    InvoiceLabel.pageOf: 'من',
    InvoiceLabel.standardRated: 'خاضع للنسبة الأساسية',
    InvoiceLabel.zeroRated: 'خاضع لنسبة الصفر',
    InvoiceLabel.exempt: 'معفى',
    InvoiceLabel.outOfScope: 'خارج النطاق',
  };

  static const Map<InvoiceLabel, String> ur = {
    InvoiceLabel.taxInvoice: 'ٹیکس انوائس',
    InvoiceLabel.simplifiedInvoice: 'سادہ ٹیکس انوائس',
    InvoiceLabel.invoice: 'انوائس',
    InvoiceLabel.creditNote: 'کریڈٹ نوٹ',
    InvoiceLabel.debitNote: 'ڈیبٹ نوٹ',
    InvoiceLabel.cashReceipt: 'نقد رسید',
    InvoiceLabel.draft: 'مسودہ',
    InvoiceLabel.cancelled: 'منسوخ',
    InvoiceLabel.invoiceNumber: 'نمبر',
    InvoiceLabel.issueDate: 'تاریخ اجراء',
    InvoiceLabel.supplyDate: 'تاریخ فراہمی',
    InvoiceLabel.dueDate: 'آخری تاریخ ادائیگی',
    InvoiceLabel.seller: 'فروخت کنندہ',
    InvoiceLabel.customer: 'گاہک',
    InvoiceLabel.vatNumber: 'ٹیکس نمبر',
    InvoiceLabel.customerVatNumber: 'گاہک کا ٹیکس نمبر',
    InvoiceLabel.crNumber: 'کمرشل رجسٹریشن نمبر',
    InvoiceLabel.address: 'پتہ',
    InvoiceLabel.phone: 'فون',
    InvoiceLabel.email: 'ای میل',
    InvoiceLabel.itemNumber: '#',
    InvoiceLabel.description: 'تفصیل',
    InvoiceLabel.quantity: 'مقدار',
    InvoiceLabel.unitPrice: 'فی یونٹ قیمت',
    InvoiceLabel.discount: 'رعایت',
    InvoiceLabel.vatRate: 'ٹیکس %',
    InvoiceLabel.vatAmount: 'ٹیکس',
    InvoiceLabel.lineTotal: 'کل',
    InvoiceLabel.vatBreakdown: 'ٹیکس کی تفصیل',
    InvoiceLabel.category: 'زمرہ',
    InvoiceLabel.taxableAmount: 'قابل ٹیکس رقم',
    InvoiceLabel.subtotal: 'ذیلی کل',
    InvoiceLabel.discountTotal: 'کل رعایت',
    InvoiceLabel.totalVat: 'کل ٹیکس',
    InvoiceLabel.total: 'کل رقم',
    InvoiceLabel.amountPaid: 'ادا شدہ رقم',
    InvoiceLabel.balanceDue: 'بقایا رقم',
    InvoiceLabel.paymentMethod: 'ادائیگی کا طریقہ',
    InvoiceLabel.cash: 'نقد',
    InvoiceLabel.bank: 'بینک ٹرانسفر',
    InvoiceLabel.card: 'کارڈ',
    InvoiceLabel.other: 'دیگر',
    InvoiceLabel.bankDetails: 'بینک کی تفصیلات',
    InvoiceLabel.bankName: 'بینک',
    InvoiceLabel.iban: 'آئی بی اے این',
    InvoiceLabel.terms: 'شرائط و ضوابط',
    InvoiceLabel.notes: 'نوٹس',
    InvoiceLabel.companyInvoiceNumber: 'کمپنی انوائس نمبر',
    InvoiceLabel.referenceInvoice: 'اصل انوائس',
    InvoiceLabel.reason: 'وجہ',
    InvoiceLabel.qrCode: 'کیو آر کوڈ',
    InvoiceLabel.currencyNote: 'تمام رقوم سعودی ریال میں',
    InvoiceLabel.disclaimer:
        'زکاۃ، ٹیکس اور کسٹمز اتھارٹی (زاتکا) سے تصدیق شدہ ای انوائسنگ حل '
        'نہیں؛ مرحلہ اول کی سطح کا آؤٹ پٹ',
    InvoiceLabel.page: 'صفحہ',
    InvoiceLabel.pageOf: 'از',
    InvoiceLabel.standardRated: 'معیاری شرح',
    InvoiceLabel.zeroRated: 'صفر شرح',
    InvoiceLabel.exempt: 'مستثنیٰ',
    InvoiceLabel.outOfScope: 'دائرہ کار سے باہر',
  };

  static String english(InvoiceLabel key) => en[key] ?? '';
  static String arabic(InvoiceLabel key) => ar[key] ?? '';
  static String urdu(InvoiceLabel key) => ur[key] ?? '';

  /// Arabic label, with the Urdu label appended inline when [language] is
  /// Urdu. Both scripts share the RTL font, so one line keeps pages compact.
  static String rtlLine(InvoiceLabel key, InvoiceLanguage language) {
    final arLabel = arabic(key);
    if (language != InvoiceLanguage.urdu) return arLabel;
    final urLabel = urdu(key);
    if (urLabel.isEmpty || urLabel == arLabel) return arLabel;
    return '$arLabel / $urLabel';
  }

  /// Label lines in print order: English, then the RTL line (Arabic always,
  /// with Urdu inline when [language] is Urdu).
  static List<String> lines(InvoiceLabel key, InvoiceLanguage language) => [
    english(key),
    rtlLine(key, language),
  ];

  /// The label in a single [language] (Arabic or Urdu).
  static String inLanguage(InvoiceLabel key, InvoiceLanguage language) =>
      language == InvoiceLanguage.urdu ? urdu(key) : arabic(key);

  static InvoiceLabel titleKey(InvoiceKind kind) => switch (kind) {
    InvoiceKind.taxInvoice => InvoiceLabel.taxInvoice,
    InvoiceKind.simplifiedInvoice => InvoiceLabel.simplifiedInvoice,
    InvoiceKind.nonVatInvoice => InvoiceLabel.invoice,
    InvoiceKind.creditNote => InvoiceLabel.creditNote,
    InvoiceKind.debitNote => InvoiceLabel.debitNote,
    InvoiceKind.cashReceipt => InvoiceLabel.cashReceipt,
  };

  static InvoiceLabel paymentMethodKey(String method) => switch (method) {
    'bank' => InvoiceLabel.bank,
    'card' => InvoiceLabel.card,
    'other' => InvoiceLabel.other,
    _ => InvoiceLabel.cash,
  };

  static InvoiceLabel categoryKey(String category) => switch (category) {
    'Z' => InvoiceLabel.zeroRated,
    'E' => InvoiceLabel.exempt,
    'O' => InvoiceLabel.outOfScope,
    _ => InvoiceLabel.standardRated,
  };
}
