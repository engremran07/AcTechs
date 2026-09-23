import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Changelog data — add a new version block here whenever you ship a release.
// Key: versionName (e.g. '2.2.2').  Value: locale → list of bullet items.
// ---------------------------------------------------------------------------
const Map<String, Map<String, List<String>>> _changelog = {
  '2.8.3': {
    'en': [
      'Release: Daily Invoice Dispatch intake and Android/Hosting delivery are synchronized',
    ],
    'ur': [
      'ریلیز: روزانہ انوائس ڈسپیچ انٹیک اور Android/Hosting کی ڈیلیوری ہم آہنگ ہے',
    ],
    'ar': [
      'إصدار: تمت مزامنة استلام الفواتير اليومية وتسليم Android وHosting',
    ],
  },
  '2.8.2': {
    'en': [
      'New: Daily Invoice Dispatch now imports company Excel sheets with six AC installation and removal quantities',
      'New: In-house, external, and mixed shared-install teams reconcile live against the same invoice row',
      'Fix: Removed the duplicate legacy Device Intake workflow',
    ],
    'ur': [
      'نیا: روزانہ انوائس ڈسپیچ اب چھ AC تنصیب اور اتارنے کی مقدار کے ساتھ کمپنی Excel شیٹس درآمد کرتا ہے',
      'نیا: اندرونی، بیرونی اور مشترکہ ٹیمیں ایک ہی انوائس پر براہ راست ملان ہوتی ہیں',
      'درستگی: پرانا ڈیوائس انٹیک ورک فلو ہٹا دیا گیا ہے',
    ],
    'ar': [
      'جديد: يستورد توزيع الفواتير اليومية ملفات Excel مع كميات تركيب وفك أجهزة التكييف الستة',
      'جديد: تتم مطابقة الفرق الداخلية والخارجية والمشتركة مباشرة مع نفس الفاتورة',
      'إصلاح: تمت إزالة سير عمل استلام الأجهزة القديم المكرر',
    ],
  },
  '2.8.1': {
    'en': [
      'Release: Synchronized the daily dispatch, supervisor scope, invoice claim, and web bootstrap updates',
      'Quality: Android and Hosting delivery uses the validated current source tree',
    ],
    'ur': [
      'ریلیز: روزانہ ڈسپیچ، سپروائزر اسکوپ، انوائس کلیم اور ویب بوٹ اسٹریپ اپ ڈیٹس کو ہم آہنگ کیا گیا',
      'معیار: Android اور Hosting کی ڈیلیوری موجودہ تصدیق شدہ سورس ٹری استعمال کرتی ہے',
    ],
    'ar': [
      'إصدار: تمت مزامنة تحديثات التوزيع اليومي ونطاق المشرف ومطالبات الفواتير وبدء تشغيل الويب',
      'جودة: يستخدم تسليم Android وHosting شجرة المصدر الحالية التي تم التحقق منها',
    ],
  },
  '2.8.0': {
    'en': [
      'New: Daily dispatch now supports supervisor-scoped operations and name-only technicians',
      'New: Daily jobs include structured outcomes, approval, closure, archive, and audit history',
      'Fix: Edited invoices release old claims and reserve new claims safely',
    ],
    'ur': [
      'نیا: روزانہ ڈسپیچ میں سپروائزر اسکوپ اور صرف نام والے ٹیکنیشن شامل ہیں',
      'نیا: روزانہ جابز میں نتائج، منظوری، بندش، آرکائیو اور آڈٹ ہسٹری شامل ہے',
      'درستگی: ترمیم شدہ انوائس پرانے کلیمز چھوڑ کر نئے کلیمز محفوظ کرتے ہیں',
    ],
    'ar': [
      'جديد: يدعم التوزيع اليومي المشرفين بنطاقات الشركات والفنيين بالاسم فقط',
      'جديد: تتضمن المهام اليومية النتائج والاعتماد والإغلاق والأرشفة وسجل التدقيق',
      'إصلاح: تعديلات الفواتير تحرر المطالبات القديمة وتحجز الجديدة بأمان',
    ],
  },
  '2.7.10': {
    'en': [
      'Release: Promoted the validated Android test release metadata',
      'Security: Firestore rules and web CSP hardening are included',
    ],
    'ur': [
      'ریلیز: تصدیق شدہ Android ٹیسٹ ریلیز کا میٹا ڈیٹا اپ ڈیٹ کیا گیا',
      'سیکیورٹی: فائر اسٹور رولز اور ویب CSP کی بہتری شامل ہے',
    ],
    'ar': [
      'إصدار: تمت ترقية بيانات إصدار اختبار Android المعتمد',
      'أمان: تم تضمين تحسينات قواعد Firestore وCSP للويب',
    ],
  },
  '2.7.9': {
    'en': [
      'Security: Deployed optimized Firestore rules without the 1,000-expression evaluator blocker',
      'Quality: Removed duplicate authorization and validation expressions across the data rules',
      'Release: Built and installed the split-ABI Android test release',
    ],
    'ur': [
      'سیکیورٹی: بہتر فائر بیس رولز تعینات کیے گئے اور 1,000 ایکسپریشن کی رکاوٹ ختم کی گئی',
      'معیار: ڈیٹا رولز میں دہرائے گئے اجازت اور تصدیقی ایکسپریشنز ختم کیے گئے',
      'ریلیز: ویب بلڈ اور split-ABI Android ریلیز کو ہم آہنگ کیا گیا',
    ],
    'ar': [
      'أمان: تم نشر قواعد Firestore المحسنة دون عائق حد 1000 تعبير',
      'جودة: تمت إزالة تعبيرات التفويض والتحقق المكررة من قواعد البيانات',
      'إصدار: تمت مزامنة إصدار الويب وAndroid بنسخ split-ABI',
    ],
  },
  '2.7.8': {
    'en': [
      'UI: Open the navigation drawer from pushed technician and admin screens',
      'Security: Production APK workflows now require release signing credentials',
      'Quality: Added the v21 ultimate audit evidence and release checklist',
    ],
    'ur': [
      'یوزر انٹرفیس: ٹیکنیشن اور ایڈمن کی اندرونی اسکرینوں سے نیویگیشن ڈراور کھولیں',
      'سیکیورٹی: پروڈکشن APK ورک فلو اب ریلیز سائننگ کی اسناد لازمی بناتے ہیں',
      'معیار: v21 الٹی میٹ آڈٹ کے شواہد اور ریلیز چیک لسٹ شامل کی گئی',
    ],
    'ar': [
      'واجهة المستخدم: افتح درج التنقل من شاشات الفني والمسؤول الداخلية',
      'أمان: تتطلب عمليات APK الإنتاجية الآن بيانات توقيع الإصدار',
      'جودة: تمت إضافة أدلة التدقيق الشامل v21 وقائمة تحقق الإصدار',
    ],
  },
  '2.7.7': {
    'en': [
      'Fix: Resolved the technician invoice-edit claim bug so edited jobs release and re-reserve invoice claims safely',
      'Security: Firebase seed setup now requires project-scoped environment credentials rather than hardcoded defaults',
      'Governance: Release metadata and changelog are synchronized with the current app version and audit checklist',
    ],
    'ur': [
      'درستگی: ٹیکنیشن جاب کے انوائس ایڈیٹ کے مسئلے کو حل کر دیا گیا تاکہ ترمیم شدہ جابز انوائس کلیمز کو محفوظ طریقے سے چھوڑیں اور دوبارہ محفوظ کریں',
      'سیکیورٹی: Firebase seed setup اب سختی سے project-scoped environment credentials کی ضرورت رکھتا ہے، hardcoded defaults نہیں',
      'گورننس: ریلیز میٹا ڈیٹا اور changelog موجودہ app version اور audit checklist کے ساتھ ہم آہنگ ہیں',
    ],
    'ar': [
      'إصلاح: تم حل مشكلة تعديل فاتورة المهمة الفنية بحيث تفرج المهام المعدلة عن مطالبات الفاتورة وتعيد حجزها بأمان',
      'أمان: تتطلب إعدادات Firebase الآن بيانات اعتماد بيئية مخصصة للمشروع بدلًا من القيم الثابتة داخل الكود',
      'الحوكمة: تمت مزامنة بيانات الإصدار وسجل التغييرات مع نسخة التطبيق الحالية وقائمة التدقيق',
    ],
  },
  '2.7.6': {
    'en': [
      'Quality: Scoped coverage and offline Firebase test protections are now enforced in CI',
      'Fix: Invalid technician job entries keep their input and show inline validation',
      'Tests: Added report, In/Out, painter, and month-closure regression coverage',
    ],
    'ur': [
      'معیار: اسکوپ شدہ کوریج اور آف لائن فائر بیس ٹیسٹ تحفظات اب CI میں نافذ ہیں',
      'درستگی: غلط ٹیکنیشن جاب اندراجات کا ڈیٹا برقرار رہتا ہے اور اندرونی تصدیق دکھائی جاتی ہے',
      'ٹیسٹ: رپورٹ، اِن/آؤٹ، پینٹر اور ماہ بندش کے ریگریشن ٹیسٹ شامل کیے گئے',
    ],
    'ar': [
      'جودة: يتم الآن فرض تغطية النطاق وحماية اختبارات Firebase غير المتصلة في CI',
      'إصلاح: يحتفظ إدخال مهمة الفني غير الصحيح بالبيانات ويعرض التحقق داخل النموذج',
      'اختبارات: تمت إضافة اختبارات التقارير والدخل/المصروفات والرسوم وإغلاق الشهر',
    ],
  },
  '2.7.5': {
    'en': [
      'New: Add daily Device Intake invoices manually with client contact, location, and device details',
      'Fix: Desktop admin navigation now exposes Device Intake, Daily Dispatch, and Received Invoices',
      'Quality: Governance synchronization now detects release-document drift automatically',
    ],
    'ur': [
      'نیا: کلائنٹ رابطہ، مقام اور ڈیوائس تفصیلات کے ساتھ روزانہ ڈیوائس انٹیک انوائس دستی شامل کریں',
      'درستگی: ڈیسک ٹاپ ایڈمن نیویگیشن میں ڈیوائس انٹیک، روزانہ ڈسپیچ اور موصولہ انوائسز شامل ہیں',
      'معیار: گورننس ہم آہنگی اب ریلیز دستاویزات کے فرق کو خودکار طور پر پکڑتی ہے',
    ],
    'ar': [
      'جديد: أضف فواتير استلام الأجهزة اليومية يدويًا مع هاتف العميل والموقع وتفاصيل الجهاز',
      'إصلاح: يعرض تنقل المسؤول على سطح المكتب استلام الأجهزة والتوزيع اليومي والفواتير المستلمة',
      'جودة: تتحقق مزامنة الحوكمة الآن تلقائيًا من اختلاف مستندات الإصدار',
    ],
  },
  '2.7.4': {
    'en': [
      'Security: Daily invoice dispatch now validates assignments and technician status transitions',
      'Fix: Dispatch errors are localized and required assignment details are validated before saving',
    ],
    'ur': [
      'سیکیورٹی: روزانہ انوائس ڈسپیچ اب اسائنمنٹس اور ٹیکنیشن کی حیثیت کی تبدیلیوں کی تصدیق کرتا ہے',
      'درستگی: ڈسپیچ کی غلطیاں مقامی زبان میں ہیں اور محفوظ کرنے سے پہلے ضروری تفصیلات کی تصدیق ہوتی ہے',
    ],
    'ar': [
      'أمان: يتحقق توزيع الفواتير اليومية الآن من التكليفات وانتقالات حالة الفني',
      'إصلاح: أخطاء التوزيع مترجمة ويتم التحقق من التفاصيل المطلوبة قبل الحفظ',
    ],
  },
  '2.7.3': {
    'en': [
      'Fix: Jobs Excel export now includes client name, phone, location and description in separate columns',
      'New: Share job details as WhatsApp text, copied text, or a PNG image',
    ],
    'ur': [
      'درستگی: جاب ایکسل ایکسپورٹ میں کلائنٹ کا نام، فون، مقام اور تفصیل الگ کالمز میں شامل ہیں',
      'نیا: جاب کی تفصیلات واٹس ایپ متن، کاپی شدہ متن یا PNG تصویر کے طور پر شیئر کریں',
    ],
    'ar': [
      'إصلاح: يتضمن تصدير المهام إلى Excel اسم العميل والهاتف والموقع والوصف في أعمدة منفصلة',
      'جديد: شارك تفاصيل المهمة كنص عبر واتساب أو كنص منسوخ أو صورة PNG',
    ],
  },
  '2.7.1': {
    'en': [
      'Improved: Invoice Settlements — pending jobs now show grouped by technician and month for clarity',
      'Improved: Mark as Paid dialog now shows a breakdown summary (units, delivery, total due) before you confirm',
      'Fixed: All pending jobs now visible regardless of month-closure status',
    ],
    'ur': [
      'بہتر: انوائس سیٹلمنٹ — زیر التواء جابز اب ٹیکنیشن اور مہینے کے مطابق گروپ شدہ دکھتی ہیں',
      'بہتر: ادائیگی کی نشاندہی ڈائیلاگ اب یونٹس، ڈیلیوری اور واجب الادا رقم کا خلاصہ دکھاتا ہے',
      'درست: تمام زیر التواء جابز اب ماہ بندش کی حیثیت سے قطع نظر نظر آتی ہیں',
    ],
    'ar': [
      'تحسين: تسويات الفواتير — تظهر المهام المعلّقة الآن مجمّعة حسب الفني والشهر بوضوح',
      'تحسين: يعرض مربع حوار تحديد الدفع الآن ملخص التفاصيل (الوحدات والتسليم والمبلغ المستحق) قبل التأكيد',
      'إصلاح: جميع المهام المعلّقة مرئية الآن بغض النظر عن حالة إغلاق الشهر',
    ],
  },
  '2.7.0': {
    'en': [
      'New: Invoice OCR — tap "Scan Invoice" on the Submit Job screen to auto-fill invoice number, client phone and name from a photo (camera or gallery)',
      'New: On-device free OCR, no cloud service needed — works fully offline; learns Al Amoudi invoice formats',
      'New: Daily Devices Intake — admins upload a company\'s expected jobs for a day from Excel, then reconcile against technician submissions to get installed / pending / unsuccessful results',
      'New: Intake reconciliation persists outcomes so matched rows stay green after a page refresh; admin can mark rows unsuccessful and add remarks',
    ],
    'ur': [
      'نیا: انوائس OCR — جاب جمع کروانے کی اسکرین پر "انوائس اسکین کریں" دبائیں تاکہ تصویر سے انوائس نمبر، فون اور نام خودکار بھریں',
      'نیا: مفت آن ڈیوائس OCR، کوئی کلاؤڈ سروس نہیں — مکمل آف لائن کام کرتا ہے؛ Al Amoudi انوائس فارمیٹس سیکھتا ہے',
      'نیا: روزانہ ڈیوائس انٹیک — ایڈمن ایکسل سے کمپنی کے دن کی متوقع جابز اپ لوڈ کرے، پھر ٹیکنیشن جمع کروائی جابز سے موازنہ کرے',
      'نیا: انٹیک موازنہ نتائج محفوظ رکھتا ہے؛ ایڈمن قطاروں کو ناکام نشان زد اور ریمارکس شامل کر سکتا ہے',
    ],
    'ar': [
      'جديد: مسح الفاتورة ضوئيًا — اضغط "مسح الفاتورة" في شاشة تقديم المهمة لملء رقم الفاتورة والهاتف والاسم تلقائيًا من صورة',
      'جديد: مسح ضوئي مجاني على الجهاز، لا خدمة سحابية — يعمل بالكامل دون إنترنت؛ يتعلم تنسيقات فواتير العمودي',
      'جديد: استلام الأجهزة اليومي — يرفع المسؤول مهام الشركة المتوقعة لليوم من Excel ثم يطابقها مع مهام الفنيين للحصول على نتائج مثبّتة / معلّقة / غير ناجحة',
      'جديد: تحتفظ المطابقة بالنتائج؛ يمكن للمسؤول تحديد الصفوف كغير ناجحة وإضافة ملاحظات',
    ],
  },
  '2.6.2': {
    'en': [
      'New: Monthly Statement — see a technician’s install stats for any month plus every job grouped by payment status (pending, awaiting, paid, disputed)',
      'New: Open a technician’s statement from Invoice Settlements, Analytics, Team or the dashboard to cross-check before marking paid',
      'New: Technicians can open their own monthly statement from the Monthly Summary screen',
      'New: Close a past or forgotten month for a company straight from the Companies list',
    ],
    'ur': [
      'نیا: ماہانہ اسٹیٹمنٹ — کسی بھی مہینے کے لیے ٹیکنیشن کے انسٹال اعداد و شمار اور ہر جاب ادائیگی کی حیثیت کے مطابق گروپ شدہ دیکھیں',
      'نیا: ادائیگی سے پہلے کراس چیک کے لیے انوائس سیٹلمنٹ، اینالیٹکس، ٹیم یا ڈیش بورڈ سے ٹیکنیشن کا اسٹیٹمنٹ کھولیں',
      'نیا: ٹیکنیشن اب ماہانہ سمری اسکرین سے اپنا ماہانہ اسٹیٹمنٹ کھول سکتے ہیں',
      'نیا: کمپنیز فہرست سے کسی کمپنی کا گزرا یا بھولا ہوا مہینہ بند کریں',
    ],
    'ar': [
      'جديد: كشف شهري — اطّلع على إحصائيات تركيب الفني لأي شهر وكل مهمة مجمّعة حسب حالة الدفع (معلّقة، بانتظار، مدفوعة، متنازع عليها)',
      'جديد: افتح كشف الفني من تسويات الفواتير أو التحليلات أو الفريق أو لوحة التحكم للمراجعة قبل وضع علامة مدفوع',
      'جديد: يمكن للفنيين فتح كشفهم الشهري من شاشة الملخص الشهري',
      'جديد: أغلق شهراً سابقاً أو منسياً لشركة مباشرة من قائمة الشركات',
    ],
  },
  '2.6.1': {
    'en': [
      'Feature: Long-press any job to share its full details to WhatsApp, or copy them',
      'Feature: Job sharing includes the optional location tag, invoice no., names and phone',
      'Improvement: Excel imports now recover values from merged cells and corrupt files no longer crash',
      'Improvement: Received-invoices intake now scans every sheet in a company workbook',
      'Quality: Universal Western-digit normalization and empty-not-zero export cells',
    ],
    'ur': [
      'خصوصیت: کسی بھی جاب کو دبا کر رکھیں تاکہ مکمل تفصیلات واٹس ایپ پر شیئر یا کاپی کریں',
      'خصوصیت: جاب شیئرنگ میں اختیاری مقام ٹیگ، انوائس نمبر، نام اور فون شامل',
      'بہتری: ایکسل امپورٹ اب merged cells سے ویلیو بحال کرتا ہے اور خراب فائلیں کریش نہیں کرتیں',
      'بہتری: موصولہ انوائس ان ٹیک اب کمپنی ورک بک کی ہر شیٹ اسکین کرتا ہے',
      'معیار: عالمی مغربی ہندسے اور خالی-بجائے-صفر ایکسپورٹ سیلز',
    ],
    'ar': [
      'ميزة: اضغط مطولاً على أي مهمة لمشاركة تفاصيلها كاملة عبر واتساب أو نسخها',
      'ميزة: مشاركة المهمة تتضمن وسم الموقع الاختياري ورقم الفاتورة والأسماء والهاتف',
      'تحسين: استيراد Excel يستعيد الآن القيم من الخلايا المدمجة والملفات التالفة لم تعد تتسبب بالتعطل',
      'تحسين: إدخال الفواتير المستلمة يفحص الآن كل ورقة في مصنف الشركة',
      'جودة: توحيد الأرقام الغربية عالميًا وخلايا تصدير فارغة بدلاً من صفر',
    ],
  },
  '2.5.0': {
    'en': [
      'Audit: 28-domain v15 master audit — 247 findings reviewed, 6 P0/P1 fixes applied',
      'Fix: Sign-out now clears all session-scoped providers (month closure, tech stats)',
      'Fix: AppConstants.monthClosuresDocId constant added; no more hardcoded strings',
      'Fix: Invoice claims fetch now handles Firebase errors gracefully',
      'Quality: CI Flutter version now tracked from single .flutter-version file',
    ],
    'ur': [
      'آڈٹ: 28 ڈومین v15 ماسٹر آڈٹ — 247 نتائج، 6 P0/P1 اصلاحات',
      'درستگی: سائن آؤٹ اب تمام سیشن providers صاف کرتا ہے',
      'درستگی: AppConstants.monthClosuresDocId مستقل شامل — کوئی hardcoded string نہیں',
      'درستگی: انوائس کلیمز فیچ اب Firebase غلطیاں سنبھالتا ہے',
      'معیار: CI Flutter ورژن اب .flutter-version فائل سے',
    ],
    'ar': [
      'تدقيق: تدقيق شامل لـ 28 مجالاً — 247 نتيجة، 6 إصلاحات P0/P1',
      'إصلاح: تسجيل الخروج يمسح الآن جميع موفرات الجلسة',
      'إصلاح: إضافة ثابت AppConstants.monthClosuresDocId — لا نصوص مضمنة',
      'إصلاح: جلب مطالبات الفواتير يتعامل الآن مع أخطاء Firebase بشكل صحيح',
      'جودة: إصدار Flutter في CI يتتبع الآن من ملف .flutter-version',
    ],
  },
  '2.4.0': {
    'en': [
      'Feature: Admin monthly received-invoices intake compares company uploads against invoice claims',
      'Feature: Reconciliation mismatches open the existing job correction flow directly',
      'Feature: Month-close notices appear as unread banners until each technician views them',
      'Feature: Technician dashboard adds current-month snapshot and year-based summaries',
      'Quality: Full 50-domain master audit completed; localization and stability fixes shipped',
    ],
    'ur': [
      'خصوصیت: ایڈمن ماہانہ موصولہ انوائس ان ٹیک کمپنی اپ لوڈز کو انوائس کلیمز سے ملاتا ہے',
      'خصوصیت: عدم مطابقت اب سیدھا جاب درستگی فلو کھولتی ہے',
      'خصوصیت: ماہانہ بندش نوٹس ہر ٹیکنیشن کے لیے unread banner کی صورت میں ظاہر ہوتے ہیں',
      'خصوصیت: ٹیکنیشن ڈیش بورڈ میں موجودہ ماہ اور سالانہ خلاصے شامل',
      'معیار: 50 ڈومین ماسٹر آڈٹ مکمل۔ لوکلائزیشن اور استحکام کی اصلاحات',
    ],
    'ar': [
      'ميزة: إدخال الفواتير الشهرية المستلمة يقارن مرفوعات الشركة بمطالبات الفواتير',
      'ميزة: عدم التطابق يفتح مسار تصحيح المهمة الحالي مباشرة',
      'ميزة: إشعارات إغلاق الشهر تظهر كبانر غير مقروء حتى يفتحها كل فني',
      'ميزة: لوحة الفني تضيف لقطة الشهر الحالي وملخصات سنوية',
      'جودة: اكتمل تدقيق شامل لـ 50 مجالاً مع إصلاحات الترجمة والاستقرار',
    ],
  },
  '2.3.10': {
    'en': [
      'Feature: Technician dashboard now combines current-month stats with year-based summaries',
      'Feature: Month-close notices now show as unread banners until each technician opens them once',
      'Feature: Admin monthly received invoices intake now compares uploads against invoice claims',
      'Feature: Reconciliation mismatches now open the existing job correction flow directly',
    ],
    'ur': [
      'خصوصیت: ٹیکنیشن ڈیش بورڈ اب موجودہ ماہ کے اعداد اور سالانہ خلاصے ساتھ دکھاتا ہے',
      'خصوصیت: ماہانہ بندش نوٹس اب ہر ٹیکنیشن کے لیے unread banner کی صورت میں نظر آتے ہیں',
      'خصوصیت: ایڈمن received invoices intake اب اپ لوڈز کو invoice claims سے ملا کر دیکھتا ہے',
      'خصوصیت: reconciliation mismatch اب سیدھا موجودہ job correction flow کھولتا ہے',
    ],
    'ar': [
      'ميزة: لوحة تحكم الفني تعرض الآن إحصاءات الشهر الحالي مع ملخصات سنوية',
      'ميزة: إشعارات إغلاق الشهر تظهر الآن كبانر غير مقروء حتى يفتحها كل فني مرة واحدة',
      'ميزة: شاشة إدخال الفواتير المستلمة للمسؤول تقارن الآن الرفع مع مطالبات الفواتير',
      'ميزة: عدم تطابق التسوية يفتح الآن مسار تصحيح المهمة الحالي مباشرة',
    ],
  },
  '2.3.8': {
    'en': [
      'Release: Full sign-off gates completed (analyze, tests, Firestore rules lint/tests, web and APK builds)',
      'Fix: Session auth loading flow stabilized by avoiding silent null stream emissions',
      'Reliability: Release workflow and governance sync improved for safer production delivery',
    ],
    'ur': [
      'ریلیز: مکمل سائن آف گیٹس مکمل (analyze، tests، Firestore rules lint/tests، web اور APK builds)',
      'درستگی: سیشن auth loading فلو کو silent null stream سے بچا کر مستحکم کیا گیا',
      'اعتمادی: ریلیز workflow اور governance sync بہتر کی گئی تاکہ پیداوار میں ترسیل محفوظ رہے',
    ],
    'ar': [
      'إصدار: إكمال بوابات التوقيع النهائية بالكامل (التحليل، الاختبارات، تدقيق/اختبارات قواعد Firestore، وبناء الويب وAPK)',
      'إصلاح: تحسين استقرار تدفق تحميل المصادقة عبر تجنب بث null الصامت',
      'موثوقية: تحسين مسار الإصدار ومزامنة الحوكمة لتسليم إنتاجي أكثر أمانا',
    ],
  },
  '2.3.7': {
    'en': [
      'Feature: Technician dashboard job cards now surface company-specific invoice period ranges',
      'Feature: Job details screen now shows invoice period for company billing windows',
      'Test: Added regression coverage for invoice period badge rendering on technician dashboard',
    ],
    'ur': [
      'خصوصیت: ٹیکنیشن ڈیش بورڈ جاب کارڈز اب کمپنی کے مخصوص انوائس دورانیہ کو ظاہر کرتے ہیں',
      'خصوصیت: جاب تفصیل اسکرین اب کمپنی کے بلنگ ونڈوز کے لئے انوائس مدت دکھاتی ہے',
      'ٹیسٹ: ٹیکنیشن ڈیش بورڈ پر انوائس مدت بیج رینڈرنگ کے لئے ریگریشن کورج شامل کیا گیا',
    ],
    'ar': [
      'ميزة: بطاقات الوظائف في لوحة التحكم تظهر الآن نطاقات فترة الفاتورة الخاصة بالشركة',
      'ميزة: شاشة تفاصيل الوظيفة تعرض الآن فترة الفاتورة لنوافذ الفوترة الخاصة بالشركة',
      'اختبار: تمت إضافة تغطية انحدار لعرض شارة فترة الفاتورة في لوحة تحكم الفني',
    ],
  },
  '2.3.6': {
    'en': [
      'Security: Screen recording protection (FLAG_SECURE) extended to Job Details, Dashboard, Settings, and Team screens',
      'Fixed: Admin contact button now appears in Update Required screen with WhatsApp integration for support access',
      'Fixed: WhatsApp number normalization corrected for Pakistan numbers with Saudi Arabia context (NANP false positive)',
      'New: Privacy Policy infrastructure complete with URL constant and multi-language support',
      'Desktop: Admin shell now displays NavigationDrawer with all 11 admin routes on desktop (1024px+)',
      'Desktop: Tech shell now displays NavigationRail with all 8 technician routes on desktop (1024px+)',
    ],
    'ur': [
      'سیکیورٹی: اسکرین ریکارڈنگ محفوظیت جاب ڈیٹیلز، ڈیش بورڈ، ترتیبات، اور ٹیم اسکرینز تک بڑھائی',
      'درست کیا: ایڈمن رابطہ بٹن اپڈیٹ رکھی گئی اسکرین میں واٹس ایپ انضمام کے ساتھ ظاہر ہو رہا ہے',
      'درست کیا: واٹس ایپ نمبر ہنگامی نمبروں کے لیے درست کیا گیا (NANP غلط مثبت)',
      'نیا: رازداری کی پالیسی بنیادی ڈھانچہ مکمل اور کثیر لسانی معاونت کے ساتھ',
      'ڈیسک ٹاپ: ایڈمن شیل اب 11 ایڈمن راستوں کے ساتھ NavigationDrawer ظاہر کرتا ہے',
      'ڈیسک ٹاپ: ٹیک شیل اب 8 ٹیکنیشن راستوں کے ساتھ NavigationRail ظاہر کرتا ہے',
    ],
    'ar': [
      'الأمان: توسيع حماية تسجيل الشاشة لتشمل شاشات التفاصيل والعروض والإعدادات والفريق',
      'إصلاح: ظهور زر الاتصال بالمسؤول الآن في شاشة التحديث المطلوب مع تكامل واتساب',
      'إصلاح: تصحيح تطبيع أرقام واتساب للأرقام الباكستانية مع سياق المملكة العربية السعودية',
      'جديد: بنية سياسة الخصوصية كاملة مع دعم اللغات المتعددة',
      'سطح المكتب: يعرض غلاف المسؤول الآن درج التنقل مع جميع مسارات المسؤول على سطح المكتب',
      'سطح المكتب: يعرض غلاف الفني الآن سكة التنقل مع جميع مسارات الفني على سطح المكتب',
    ],
  },
  '2.3.4': {
    'en': [
      'Phone editing in Profile now uses country-code aware input and saves in E.164 format',
      'Improved WhatsApp number normalization for North American (NANP) local numbers',
      'Responsive width wrapper now applies consistently across technician and admin shell screens',
      'Crashlytics crash reporting enabled for Android release builds',
    ],
    'ur': [
      'پروفائل میں فون ایڈیٹنگ اب کنٹری کوڈ والے ان پٹ کے ساتھ E.164 فارمیٹ میں محفوظ ہوتی ہے',
      'شمالی امریکہ (NANP) کے لوکل نمبرز کے لیے واٹس ایپ نمبر نارملائزیشن بہتر کی گئی',
      'ریسپانسیو چوڑائی ریپر اب ٹیکنیشن اور ایڈمن دونوں شیل اسکرینز پر یکساں طور پر لاگو ہے',
      'Android ریلیز بلڈز کے لیے Crashlytics فعال کر دیا گیا',
    ],
    'ar': [
      'تحرير رقم الهاتف في الملف الشخصي أصبح يدعم رمز الدولة ويحفظ بصيغة E.164',
      'تحسين تطبيع أرقام واتساب لأرقام أمريكا الشمالية المحلية (NANP)',
      'تطبيق غلاف العرض المتجاوب بشكل موحّد على شاشات الفني والمسؤول داخل الشِل',
      'تم تفعيل Crashlytics لبُنى Android الإصدارية',
    ],
  },
  '2.3.1': {
    'en': [
      'Fixed: WhatsApp now opens the correct app on Samsung Galaxy devices — Business and Personal work correctly on all Android skins',
      'Fixed: Version numbering corrected (2.3.1 replaces incorrect 2.2.10)',
      'New: Admin web interface now shows a navigation rail on desktop (1024px+) instead of the mobile drawer',
      'Security: Screen recording protection expanded to Approvals, Settlement Inbox, and Profile screens',
    ],
    'ur': [
      'درست کیا: واٹس ایپ اب سام سنگ گلیکسی ڈیوائسز پر درست ایپ کھولتا ہے',
      'درست کیا: ورژن نمبر درست کیا گیا (2.3.1 نے 2.2.10 کی جگہ لی)',
      'نیا: ایڈمن ویب انٹرفیس اب ڈیسک ٹاپ پر نیویگیشن ریل دکھاتا ہے',
      'سیکیورٹی: اسکرین پروٹیکشن اپروولز اور پروفائل اسکرینز تک بڑھائی',
    ],
    'ar': [
      'إصلاح: واتساب يفتح الآن التطبيق الصحيح على أجهزة سامسونج جالاكسي',
      'إصلاح: تصحيح ترقيم الإصدار (2.3.1 يحل محل 2.2.10 الخاطئ)',
      'جديد: واجهة ويب المسؤول تعرض الآن شريط تنقل على سطح المكتب (1024 بكسل+)',
      'أمان: حماية تسجيل الشاشة موسّعة لتشمل الموافقات وصندوق التسويات والملف الشخصي',
    ],
  },
  '2.2.10': {
    'en': ['Governance: version sync (docs-only)'],
    'ur': ['ورژن سنک'],
    'ar': ['مزامنة الإصدار'],
  },
  '2.3.0': {
    'en': [
      'Web App Check now active on every live deployment — admin data is properly protected',
      'Screen recording protection expanded to All Jobs, Analytics, Flush Database, and Reports screens',
      'Company phone number field now has country code picker (same as technician phone)',
      'Website loading improved with branded spinner while app initialises',
    ],
    'ur': [
      'ویب App Check اب ہر لائیو ڈیپلوئمنٹ پر فعال — ایڈمن ڈیٹا مناسب طور پر محفوظ',
      'اسکرین ریکارڈنگ پروٹیکشن تمام جابز، اینالیٹکس، فلش ڈیٹابیس اور رپورٹس اسکرینز تک بڑھائی',
      'کمپنی فون نمبر فیلڈ میں اب کنٹری کوڈ پِکر موجود ہے',
    ],
    'ar': [
      'App Check للويب نشط الآن في كل عملية نشر مباشرة — بيانات المسؤول محمية بشكل صحيح',
      'حماية تسجيل الشاشة موسّعة لتشمل كل المهام والتحليلات وتنظيف قاعدة البيانات والتقارير',
      'حقل رقم هاتف الشركة يحتوي الآن على منتقي رمز الدولة',
    ],
  },
  '2.2.9': {
    'en': [
      'Deep audit: 8 new Dart lint rules added (safety-focused: avoid_slow_async_io, cancel_subscriptions, throw_in_finally, and more)',
      'Code fix: file cleanup now uses synchronous File API (avoid_slow_async_io compliance)',
      'Docs: PRD.md and ADR.md added to /docs/ — full product and architecture decision records',
      'Docs: MASTER_BLUEPRINT.md table formatting improved',
    ],
    'ur': [
      'گہرا آڈٹ: 8 نئے Dart لنٹ قوانین شامل کیے گئے (حفاظتی توجہ)',
      'کوڈ درست: فائل صفائی اب sync API استعمال کرتی ہے',
      'دستاویزات: /docs/ میں PRD.md اور ADR.md شامل کیے گئے',
    ],
    'ar': [
      'تدقيق معمّق: إضافة 8 قواعد Dart جديدة مركّزة على الأمان',
      'إصلاح: تنظيف الملفات يستخدم الآن File API المتزامن',
      'توثيق: إضافة PRD.md وADR.md إلى مجلد /docs/',
    ],
  },
  '2.2.8': {
    'en': [
      'Fixed: WhatsApp chooser now correctly detects which apps are installed — tapping Business or Personal opens the right app every time',
      'Fixed: WhatsApp on single-variant devices no longer shows a chooser that silently fails',
      'Updated: Flutter 3.44.0 + latest dependency upgrades',
      'Security: Web App Check CI gate is now a hard failure (not just a warning)',
      'Build: google-services Gradle plugin updated to 4.4.2',
    ],
    'ur': [
      'درست کیا: واٹس ایپ چوزر اب درست طریقے سے انسٹال شدہ ایپس کا پتہ لگاتا ہے — بزنس یا ذاتی ہر بار درست کھلتا ہے',
      'درست کیا: صرف ایک ورژن انسٹال ہونے پر چوزر ظاہر نہیں ہوتا',
      'اپڈیٹ: Flutter 3.44.0 اور تازہ ترین انحصاریات',
      'سیکیورٹی: Web App Check CI گیٹ اب سخت ناکامی ہے',
    ],
    'ar': [
      'إصلاح: منتقي واتساب يكتشف الآن التطبيقات المثبتة بشكل صحيح — الضغط على العمل أو الشخصي يفتح التطبيق الصحيح في كل مرة',
      'إصلاح: لا يظهر منتقي واتساب على أجهزة ذات إصدار واحد',
      'تحديث: Flutter 3.44.0 وأحدث التبعيات',
      'أمان: بوابة CI لـ App Check الويب أصبحت فشلاً صارماً',
    ],
  },
  '2.2.7': {
    'en': [
      'Fixed: admin bulk transfer now shows a confirmation dialog before committing',
      'Fixed: filter changes in the All Jobs screen now clear multi-selection',
      'Fixed: job limit note only shown when 150-record cap is actually hit',
      'Fixed: tech transfer button hidden for jobs in a locked period',
      'Improved: WhatsNew dialog now skips display for governance-only version bumps',
      'Improved: WhatsNew dialog uses theme-adaptive colors (no hardcoded white)',
      'Pre-commit hook: governance-only commits no longer trigger a version bump',
      'CI: added gates for _changelog completeness, Colors.white, and App Check key',
      'Security: transfer approve/reject now use atomic Firestore transactions',
      'Fix: ApprovalConfig.toMap() no longer leaks FieldValue into the model layer',
      'Fix: phone input strips all leading zeros (not just one)',
      'Fix: phone input adds autofill hints for password managers',
      'CI: removed dead "Resolve firebase_options.dart" step from build-debug job',
    ],
    'ur': [
      'درست کیا: بلک ٹرانسفر سے پہلے تصدیقی ڈائیلاگ شامل',
      'درست کیا: فلٹر بدلنے پر ملٹی سیلیکشن صاف ہو جاتی ہے',
      'درست کیا: جاب لمٹ نوٹ صرف اس وقت دکھائی دیتا ہے جب 150 کی حد پہنچے',
      'درست کیا: بند پیریڈ کی جابز پر ٹرانسفر بٹن چھپا دیا گیا',
      'بہتری: "نیا کیا ہے" ڈائیلاگ صرف اصل اپڈیٹ پر دکھائی دیتا ہے',
      'بہتری: ڈائیلاگ کے رنگ تھیم کے مطابق ڈھلتے ہیں',
      'بہتری: گورننس کمٹ پر ورژن نمبر نہیں بڑھتا',
      'سیکیورٹی: ٹرانسفر منظوری/مسترد اب محفوظ Firestore ٹرانزیکشن استعمال کرتے ہیں',
    ],
    'ar': [
      'إصلاح: إضافة حوار تأكيد قبل تنفيذ النقل الجماعي',
      'إصلاح: تغيير الفلتر يمسح التحديد المتعدد تلقائياً',
      'إصلاح: ملاحظة حد المهام تظهر فقط عند بلوغ 150 سجلاً',
      'إصلاح: إخفاء زر النقل للمهام في الفترة المقفلة',
      'تحسين: حوار "ما الجديد" يظهر فقط عند تحديثات حقيقية',
      'تحسين: ألوان الحوار تتكيف مع قالب التطبيق',
      'تحسين: الإيداعات الإدارية لا تسبب زيادة رقم الإصدار',
      'أمان: الموافقة/الرفض على النقل تستخدم معاملات Firestore الآمنة',
    ],
  },
  '2.2.5': {
    'en': [
      'Country code picker on all phone number fields — KSA pre-selected, 95+ countries, E.164 normalisation',
      'Search now covers phone number and job ID in approvals, all-jobs, and history screens',
      'Technician transfer request button added to job detail screen — request, cancel, or direct-transfer',
      'WhatsApp numbers normalised automatically — local KSA numbers (05XX…) now open correctly',
      'WhatsApp chooser labels now translated in Arabic and Urdu',
      'CI now builds an Android App Bundle (AAB) for Play Store submissions',
    ],
    'ur': [
      'تمام فون نمبر خانوں میں ملک کوڈ منتخب کریں — سعودی عرب پہلے سے منتخب، 95+ ممالک',
      'فون نمبر اور جاب ID سے تلاش — اپروولز، تمام جابز اور تاریخ اسکرین میں',
      'جاب ڈیٹیل اسکرین پر تکنیشن ٹرانسفر درخواست بٹن — درخواست دیں، منسوخ کریں یا براہ راست منتقل کریں',
      'واٹس ایپ نمبر خودکار درست — مقامی کے ایس اے نمبر (05XX…) اب درست کھلتے ہیں',
      'واٹس ایپ چوزر لیبل اردو اور عربی میں ترجمہ شدہ',
      'CI اب Play Store کے لیے Android App Bundle (AAB) بناتا ہے',
    ],
    'ar': [
      'منتقي رمز الدولة في جميع حقول الهاتف — المملكة العربية السعودية محددة مسبقاً، 95+ دولة',
      'البحث يشمل الآن رقم الهاتف ومعرّف المهمة في شاشات الموافقات والمهام والسجل',
      'زر طلب نقل المهمة في شاشة تفاصيل المهمة — اطلب أو ألغِ أو انقل مباشرةً',
      'تطبيع أرقام واتساب تلقائياً — الأرقام المحلية السعودية (05XX…) تُفتح بشكل صحيح الآن',
      'تسميات اختيار واتساب مترجمة للعربية والأردية',
      'CI يبني الآن Android App Bundle (AAB) لمتجر Play',
    ],
  },
  '2.2.4': {
    'en': [
      'What\'s New dialog added — shown once per update with feature list in English, Urdu, and Arabic',
      'Governance: CI now enforces that MASTER_BLUEPRINT version matches pubspec.yaml',
      'CI/CD coverage threshold raised from 60% to 80%',
    ],
    'ur': [
      '"نیا کیا ہے" ڈائیلاگ شامل — ہر اپڈیٹ پر ایک بار اردو، انگریزی اور عربی میں',
      'گورننس: CI اب یقینی بناتا ہے کہ MASTER_BLUEPRINT ورژن pubspec.yaml سے مطابقت رکھے',
      'CI کوریج کی حد 60% سے بڑھا کر 80% کر دی گئی',
    ],
    'ar': [
      'إضافة مربع حوار "ما الجديد" — يظهر مرة واحدة عند كل تحديث بالعربية والأردية والإنجليزية',
      'الحوكمة: يتحقق CI الآن من تطابق إصدار MASTER_BLUEPRINT مع pubspec.yaml',
      'رُفع حد التغطية في CI من 60% إلى 80%',
    ],
  },
  '2.2.2': {
    'en': [
      'WhatsApp chooser: pick Business or regular WhatsApp when opening a contact\'s chat',
      'Phone number field added to technician creation',
      'Transferred badge on job cards — shows when a job was reassigned',
      'Transfer details (from whom, date) on the job detail screen',
      'Bulk job transfer for admins — long-press to select multiple jobs, then transfer all at once',
      'Job list capped at 150 most-recent entries for faster loading',
    ],
    'ur': [
      'واٹس ایپ چوزر: رابطے کی چیٹ کھولتے وقت بزنس یا عام واٹس ایپ منتخب کریں',
      'تکنیشن بنانے میں فون نمبر کا خانہ شامل کیا گیا',
      'جاب کارڈ پر "ٹرانسفرڈ" بیج — دکھاتا ہے کہ جاب کسی اور کو دی گئی',
      'جاب ڈیٹیل اسکرین پر ٹرانسفر کی تفصیل (کس سے، تاریخ)',
      'ایڈمن کے لیے بلک جاب ٹرانسفر — متعدد جابز منتخب کر کے ایک ساتھ ٹرانسفر کریں',
      'جاب لسٹ آخری 150 اندراجات تک محدود کی گئی برائے تیز رفتار لوڈنگ',
    ],
    'ar': [
      'اختيار واتساب: حدد واتساب للأعمال أو العادي عند فتح محادثة جهة اتصال',
      'إضافة حقل رقم الهاتف عند إنشاء فني جديد',
      'شارة "منقول" على بطاقات المهام — تظهر عند إعادة تعيين المهمة',
      'تفاصيل النقل (من من، التاريخ) في شاشة تفاصيل المهمة',
      'نقل مهام متعدد للمسؤولين — اضغط مطولاً لتحديد مهام متعددة ثم انقلها دفعةً واحدة',
      'قائمة المهام محدودة بآخر 150 إدخالاً لتحميل أسرع',
    ],
  },
  '2.2.1': {
    'en': [
      'Fixed: "Request Transfer" button shown even when admin approval is not required',
      'Fixed: Technician transfer dialog showed "No active technicians" error incorrectly',
    ],
    'ur': [
      'درست کیا: "ٹرانسفر کی درخواست" بٹن غیر ضروری طور پر ظاہر ہوتا تھا',
      'درست کیا: تکنیشن ٹرانسفر ڈائیلاگ میں "کوئی فعال تکنیشن نہیں" غلطی',
    ],
    'ar': [
      'إصلاح: ظهور زر "طلب نقل" حتى عندما لا يشترط موافقة المسؤول',
      'إصلاح: خطأ "لا يوجد فنيون نشطون" في نافذة نقل المهمة',
    ],
  },
  '2.1.0': {
    'en': [
      'Job transfer: admin can reassign any unpaid job to a different technician',
      'Minimum build enforcement: techs with outdated APK are guided to update',
      'WhatsApp chat opening now works correctly on Android 11+',
      'Historical import improvements: keyword validation, locked-period warning',
    ],
    'ur': [
      'جاب ٹرانسفر: ایڈمن کسی بھی غیر ادا شدہ جاب کو دوسرے تکنیشن کو دے سکتا ہے',
      'پرانا APK رکھنے والے تکنیشن کو اپڈیٹ کرنے کی ہدایت ملتی ہے',
      'Android 11+ پر واٹس ایپ چیٹ اب درست طریقے سے کھلتی ہے',
      'تاریخی امپورٹ میں بہتری: درست تصدیق، بند پیریڈ کی وارننگ',
    ],
    'ar': [
      'نقل المهام: يمكن للمسؤول إعادة تعيين أي مهمة غير مدفوعة لفني آخر',
      'إلزام الإصدار الأدنى: يُوجَّه الفنيون ذوو APK القديم للتحديث',
      'فتح محادثة واتساب يعمل بشكل صحيح على Android 11+',
      'تحسينات الاستيراد التاريخي: التحقق من الكلمة المفتاحية، تحذير الفترة المقفلة',
    ],
  },
};

