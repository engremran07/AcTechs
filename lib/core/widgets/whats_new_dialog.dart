import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/l10n/l10n.dart';

const double _kDialogMaxWidth = 480;
const double _kBadgeSize = 44;
const double _kFeatureIconBox = 36;
const double _kFeatureIconSize = 20;
const double _kFeatureIconTintAlpha = 0.14;

/// A single changelog bullet: a leading icon plus its en/ur/ar bodies.
class WhatsNewEntry {
  const WhatsNewEntry({
    required this.icon,
    required this.en,
    required this.ur,
    required this.ar,
  });

  final IconData icon;
  final String en;
  final String ur;
  final String ar;

  /// The bullet text for [languageCode], falling back to English.
  String forLanguage(String languageCode) => switch (languageCode) {
    'ur' => ur,
    'ar' => ar,
    _ => en,
  };
}

// Changelog data: add a new version block here whenever you ship a release.
// Key: versionName (e.g. '2.9.0').
const Map<String, List<WhatsNewEntry>> _changelog = {
  '3.1.3': [
    WhatsNewEntry(
      icon: Icons.fit_screen_rounded,
      en: 'Historical Import uses a native pinned bottom action, reserving viewport space and preventing blank overlap',
      ur: 'تاریخی امپورٹ ایک نیٹو پِن شدہ نیچے کا بٹن استعمال کرتا ہے جو سکرین کی جگہ محفوظ رکھتا ہے',
      ar: 'يستخدم استيراد السجل زرًا سفليًا مثبتًا أصليًا ويحجز مساحة المعاينة لمنع الفراغ',
    ),
  ],
  '3.1.2': [
    WhatsNewEntry(
      icon: Icons.fit_screen_rounded,
      en: 'Historical Import mapping is pinned above the safe area with no blank lower screen',
      ur: 'تاریخی امپورٹ میپنگ محفوظ نیچے کی جگہ کے اوپر پِن کی گئی ہے اور خالی نیچے والا حصہ ختم ہوتا ہے',
      ar: 'يثبت ربط الاستيراد التاريخي فوق منطقة الجهاز الآمنة ويزيل الفراغ السفلي',
    ),
    WhatsNewEntry(
      icon: Icons.calendar_month_rounded,
      en: 'Ambiguous numeric dates now appear as review warnings instead of silent choices',
      ur: 'مشکوک عددی تاریخیں خاموش انتخاب کی بجائے جائزہ انتباہ کے طور پر دکھائی جاتی ہیں',
      ar: 'تظهر التواريخ الرقمية الملتبسة كتنبيهات مراجعة بدلاً من اختيارات صامتة',
    ),
  ],
  '3.1.1': [
    WhatsNewEntry(
      icon: Icons.fit_screen_rounded,
      en: 'Historical Import mapping now pins Preview above the device safe area and removes the blank lower viewport',
      ur: 'تاریخی امپورٹ میپنگ میں Preview بٹن محفوظ نیچے کی جگہ پر ثابت رہتا ہے اور خالی نیچے والا حصہ ختم ہوتا ہے',
      ar: 'يثبت معاينة الاستيراد التاريخي زر المعاينة فوق منطقة الجهاز الآمنة ويزيل الفراغ السفلي',
    ),
  ],
  '3.1.0': [
    WhatsNewEntry(
      icon: Icons.fact_check_rounded,
      en: 'Historical import mapping keeps Next visible, scrolls independently, and preserves source-sheet lineage',
      ur: 'تاریخی امپورٹ میپنگ میں اگلا بٹن ہمیشہ دکھائی دیتا ہے، صفحہ آزادانہ سکرول ہوتا ہے، اور ماخذ شیٹ محفوظ رہتی ہے',
      ar: 'يحافظ ربط أعمدة الاستيراد التاريخي على ظهور زر التالي، ويتيح تمريرًا مستقلاً، ويحفظ ورقة المصدر',
    ),
    WhatsNewEntry(
      icon: Icons.verified_rounded,
      en: 'Workbook fingerprints block repeat commits, staged previews show control totals, and historical waves enforce an 8,000-write cap',
      ur: 'ورک بک فنگرپرنٹ دہرے امپورٹ کو روکتے ہیں، پیش منظر کنٹرول مجموعے دکھاتا ہے، اور تاریخی امپورٹ 8000 تحریروں کی حد مانتے ہیں',
      ar: 'تمنع بصمات المصنفات التكرار، ويعرض المعاينة الإجماليات الضابطة، ويقيد الاستيراد التاريخي بـ 8000 عملية كتابة',
    ),
  ],
  '3.0.10': [
    WhatsNewEntry(
      icon: Icons.build_circle_outlined,
      en: 'Maintenance version. No user-visible changes since 3.0.9',
      ur: 'دیکھ بھال کا ورژن۔ ورژن 3.0.9 کے بعد صارف کے لیے کوئی نئی تبدیلی نہیں',
      ar: 'إصدار صيانة. لا توجد تغييرات ظاهرة للمستخدم منذ الإصدار 3.0.9',
    ),
  ],
  '3.0.9': [
    WhatsNewEntry(
      icon: Icons.visibility_rounded,
      en: '✅ Customer invoice creation and import mapping actions stay visible above the floating navigation bar on compact screens',
      ur: '✅ چھوٹی اسکرینوں پر کسٹمر انوائس بنانے اور درآمدی کالم میپنگ کے بٹن فلوٹنگ نیویگیشن بار سے اوپر واضح رہتے ہیں',
      ar: '✅ تظل أزرار إنشاء فاتورة العميل وربط أعمدة الاستيراد ظاهرة فوق شريط التنقل العائم على الشاشات الصغيرة',
    ),
  ],
  '3.0.8': [
    WhatsNewEntry(
      icon: Icons.receipt_long_rounded,
      en: '🧾 Select the roster technician issuing each customer invoice, then manage paid, partial, unpaid, or written-off status separately from the invoice total',
      ur: '🧾 ہر کسٹمر انوائس کے لیے جاری کرنے والا ٹیکنیشن منتخب کریں، پھر ادائیگی یا بقایا کی حالت کو انوائس کی کل رقم سے الگ منظم کریں',
      ar: '🧾 اختر الفني من القائمة لإصدار كل فاتورة عميل، ثم أدر حالات المدفوع أو الجزئي أو غير المدفوع أو المشطوب بشكل منفصل عن إجمالي الفاتورة',
    ),
    WhatsNewEntry(
      icon: Icons.fact_check_rounded,
      en: '📋 Historical workbook review flags formula values, repeated headers, and extra cells while keeping worksheet source details',
      ur: '📋 تاریخی ورک بک کا جائزہ فارمولہ والی قدروں، دہرائے گئے عنوانات اور اضافی خانوں کی نشاندہی کرتا ہے اور شیٹ کا ماخذ محفوظ رکھتا ہے',
      ar: '📋 يحدد فحص المصنفات التاريخية القيم الناتجة عن صيغ والعناوين المكررة والخلايا الإضافية مع حفظ تفاصيل مصدر الورقة',
    ),
  ],
  '3.0.7': [
    WhatsNewEntry(
      icon: Icons.fact_check_rounded,
      en: '🧾 Historical imports require a customer contact, while client names can remain unavailable',
      ur: '🧾 تاریخی ڈیٹا میں گاہک کا رابطہ ضروری ہے، جبکہ نام دستیاب نہ ہو تو خالی رہ سکتا ہے',
      ar: '🧾 تتطلب الاستيرادات التاريخية جهة اتصال للعميل، ويمكن ترك الاسم فارغًا عند عدم توفره',
    ),
    WhatsNewEntry(
      icon: Icons.receipt_long_rounded,
      en: '🧾 Create a customer invoice without an imported job or link it to a selected job, then preview the final pages as images',
      ur: '🧾 درآمد شدہ جاب کے بغیر کسٹمر انوائس بنائیں یا منتخب جاب سے منسلک کریں، پھر حتمی صفحات کا تصویری پیش منظر دیکھیں',
      ar: '🧾 أنشئ فاتورة عميل دون مهمة مستوردة أو اربطها بمهمة مختارة، ثم عاين الصفحات النهائية كصور',
    ),
    WhatsNewEntry(
      icon: Icons.design_services_rounded,
      en: '🎨 Open invoice header and footer design from Customer Invoices; find full release history in Settings',
      ur: '🎨 کسٹمر انوائسز سے انوائس کے ہیڈر اور فوٹر کی ڈیزائننگ کھولیں؛ مکمل ریلیز ہسٹری سیٹنگز میں دیکھیں',
      ar: '🎨 افتح تصميم ترويسة وتذييل الفاتورة من فواتير العملاء، واعثر على سجل الإصدارات الكامل في الإعدادات',
    ),
    WhatsNewEntry(
      icon: Icons.save_rounded,
      en: '✅ Keep the Ingest Save action clear of the floating navigation bar and device safe area',
      ur: '✅ انٹیک کا محفوظ کریں بٹن فلوٹنگ نیویگیشن بار اور ڈیوائس کے محفوظ حصے سے اوپر رہتا ہے',
      ar: '✅ يبقى زر حفظ الإدخال واضحًا فوق شريط التنقل العائم ومنطقة أمان الجهاز',
    ),
  ],
  '2.11.6': [
    WhatsNewEntry(
      icon: Icons.file_upload_rounded,
      en: '🧾 Import historical jobs with a customer contact even when their name is unavailable; rows without contact stay in review',
      ur: '🧾 گاہک کا نام نہ ہونے پر بھی فون نمبر کے ساتھ تاریخی کام درآمد کریں؛ فون نمبر کے بغیر قطاریں جائزے میں رہیں گی',
      ar: '🧾 استورد الأعمال التاريخية بجهة اتصال العميل حتى عند غياب اسمه؛ وتبقى الصفوف بلا جهة اتصال قيد المراجعة',
    ),
  ],
  '2.11.5': [
    WhatsNewEntry(
      icon: Icons.tune_rounded,
      en: '🎨 Manage appearance and language preferences directly from Profile',
      ur: '🎨 ظاہری شکل اور زبان کی ترجیحات براہِ راست پروفائل سے تبدیل کریں',
      ar: '🎨 أدر تفضيلات المظهر واللغة مباشرةً من الملف الشخصي',
    ),
    WhatsNewEntry(
      icon: Icons.person_search_rounded,
      en: '👥 Review fuzzy technician matches before choosing an existing profile or creating one; phone details can be added later',
      ur: '👥 ملتے جلتے ٹیکنیشن ناموں کا فیصلہ پہلے کریں؛ موجودہ پروفائل منتخب کریں یا نیا بنائیں، فون بعد میں شامل کیا جا سکتا ہے',
      ar: '👥 راجع تطابقات الفنيين المتشابهة قبل اختيار ملف موجود أو إنشاء ملف جديد؛ ويمكن إضافة الهاتف لاحقًا',
    ),
  ],
  '2.11.4': [
    WhatsNewEntry(
      icon: Icons.flag_rounded,
      en: '🌍 Set your default phone country in Settings; field choices and international prefixes still take precedence',
      ur: '🌍 سیٹنگز میں اپنا ڈیفالٹ فون ملک منتخب کریں؛ ہر فیلڈ کا انتخاب اور بین الاقوامی نمبر کوڈ مقدم رہیں گے',
      ar: '🌍 حدّد بلد الهاتف الافتراضي من الإعدادات؛ ويظل اختيار الحقل والبادئات الدولية مقدمًا',
    ),
    WhatsNewEntry(
      icon: Icons.history_rounded,
      en: '📚 Open the full release history from your Profile; the side menu shows your display name only',
      ur: '📚 اپنے پروفائل سے مکمل ریلیز ہسٹری کھولیں؛ سائیڈ مینو میں صرف آپ کا نام دکھایا جاتا ہے',
      ar: '📚 افتح سجل الإصدارات الكامل من ملفك الشخصي؛ تعرض القائمة الجانبية اسم العرض فقط',
    ),
    WhatsNewEntry(
      icon: Icons.navigation_rounded,
      en: '🧭 Floating tabs fit phone screens with comfortable spacing and full-size tap targets',
      ur: '🧭 فلوٹنگ ٹیبز مناسب فاصلے اور مکمل ٹچ ٹارگٹس کے ساتھ فون اسکرین پر فٹ ہوتے ہیں',
      ar: '🧭 تتناسب علامات التبويب العائمة مع شاشات الهاتف بمسافات مريحة وأهداف لمس كاملة',
    ),
    WhatsNewEntry(
      icon: Icons.arrow_back_rounded,
      en: '↩️ The navigation bar returns when you come back from another screen',
      ur: '↩️ دوسری اسکرین سے واپس آنے پر نیویگیشن بار دوبارہ دکھائی دیتا ہے',
      ar: '↩️ يظهر شريط التنقل مجددًا عند العودة من شاشة أخرى',
    ),
    WhatsNewEntry(
      icon: Icons.calendar_month_rounded,
      en: '📊 Monthly statements return to the summary when required report details are missing',
      ur: '📊 ماہانہ اسٹیٹمنٹ کی ضروری تفصیلات نہ ہوں تو خلاصہ کھلتا ہے',
      ar: '📊 تعود البيانات الشهرية إلى الملخص عند غياب تفاصيل التقرير المطلوبة',
    ),
  ],
  '2.11.3': [
    WhatsNewEntry(
      icon: Icons.history_rounded,
      en: '📚 Open the full release history directly from your Profile; it opens expanded and ready to browse',
      ur: '📚 اپنے پروفائل سے مکمل ریلیز ہسٹری کھولیں؛ یہ پہلے سے کھلی ہوگی تاکہ آپ فوراً دیکھ سکیں',
      ar: '📚 افتح سجل الإصدارات الكامل مباشرةً من ملفك الشخصي؛ يظهر موسعًا لتصفحه فورًا',
    ),
    WhatsNewEntry(
      icon: Icons.person_outline_rounded,
      en: '👤 The side menu shows your display name only; your email remains on your Profile',
      ur: '👤 سائیڈ مینو میں صرف آپ کا نام دکھتا ہے؛ ای میل آپ کے پروفائل میں موجود ہے',
      ar: '👤 تعرض القائمة الجانبية اسم العرض فقط؛ ويبقى بريدك الإلكتروني في ملفك الشخصي',
    ),
    WhatsNewEntry(
      icon: Icons.navigation_rounded,
      en: '🧭 Floating tabs now fit phone screens with comfortable spacing and full-size tap targets',
      ur: '🧭 فلوٹنگ ٹیبز اب مناسب فاصلے اور مکمل ٹچ ٹارگٹس کے ساتھ فون اسکرین پر فٹ ہوتے ہیں',
      ar: '🧭 تتناسب علامات التبويب العائمة الآن مع شاشات الهاتف بمسافات مريحة وأهداف لمس كاملة',
    ),
    WhatsNewEntry(
      icon: Icons.arrow_back_rounded,
      en: '↩️ The navigation bar returns when you come back from a job or another screen',
      ur: '↩️ کسی جاب یا دوسری اسکرین سے واپس آنے پر نیویگیشن بار دوبارہ دکھائی دیتا ہے',
      ar: '↩️ يظهر شريط التنقل مجددًا عند العودة من مهمة أو شاشة أخرى',
    ),
    WhatsNewEntry(
      icon: Icons.calendar_month_rounded,
      en: '📊 Monthly statements return to the summary when required report details are missing',
      ur: '📊 اگر ماہانہ رپورٹ کی ضروری تفصیلات موجود نہ ہوں تو خلاصہ کھلتا ہے',
      ar: '📊 تعود البيانات الشهرية إلى الملخص عند غياب تفاصيل التقرير المطلوبة',
    ),
  ],
  '2.11.1': [
    WhatsNewEntry(
      icon: Icons.navigation_rounded,
      en: '🧭 A clearer layout: Today, Jobs, Ingest, Money and Customer Invoices, with secondary tools in the side menu',
      ur: '🧭 آسان اور واضح لے آؤٹ: آج، جابز، انٹیک، منی اور کسٹمر انوائسز؛ مزید سہولتیں سائیڈ مینو میں',
      ar: '🧭 واجهة أوضح: اليوم والمهام والإدخال والأموال وفواتير العملاء، مع الأدوات الإضافية في القائمة الجانبية',
    ),
    WhatsNewEntry(
      icon: Icons.request_quote_rounded,
      en: '🧾 Create bilingual English-Arabic customer invoices directly from an ingested job, with VAT or non-VAT extra services',
      ur: '🧾 درج شدہ جاب سے براہِ راست انگریزی اور عربی میں کسٹمر انوائس بنائیں، اضافی خدمات وی اے ٹی کے ساتھ یا بغیر',
      ar: '🧾 أنشئ فواتير عملاء بالإنجليزية والعربية مباشرةً من مهمة مُدخلة، مع خدمات إضافية بضريبة أو بدونها',
    ),
    WhatsNewEntry(
      icon: Icons.account_balance_wallet_rounded,
      en: '💳 Company Payments keeps receipt reconciliation separate from technician payouts, with Excel or one-by-one matching',
      ur: '💳 کمپنی کی ادائیگیوں میں وصولی کی تطبیق اور ٹیکنیشنز کی ادائیگی الگ رہتی ہے؛ ایکسل یا انفرادی تطبیق دستیاب ہے',
      ar: '💳 تفصل مدفوعات الشركات بين مطابقة المقبوضات ومستحقات الفنيين، مع المطابقة عبر Excel أو بشكل فردي',
    ),
    WhatsNewEntry(
      icon: Icons.history_rounded,
      en: '📚 Payout history stays available when a job is reassigned, with owner-scoped records and paged history',
      ur: '📚 جاب دوبارہ تفویض ہونے پر بھی ادائیگی کی ہسٹری محفوظ رہتی ہے، محفوظ ریکارڈز اور صفحات کے ساتھ',
      ar: '📚 يبقى سجل المستحقات متاحًا عند إعادة تعيين المهمة، مع سجلات محفوظَة للمالك وسجل قابل للتصفح',
    ),
    WhatsNewEntry(
      icon: Icons.auto_awesome_rounded,
      en: '✨ See what changed once per installed build, with a polished, multilingual release history',
      ur: '✨ ہر نئی انسٹال شدہ بلڈ پر تبدیلیاں ایک بار دیکھیں، خوبصورت کثیراللغاتی ریلیز ہسٹری کے ساتھ',
      ar: '✨ اطّلع على التغييرات مرة واحدة لكل إصدار مُثبّت، مع سجل إصدارات أنيق ومتعدد اللغات',
    ),
  ],
  '2.11.0': [
    WhatsNewEntry(
      icon: Icons.move_to_inbox_rounded,
      en: '📥 One Ingest screen for today and historical jobs: manual or Excel, installation or maintenance',
      ur: '📥 آج اور پرانی جابز کے لیے ایک انٹیک اسکرین: دستی یا ایکسل، تنصیب یا مرمت',
      ar: '📥 شاشة إدخال واحدة لمهام اليوم والمهام السابقة: يدويًا أو بإكسل، تركيب أو صيانة',
    ),
    WhatsNewEntry(
      icon: Icons.today_rounded,
      en: '📋 Today\'s Jobs: every job ingested today from all companies, with one-tap status updates',
      ur: '📋 آج کی جابز: تمام کمپنیوں سے آج درج ہونے والی ہر جاب، ایک ٹیپ میں اسٹیٹس اپ ڈیٹ کے ساتھ',
      ar: '📋 مهام اليوم: كل مهمة أُدخلت اليوم من جميع الشركات مع تحديث الحالة بلمسة واحدة',
    ),
    WhatsNewEntry(
      icon: Icons.filter_list_rounded,
      en: '🔎 All Jobs: your complete job history with status filters',
      ur: '🔎 تمام جابز: اسٹیٹس فلٹرز کے ساتھ آپ کی مکمل جاب ہسٹری',
      ar: '🔎 جميع المهام: سجل مهامك الكامل مع عوامل تصفية الحالة',
    ),
    WhatsNewEntry(
      icon: Icons.business_rounded,
      en: '🏢 Simpler companies: no invoice prefix, and valid changes save when you press Done or close the form',
      ur: '🏢 آسان کمپنیاں: انوائس پریفکس ختم، اور درست تبدیلیاں Done دبانے یا فارم بند کرنے پر محفوظ ہوتی ہیں',
      ar: '🏢 شركات أبسط: لا بادئة للفواتير، وتُحفظ التغييرات الصحيحة عند الضغط على تم أو إغلاق النموذج',
    ),
    WhatsNewEntry(
      icon: Icons.request_quote_rounded,
      en: '🧾 Customer Invoices: English and Arabic together, VAT or non-VAT extras, and your own header and footer',
      ur: '🧾 کسٹمر انوائسز: انگریزی اور عربی ساتھ، اضافی خدمات وی اے ٹی کے ساتھ یا بغیر، اور اپنا ہیڈر اور فوٹر',
      ar: '🧾 فواتير العملاء: الإنجليزية والعربية معًا، خدمات إضافية بضريبة أو بدونها، وترويسة وتذييل مخصصان',
    ),
    WhatsNewEntry(
      icon: Icons.manage_accounts_rounded,
      en: '👤 Your account, together: Profile and Settings are grouped under your name in the side menu',
      ur: '👤 آپ کا اکاؤنٹ ایک جگہ: سائیڈ مینو میں آپ کے نام کے تحت پروفائل اور ترتیبات',
      ar: '👤 حسابك في مكان واحد: الملف الشخصي والإعدادات تحت اسمك في القائمة الجانبية',
    ),
    WhatsNewEntry(
      icon: Icons.system_update_rounded,
      en: '🚀 Play-installed apps check for updates at launch, with a clear action when an update or restart is ready',
      ur: '🚀 پلے سے نصب ایپ آغاز پر اپڈیٹ چیک کرتی ہے، اور اپڈیٹ یا ری اسٹارٹ تیار ہونے پر واضح کارروائی دکھاتی ہے',
      ar: '🚀 تتحقق التطبيقات المثبتة من Play من التحديثات عند التشغيل، مع إجراء واضح عند توفر تحديث أو إعادة تشغيل',
    ),
  ],
  '2.10.0': [
    WhatsNewEntry(
      icon: Icons.public_rounded,
      en: 'Global phone numbers: pick any country code from a searchable list — the app now works worldwide',
      ur: 'عالمی فون نمبر: قابلِ تلاش فہرست سے کوئی بھی ملکی کوڈ چنیں — ایپ اب پوری دنیا میں کام کرتی ہے',
      ar: 'أرقام هواتف عالمية: اختر أي رمز دولة من قائمة قابلة للبحث — التطبيق يعمل الآن حول العالم',
    ),
    WhatsNewEntry(
      icon: Icons.playlist_add_rounded,
      en: 'Daily intake, upgraded: enter an invoice with customer details and per-type AC units, and the job is created instantly — solo or shared',
      ur: 'روزانہ انٹیک بہتر: گاہک کی تفصیلات اور ہر قسم کے AC یونٹس کے ساتھ انوائس درج کریں اور جاب فوراً بن جاتی ہے — سولو یا مشترکہ',
      ar: 'إدخال يومي محسّن: أدخل فاتورة مع بيانات العميل ووحدات التكييف لكل نوع وتُنشأ المهمة فورًا — فردية أو مشتركة',
    ),
    WhatsNewEntry(
      icon: Icons.groups_rounded,
      en: 'Shared installs: split a job across technicians at intake or from job details, and edit shares later',
      ur: 'مشترکہ تنصیبات: جاب کو انٹیک پر یا جاب کی تفصیلات سے ٹیکنیشنز میں تقسیم کریں اور بعد میں بھی بدلیں',
      ar: 'تركيبات مشتركة: قسّم المهمة بين الفنيين عند الإدخال أو من تفاصيل المهمة وعدّل الحصص لاحقًا',
    ),
    WhatsNewEntry(
      icon: Icons.chat_rounded,
      en: 'WhatsApp now lets you choose between WhatsApp and WhatsApp Business',
      ur: 'واٹس ایپ اب واٹس ایپ اور واٹس ایپ بزنس میں انتخاب کی سہولت دیتا ہے',
      ar: 'واتساب يتيح لك الآن الاختيار بين واتساب وواتساب للأعمال',
    ),
    WhatsNewEntry(
      icon: Icons.business_rounded,
      en: 'Upload your business logo and see it on invoices; new About, privacy policy and account-deletion pages',
      ur: 'اپنے کاروبار کا لوگو اپ لوڈ کریں اور انوائسز پر دیکھیں؛ نئے صفحات: ہمارے بارے میں، رازداری کی پالیسی اور اکاؤنٹ ڈیلیشن',
      ar: 'ارفع شعار نشاطك التجاري وشاهده على الفواتير؛ صفحات جديدة: من نحن وسياسة الخصوصية وحذف الحساب',
    ),
    WhatsNewEntry(
      icon: Icons.ac_unit_rounded,
      en: 'Duct and cassette AC types everywhere: jobs, intake, installs and Excel',
      ur: 'ڈکٹ اور کیسٹ AC اقسام ہر جگہ: جابز، انٹیک، تنصیبات اور ایکسل',
      ar: 'أنواع تكييف الدكت والكاسيت في كل مكان: المهام والإدخال والتركيبات وإكسل',
    ),
  ],
  '2.9.0': [
    WhatsNewEntry(
      icon: Icons.account_circle_rounded,
      en: 'Private accounts: register with your email and keep your jobs, invoices and money in one place',
      ur: 'نجی اکاؤنٹ: اپنی ای میل سے رجسٹر کریں اور اپنی جابز، انوائسز اور رقم ایک ہی جگہ رکھیں',
      ar: 'حسابات خاصة: سجّل ببريدك الإلكتروني واحتفظ بمهامك وفواتيرك وأموالك في مكان واحد',
    ),
    WhatsNewEntry(
      icon: Icons.engineering_rounded,
      en: 'Technician roster: save names and Pakistan or Saudi phone numbers; technicians never need an account',
      ur: 'ٹیکنیشن فہرست: نام اور پاکستان یا سعودی فون نمبر محفوظ کریں؛ ٹیکنیشن کو اکاؤنٹ کی ضرورت نہیں',
      ar: 'قائمة الفنيين: احفظ الأسماء وأرقام الهواتف الباكستانية أو السعودية؛ ولا يحتاج الفني إلى حساب',
    ),
    WhatsNewEntry(
      icon: Icons.swap_horiz_rounded,
      en: 'Reassign a job to another technician at any time; every change is logged',
      ur: 'کسی بھی وقت جاب دوسرے ٹیکنیشن کو دیں؛ ہر تبدیلی کا ریکارڈ رکھا جاتا ہے',
      ar: 'أعد إسناد المهمة إلى فني آخر في أي وقت؛ ويُسجَّل كل تغيير',
    ),
    WhatsNewEntry(
      icon: Icons.payments_rounded,
      en: 'Monthly payment marking: mark a whole month of jobs as paid in one tap, or job by job',
      ur: 'ماہانہ ادائیگی نشان: پورے مہینے کی جابز ایک ٹیپ میں ادا شدہ کریں یا ایک ایک کر کے',
      ar: 'تعليم الدفع الشهري: علّم مهام شهر كامل كمدفوعة بنقرة واحدة أو مهمة بمهمة',
    ),
    WhatsNewEntry(
      icon: Icons.receipt_long_rounded,
      en: 'Invoicing and receipts: create customer invoices and cash receipts',
      ur: 'انوائسنگ اور رسیدیں: کسٹمر انوائس اور نقد رسید بنائیں',
      ar: 'الفواتير والإيصالات: أنشئ فواتير العملاء وإيصالات الدفع النقدي',
    ),
    WhatsNewEntry(
      icon: Icons.table_view_rounded,
      en: 'Column-mapped import: match your Excel columns once and reuse the mapping',
      ur: 'کالم میپنگ امپورٹ: اپنے ایکسل کے کالم ایک بار ملائیں اور میپنگ دوبارہ استعمال کریں',
      ar: 'استيراد بربط الأعمدة: طابق أعمدة ملف إكسل مرة واحدة وأعد استخدام الربط',
    ),
    WhatsNewEntry(
      icon: Icons.swipe_rounded,
      en: 'Floating bottom bar for Today, Jobs, Invoices, Money and More that hides while you scroll',
      ur: 'آج، جابز، انوائسز، رقم اور مزید کے لیے تیرتی ہوئی نچلی بار جو اسکرول کرتے وقت چھپ جاتی ہے',
      ar: 'شريط سفلي عائم لليوم والمهام والفواتير والمال والمزيد يختفي أثناء التمرير',
    ),
    WhatsNewEntry(
      icon: Icons.system_update_rounded,
      en: 'Google Play updates: update the app from inside the app',
      ur: 'گوگل پلے اپڈیٹس: ایپ کے اندر ہی سے ایپ اپڈیٹ کریں',
      ar: 'تحديثات Google Play: حدّث التطبيق من داخل التطبيق نفسه',
    ),
  ],
};

