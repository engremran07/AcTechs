import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/invoices/domain/invoice_math.dart';

const testSeller = InvoiceProfile(
  sellerNameEn: 'Cool Breeze AC Services',
  sellerNameAr: 'خدمات النسيم البارد للتكييف',
  vatNumber: '300000000000003',
  vatRegistered: true,
  crNumber: '1010000000',
  streetEn: 'King Fahd Road',
  streetAr: 'طريق الملك فهد',
  buildingNumber: '1234',
  districtEn: 'Al Olaya',
  districtAr: 'العليا',
  cityEn: 'Riyadh',
  cityAr: 'الرياض',
  postalCode: '12211',
  phone: '+966501234567',
  email: 'billing@coolbreeze.example',
  bankName: 'Al Rajhi Bank',
  iban: 'SA0380000000608010167519',
  termsEn: 'Payment due within 14 days of the issue date.',
  termsAr: 'يستحق الدفع خلال أربعة عشر يوماً من تاريخ الإصدار.',
  footerEn: 'Thank you for your business',
  footerAr: 'شكراً لتعاملكم معنا',
);

const testBranding = AppBrandingConfig(
  companyName: 'Cool Breeze',
  phoneNumber: '+966501234567',
  logoBase64: '',
);

List<InvoiceLine> testLines({int count = 2, String category = 'S'}) => [
  for (var i = 0; i < count; i++)
    InvoiceLine(
      description: 'Split AC installation #${i + 1}',
      descriptionAr: 'تركيب مكيف سبليت رقم ${i + 1}',
      quantity: 2,
      unitPrice: 150,
      discount: i == 0 ? 10 : 0,
      vatCategory: category,
      vatRate: category == 'S' ? 15 : 0,
    ),
];

/// A document with totals computed by [InvoiceMath], as the repository stores.
InvoiceModel testInvoice({
  InvoiceKind kind = InvoiceKind.taxInvoice,
  int lineCount = 2,
  String number = 'INV-2026-000001',
  String vatMode = 'vat',
  String language = 'ar',
  String qrBase64 = '',
  double amountPaid = 0,
  InvoiceStatus status = InvoiceStatus.issued,
  String customerName = 'Ahmed Trading',
  String customerNameAr = 'أحمد للتجارة',
  String customerVat = '300000000000003',
  String linkedCompanyInvoiceNumber = '',
}) {
  final isVat =
      vatMode == 'vat' &&
      kind != InvoiceKind.nonVatInvoice &&
      kind != InvoiceKind.cashReceipt;
  final lines = testLines(count: lineCount);
  final totals = InvoiceMath.compute(lines, vat: isVat);
  return InvoiceModel(
    id: 'inv-1',
    number: number,
    kind: kind,
    status: status,
    vatMode: vatMode,
    issueDate: DateTime(2026, 12, 8, 14, 30, 5),
    supplyDate: DateTime(2026, 12, 7),
    dueDate: DateTime(2026, 12, 22),
    customerName: customerName,
    customerNameAr: customerNameAr,
    customerVat: customerVat,
    customerPhone: '+966555000111',
    customerAddress: 'Riyadh, Al Malaz',
    linkedCompanyInvoiceNumber: linkedCompanyInvoiceNumber,
    lines: lines,
    subtotal: totals.subtotal,
    discountTotal: totals.discountTotal,
    taxableAmount: totals.taxableAmount,
    vatAmount: totals.vatAmount,
    total: totals.total,
    amountPaid: amountPaid,
    language: language,
    qrBase64: qrBase64,
  );
}