// ---------------------------------------------------------------------------
// Checker — call once from shell initState after first frame
// ---------------------------------------------------------------------------

class WhatsNewChecker {
  WhatsNewChecker._();

  static Future<void> checkAndShow(BuildContext context) async {
    final info = await PackageInfo.fromPlatform();
    final currentVersion = '${info.version}+${info.buildNumber}';

    // WND-002: skip silently if this version has no changelog entry.
    // Governance-only bumps produce phantom versions with no user-facing content.
    if (!_changelog.containsKey(info.version)) return;

    final prefs = await SharedPreferences.getInstance();
    final lastSeen = prefs.getString(AppConstants.lastSeenVersionKey) ?? '';

    if (lastSeen == currentVersion) return;

    if (!context.mounted) return;

    // WND-003: persist AFTER the dialog is shown (not before) so a background
    // event cannot mark the dialog as seen without it actually displaying.
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => WhatsNewDialog(versionName: info.version),
    );

    // Dialog was shown (or dismissed) — mark this version as seen.
    await prefs.setString(AppConstants.lastSeenVersionKey, currentVersion);
  }
}

// ---------------------------------------------------------------------------
// Dialog widget
// ---------------------------------------------------------------------------

class WhatsNewDialog extends StatelessWidget {
  const WhatsNewDialog({super.key, required this.versionName});