// Shown for builds whose versionName has no entry above (e.g. governance-only
// bumps) and when the dialog is opened manually for an older build.
const List<WhatsNewEntry> _olderVersionsNote = [
  WhatsNewEntry(
    icon: Icons.history_rounded,
    en: 'Earlier versions: reliability, speed and bug-fix improvements',
    ur: 'پچھلے ورژن: اعتبار، رفتار اور خرابیوں کی درستگی میں بہتری',
    ar: 'الإصدارات السابقة: تحسينات في الموثوقية والسرعة وإصلاح الأخطاء',
  ),
];

/// Shows [WhatsNewDialog] once per installed build after an update.
class WhatsNewChecker {
  WhatsNewChecker._();

  /// Call once from the shell after the first frame.
  ///
  /// Every new build (versionName+buildNumber) shows the dialog exactly once,
  /// even when the versionName has no changelog entry (the dialog then falls
  /// back to the older-versions note). The build is recorded as seen only
  /// after dismissal so an interrupted display is retried on next launch.
  static Future<void> checkAndShow(BuildContext context) async {
    final info = await PackageInfo.fromPlatform();
    final currentBuild = '${info.version}+${info.buildNumber}';

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(AppConstants.lastSeenVersionKey) == currentBuild) {
      return;
    }
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (_) => WhatsNewDialog(versionName: info.version),
    );
    await prefs.setString(AppConstants.lastSeenVersionKey, currentBuild);
  }
}

