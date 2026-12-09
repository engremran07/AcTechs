/// Second language printed next to English on every PDF report. `null`
/// callers mean English only.
enum ReportLanguage {
  urdu,
  arabic;

  String get code => this == ReportLanguage.urdu ? 'ur' : 'ar';

  static ReportLanguage? fromCode(String? code) => switch (code) {
    'ur' => ReportLanguage.urdu,
    'ar' => ReportLanguage.arabic,
    _ => null,
  };
}

/// One report label in all three languages. PDF labels stay embedded here
/// instead of ARB files because reports render in an isolate without context.
class ReportLabel {
  const ReportLabel(this.en, this.ur, this.ar);

  final String en;
  final String ur;
  final String ar;

  String? local(ReportLanguage? language) => switch (language) {
    ReportLanguage.urdu => ur,
    ReportLanguage.arabic => ar,
    null => null,
  };
}

class ReportLabels {
  ReportLabels._();

  static const jobsReportTitle = ReportLabel(
    'Jobs Report',
    'جابز رپورٹ',
    'تقرير الأعمال',
  );
  static const technicianStatementTitle = ReportLabel(
    'Technician Monthly Statement',
    'ٹیکنیشن ماہانہ اسٹیٹمنٹ',
    'كشف الفني الشهري',
  );
  static const companyStatementTitle = ReportLabel(
    'Company Statement',
    'کمپنی اسٹیٹمنٹ',
    'كشف حساب الشركة',
  );
  static const inOutDailyTitle = ReportLabel(
    'Daily In / Out Report',
    'روزانہ آمدن و اخراجات رپورٹ',
    'تقرير الوارد والصادر اليومي',
  );
  static const inOutMonthlyTitle = ReportLabel(
    'Monthly In / Out Report',
    'ماہانہ آمدن و اخراجات رپورٹ',
    'تقرير الوارد والصادر الشهري',
  );

  static const date = ReportLabel('Date', 'تاریخ', 'التاريخ');
  static const invoice = ReportLabel('Invoice', 'انوائس', 'الفاتورة');
  static const company = ReportLabel('Company', 'کمپنی', 'الشركة');
  static const client = ReportLabel('Client', 'کلائنٹ', 'العميل');
  static const technician = ReportLabel('Technician', 'ٹیکنیشن', 'الفني');
  static const split = ReportLabel('Split', 'اسپلٹ', 'سبليت');
  static const window = ReportLabel('Window', 'ونڈو', 'شباك');
  static const freestanding = ReportLabel(
    'Free-standing',
    'فری اسٹینڈنگ',
    'قائم',
  );
  static const cassette = ReportLabel('Cassette', 'کیسٹ', 'كاسيت');
  static const uninstall = ReportLabel('Uninstall', 'اتارنا', 'فك');
  static const units = ReportLabel('Units', 'یونٹس', 'الوحدات');
  static const charges = ReportLabel('Charges', 'چارجز', 'الرسوم');
  static const status = ReportLabel('Status', 'حالت', 'الحالة');
  static const type = ReportLabel('Type', 'قسم', 'النوع');
  static const payment = ReportLabel('Payment', 'ادائیگی', 'الدفع');

  static const statusOpen = ReportLabel('Open', 'کھلا', 'مفتوح');
  static const statusCompleted = ReportLabel('Completed', 'مکمل', 'مكتمل');
  static const statusPartial = ReportLabel('Partial', 'جزوی', 'جزئي');
  static const statusPostponed = ReportLabel('Postponed', 'مؤخر', 'مؤجل');
  static const statusCancelled = ReportLabel('Cancelled', 'منسوخ', 'ملغى');
  static const paid = ReportLabel('Paid', 'ادا شدہ', 'مدفوع');
  static const unpaid = ReportLabel('Unpaid', 'غیر ادا شدہ', 'غير مدفوع');

  static const totalJobs = ReportLabel(
    'Total Jobs',
    'کل جابز',
    'إجمالي الأعمال',
  );
  static const totalUnits = ReportLabel(
    'Total Units',
    'کل یونٹس',
    'إجمالي الوحدات',
  );
  static const totalCharges = ReportLabel(
    'Total Charges',
    'کل چارجز',
    'إجمالي الرسوم',
  );
  static const total = ReportLabel('Total', 'کل', 'الإجمالي');
  static const paidTotal = ReportLabel(
    'Paid Total',
    'ادا شدہ کل',
    'إجمالي المدفوع',
  );
  static const unpaidTotal = ReportLabel(
    'Unpaid Total',
    'غیر ادا شدہ کل',
    'إجمالي غير المدفوع',
  );
  static const summary = ReportLabel('Summary', 'خلاصہ', 'الملخص');
  static const unitsByType = ReportLabel(
    'Units by Type',
    'اقسام کے مطابق یونٹس',
    'الوحدات حسب النوع',
  );
  static const month = ReportLabel('Month', 'مہینہ', 'الشهر');
  static const phone = ReportLabel('Phone', 'فون', 'الهاتف');
  static const noRows = ReportLabel(
    'No entries',
    'کوئی اندراج نہیں',
    'لا توجد قيود',
  );