  /// The versionName from PackageInfo (e.g. '2.2.2').
  final String versionName;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    // Collect entries to display: current version first, then older ones
    // in order, limited to 3 versions total.
    final entries = _buildEntries(lang);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cs.primary, cs.primary.withValues(alpha: 0.7)],
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cs.onPrimary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.new_releases_rounded,
                    color: cs.onPrimary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.whatsNewTitle,
                        style: tt.titleLarge?.copyWith(
                          color: cs.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'v$versionName',
                        style: tt.bodySmall?.copyWith(
                          color: cs.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: cs.onPrimary),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: l.cancel,
                ),
              ],
            ),
          ),
          // ── Content ─────────────────────────────────────────────────────
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 380),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: entries,
              ),
            ),
          ),
          // ── Footer ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.whatsNewGotIt),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildEntries(String lang) {
    final widgets = <Widget>[];
    final ordered = _orderedVersions();

    for (final version in ordered) {
      final localeMap = _changelog[version];
      if (localeMap == null) continue;
      final items = localeMap[lang] ?? localeMap['en'] ?? const <String>[];
      if (items.isEmpty) continue;

      if (widgets.isNotEmpty) {
        widgets.add(const Divider(height: 24));
      }

      widgets.add(
        _VersionSection(
          version: version,
          items: items,
          isCurrent: version == versionName,
          actions: _actionsForVersion(version, items.length),
        ),
      );
    }

    return widgets;
  }

  List<String?> _actionsForVersion(String version, int itemCount) {
    final routes = switch (version) {
      '2.8.0' => const [
        '/admin/daily-assignments',
        '/admin/daily-assignments',
        null,
      ],
      '2.7.5' => const [
        '/admin/daily-assignments',
        '/admin/daily-assignments',
        null,
      ],
      '2.7.1' => const ['/admin/settlements', '/admin/settlements', null],
      '2.6.2' => const [
        '/admin/statement',
        '/admin/statement',
        '/tech/statement',
        '/admin/companies',
      ],
      '2.4.0' => const [
        '/admin/received-invoices',
        '/admin/reconcile',
        null,
        '/tech',
      ],
      '2.3.6' => const [
        '/admin/settings',
        '/admin/settings',
        '/admin/companies',
        '/admin',
      ],
      '2.2.5' => const ['/tech/profile', '/admin/approvals', null],
      _ => const <String?>[],
    };
    return List<String?>.generate(
      itemCount,
      (index) => index < routes.length ? routes[index] : null,
    );
  }

  /// Returns changelog versions in descending order, current version first.
  List<String> _orderedVersions() {
    final keys = _changelog.keys.toList();
    keys.sort((a, b) => _compareVersions(b, a)); // descending
    // Ensure current version is first if present
    if (keys.contains(versionName)) {
      keys.remove(versionName);
      keys.insert(0, versionName);
    }
    return keys.take(5).toList();
  }

  static int _compareVersions(String a, String b) {
    final aParts = a.split('.').map(int.tryParse).toList();
    final bParts = b.split('.').map(int.tryParse).toList();
    for (var i = 0; i < 3; i++) {
      final av = i < aParts.length ? (aParts[i] ?? 0) : 0;
      final bv = i < bParts.length ? (bParts[i] ?? 0) : 0;
      if (av != bv) return av.compareTo(bv);
    }
    return 0;
  }
}