class WhatsNewDialog extends StatelessWidget {
  const WhatsNewDialog({
    super.key,
    required this.versionName,
    this.historyInitiallyExpanded = false,
  });

  /// The versionName from PackageInfo (e.g. '2.9.0').
  final String versionName;
  final bool historyInitiallyExpanded;

  /// Whether [versionName] has a dedicated changelog block.
  @visibleForTesting
  static bool hasChangelog(String versionName) =>
      _changelog.containsKey(versionName);

  /// The entries rendered for [versionName] (fallback note when unknown).
  @visibleForTesting
  static List<WhatsNewEntry> entriesFor(String versionName) =>
      _changelog[versionName] ?? _olderVersionsNote;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final entries = entriesFor(versionName);
    final isKnown = hasChangelog(versionName);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: ArcticSpacing.xl,
        vertical: ArcticSpacing.xxl,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _kDialogMaxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(versionName: versionName, isLatest: isKnown),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  ArcticSpacing.lg,
                  ArcticSpacing.lg,
                  ArcticSpacing.lg,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final entry in entries)
                      _FeatureRow(
                        icon: entry.icon,
                        text: entry.forLanguage(lang),
                      ),
                    ExpansionTile(
                      initiallyExpanded: historyInitiallyExpanded,
                      leading: const Icon(Icons.view_timeline_outlined),
                      title: Text(l.whatsNewHistory),
                      children: [
                        for (final release in _changelog.entries)
                          if (release.key != versionName) ...[
                            ListTile(title: Text('v${release.key}')),
                            for (final entry in release.value)
                              _FeatureRow(
                                icon: entry.icon,
                                text: entry.forLanguage(lang),
                              ),
                          ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                ArcticSpacing.lg,
                ArcticSpacing.md,
                ArcticSpacing.lg,
                ArcticSpacing.lg,
              ),
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.whatsNewContinue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.versionName, required this.isLatest});

  final String versionName;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ArcticSpacing.lg,
        ArcticSpacing.lg,
        ArcticSpacing.sm,
        ArcticSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _kBadgeSize,
            height: _kBadgeSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: ArcticRadius.lgAll,
            ),
            child: Icon(
              Icons.ac_unit_rounded,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: ArcticSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.whatsNewTitle,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: ArcticSpacing.xs),
                Wrap(
                  spacing: ArcticSpacing.sm,
                  runSpacing: ArcticSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _VersionChip(
                      label: 'v$versionName',
                      background: scheme.secondaryContainer,
                      foreground: scheme.onSecondaryContainer,
                    ),
                    if (isLatest)
                      _VersionChip(
                        label: l.whatsNewLatest,
                        background: scheme.tertiaryContainer,
                        foreground: scheme.onTertiaryContainer,
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: l.cancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _VersionChip extends StatelessWidget {
  const _VersionChip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: ArcticSpacing.sm,
        vertical: ArcticSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: ArcticRadius.xlAll,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ArcticSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _kFeatureIconBox,
            height: _kFeatureIconBox,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary.withValues(alpha: _kFeatureIconTintAlpha),
            ),
            child: Icon(icon, size: _kFeatureIconSize, color: scheme.primary),
          ),
          const SizedBox(width: ArcticSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.sm),
              child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}