  static const moneyIn = ReportLabel(
    'In (Earnings)',
    'آمدن',
    'الوارد (الإيرادات)',
  );
  static const moneyOut = ReportLabel(
    'Out (Expenses)',
    'اخراجات',
    'الصادر (المصروفات)',
  );
  static const net = ReportLabel('Net', 'خالص', 'الصافي');
  static const category = ReportLabel('Category', 'زمرہ', 'الفئة');
  static const note = ReportLabel('Note', 'نوٹ', 'ملاحظة');
  static const amount = ReportLabel('Amount', 'رقم', 'المبلغ');
  static const work = ReportLabel('Work', 'کام', 'العمل');
  static const home = ReportLabel('Home', 'گھر', 'المنزل');
  static const workOut = ReportLabel(
    'Work Expenses',
    'کام کے اخراجات',
    'مصروفات العمل',
  );
  static const homeOut = ReportLabel(
    'Home Expenses',
    'گھر کے اخراجات',
    'مصروفات المنزل',
  );
  static const totalOut = ReportLabel(
    'Total Out',
    'کل اخراجات',
    'إجمالي الصادر',
  );
  static const installs = ReportLabel(
    'AC Installs',
    'اے سی انسٹالیشن',
    'تركيب المكيفات',
  );
  static const myShare = ReportLabel('My Share', 'میرا حصہ', 'حصتي');
  static const invoiceTotal = ReportLabel(
    'Invoice Total',
    'انوائس کل',
    'إجمالي الفاتورة',
  );

  /// Every label, so tests can scan the full vocabulary.
  static const List<ReportLabel> all = [
    jobsReportTitle,
    technicianStatementTitle,
    companyStatementTitle,
    inOutDailyTitle,
    inOutMonthlyTitle,
    date,
    invoice,
    company,
    client,
    technician,
    split,
    window,
    freestanding,
    cassette,
    uninstall,
    units,
    charges,
    status,
    type,
    payment,
    statusOpen,
    statusCompleted,
    statusPartial,
    statusPostponed,
    statusCancelled,
    paid,
    unpaid,
    totalJobs,
    totalUnits,
    totalCharges,
    total,
    paidTotal,
    unpaidTotal,
    summary,
    unitsByType,
    month,
    phone,
    noRows,
    moneyIn,
    moneyOut,
    net,
    category,
    note,
    amount,
    work,
    home,
    workOut,
    homeOut,
    totalOut,
    installs,
    myShare,
    invoiceTotal,
  ];

  /// Translation of a built-in category key, or null when none exists.
  static String? categoryLocal(String key, ReportLanguage? language) {
    if (language == null) return null;
    final table = language == ReportLanguage.urdu ? _categoryUr : _categoryAr;
    return table[key];
  }

  static const Map<String, String> _categoryAr = {
    'Installed Bracket': 'تثبيت حامل',
    'Installed Extra Pipe': 'تثبيت أنبوب إضافي',
    'Old AC Removal': 'إزالة مكيف قديم',
    'Old AC Installation': 'تثبيت مكيف قديم',
    'Sold Old AC': 'بيع مكيف قديم',
    'Sold Scrap': 'بيع خردة',
    'Food': 'طعام',
    'Petrol': 'وقود',
    'Pipes': 'أنابيب',
    'Tools': 'أدوات',
    'Tape': 'شريط',
    'Insulation': 'عزل',
    'Gas': 'غاز',
    'Other Consumables': 'مستهلكات أخرى',
    'House Rent': 'إيجار المنزل',
    'Other': 'أخرى',
    'Bread/Roti': 'خبز/روتي',
    'Meat': 'لحم',
    'Chicken': 'دجاج',
    'Tea': 'شاي',
    'Sugar': 'سكر',
    'Rice': 'أرز',
    'Vegetables': 'خضروات',
    'Cooking Oil': 'زيت طبخ',
    'Milk': 'حليب',
    'Spices': 'بهارات',
    'Other Groceries': 'بقالة أخرى',
  };

  static const Map<String, String> _categoryUr = {
    'Installed Bracket': 'بریکٹ انسٹال',
    'Installed Extra Pipe': 'اضافی پائپ انسٹال',
    'Old AC Removal': 'پرانا اے سی ہٹایا',
    'Old AC Installation': 'پرانا اے سی انسٹال',
    'Sold Old AC': 'پرانا اے سی فروخت',
    'Sold Scrap': 'سکریپ فروخت',
    'Food': 'کھانا',
    'Petrol': 'پٹرول',
    'Pipes': 'پائپس',
    'Tools': 'اوزار',
    'Tape': 'ٹیپ',
    'Insulation': 'انسولیشن',
    'Gas': 'گیس',
    'Other Consumables': 'دوسرے کنزیوم ایبلز',
    'House Rent': 'گھر کا کرایہ',
    'Other': 'دیگر',
    'Bread/Roti': 'روٹی',
    'Meat': 'گوشت',
    'Chicken': 'چکن',
    'Tea': 'چائے',
    'Sugar': 'چینی',
    'Rice': 'چاول',
    'Vegetables': 'سبزیاں',
    'Cooking Oil': 'کوکنگ آئل',
    'Milk': 'دودھ',
    'Spices': 'مصالحہ',
    'Other Groceries': 'دیگر کریانہ',
  };
}