// ---------------------------------------------------------------------------
// Version section widget
// ---------------------------------------------------------------------------

class _VersionSection extends StatelessWidget {
  const _VersionSection({
    required this.version,
    required this.items,
    required this.isCurrent,
    required this.actions,
  });

  final String version;
  final List<String> items;
  final bool isCurrent;
  final List<String?> actions;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: cs.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'v$version',
                style: tt.labelSmall?.copyWith(
                  color: cs.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (isCurrent) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: cs.tertiary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  AppLocalizations.of(context)!.whatsNewLatest,
                  style: tt.labelSmall?.copyWith(
                    color: cs.tertiary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        ...items.asMap().entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 5, end: 8),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cs.primary,
                    ),
                  ),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _ChangeTypeChip(label: _changeType(entry.value, context)),
                      Text(_stripChangeType(entry.value), style: tt.bodySmall),
                      if (entry.key < actions.length &&
                          actions[entry.key] != null)
                        ActionChip(
                          avatar: const Icon(
                            Icons.open_in_new_rounded,
                            size: 14,
                          ),
                          label: Text(
                            AppLocalizations.of(context)!.whatsNewExplore,
                          ),
                          onPressed: () {
                            final route = actions[entry.key];
                            if (route != null) {
                              Navigator.of(context).pop();
                              context.push(route);
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _changeType(String item, BuildContext context) {
    final separator = item.indexOf(':');
    if (separator <= 0) {
      return AppLocalizations.of(context)!.whatsNewUpdateType;
    }
    return item.substring(0, separator).trim();
  }

  static String _stripChangeType(String item) {
    final separator = item.indexOf(':');
    if (separator <= 0 || separator == item.length - 1) return item;
    return item.substring(separator + 1).trim();
  }
}

class _ChangeTypeChip extends StatelessWidget {
  const _ChangeTypeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final normalized = label.toLowerCase();
    final color = normalized.contains('fix')
        ? cs.error
        : normalized.contains('security')
        ? cs.tertiary
        : normalized.contains('quality') || normalized.contains('test')
        ? cs.secondary
        : cs.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
