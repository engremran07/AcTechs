sealed class AppException implements Exception {
  const AppException(this.code, this.messageEn, this.messageUr, this.messageAr);

  final String code;
  final String messageEn;
  final String messageUr;
  final String messageAr;

  String message(String locale) {
    return switch (locale) {
      'ur' => messageUr,
      'ar' => messageAr,
      _ => messageEn,
    };
  }

  @override
  String toString() => '$runtimeType($code): $messageEn';
}

class AuthException extends AppException {
  const AuthException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory AuthException.wrongCredentials() => const AuthException(
    'auth_wrong_credentials',
    'Wrong email or password. Please check and try again.',
    'غلط ای میل یا پاس ورڈ۔ براہ کرم دوبارہ چیک کریں۔',
    'بريد إلكتروني أو كلمة مرور خاطئة. يرجى المحاولة مرة أخرى.',
  );

  factory AuthException.accountDisabled() => const AuthException(
    'auth_account_disabled',
    'This account has been disabled. Contact support.',
    'یہ اکاؤنٹ غیر فعال کر دیا گیا ہے۔ سپورٹ سے رابطہ کریں۔',
    'تم تعطيل هذا الحساب. تواصل مع الدعم.',
  );

  factory AuthException.accountNotProvisioned() => const AuthException(
    'auth_account_not_provisioned',
    'Your profile could not be found. Please sign in again.',
    'آپ کا پروفائل نہیں ملا۔ دوبارہ سائن ان کریں۔',
    'تعذر العثور على ملفك الشخصي. يرجى تسجيل الدخول مرة أخرى.',
  );

  factory AuthException.registrationFailed() => const AuthException(
    'auth_registration_failed',
    'Your account could not be created. Please try again.',
    'آپ کا اکاؤنٹ نہیں بن سکا۔ دوبارہ کوشش کریں۔',
    'تعذر إنشاء حسابك. يرجى المحاولة مرة أخرى.',
  );

  factory AuthException.emailNotVerified() => const AuthException(
    'auth_email_not_verified',
    'Please verify your email address to continue.',
    'جاری رکھنے کے لیے اپنے ای میل کی تصدیق کریں۔',
    'يرجى تأكيد بريدك الإلكتروني للمتابعة.',
  );

  factory AuthException.verificationSendFailed() => const AuthException(
    'auth_verification_send_failed',
    'Could not send the verification email. Please try again shortly.',
    'تصدیقی ای میل نہیں بھیجی جا سکی۔ تھوڑی دیر بعد دوبارہ کوشش کریں۔',
    'تعذر إرسال رسالة التحقق. حاول مرة أخرى بعد قليل.',
  );

  factory AuthException.tooManyAttempts() => const AuthException(
    'auth_too_many_attempts',
    'Too many failed attempts. Please wait a few minutes.',
    'بہت زیادہ ناکام کوششیں۔ چند منٹ انتظار کریں۔',
    'محاولات فاشلة كثيرة. انتظر بضع دقائق.',
  );

  factory AuthException.sessionExpired() => const AuthException(
    'auth_session_expired',
    'Your session has expired. Please sign in again.',
    'آپ کا سیشن ختم ہو گیا۔ دوبارہ سائن ان کریں۔',
    'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.',
  );

  factory AuthException.updateFailed() => const AuthException(
    'auth_update_failed',
    'Could not update your profile. Please try again.',
    'پروفائل اپ ڈیٹ نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
    'تعذر تحديث ملفك الشخصي. حاول مرة أخرى.',
  );

  factory AuthException.invalidEmail() => const AuthException(
    'auth_invalid_email',
    'Please enter a valid email address.',
    'براہ کرم درست ای میل درج کریں۔',
    'يرجى إدخال بريد إلكتروني صحيح.',
  );

  factory AuthException.emailAlreadyInUse() => const AuthException(
    'auth_email_in_use',
    'This email is already in use by another account.',
    'یہ ای میل پہلے سے کسی اور اکاؤنٹ میں استعمال ہو رہی ہے۔',
    'هذا البريد مستخدم بالفعل بواسطة حساب آخر.',
  );

  factory AuthException.weakPassword() => const AuthException(
    'auth_weak_password',
    'Password is too weak. Use at least 6 characters.',
    'پاس ورڈ کمزور ہے۔ کم از کم 6 حروف استعمال کریں۔',
    'كلمة المرور ضعيفة. استخدم 6 أحرف على الأقل.',
  );

  factory AuthException.recentLoginRequired() => const AuthException(
    'auth_recent_login_required',
    'Please sign in again before changing sensitive account details.',
    'حساس اکاؤنٹ تبدیلیوں سے پہلے دوبارہ سائن اِن کریں۔',
    'يرجى تسجيل الدخول مرة أخرى قبل تعديل بيانات الحساب الحساسة.',
  );

  factory AuthException.resetNetworkError() => const AuthException(
    'auth_reset_network',
    'No internet connection. Please connect and try again.',
    'انٹرنیٹ کنکشن نہیں ہے۔ براہ کرم کنکٹ کریں اور دوبارہ کوشش کریں۔',
    'لا يوجد اتصال بالإنترنت. يرجى الاتصال والمحاولة مرة أخرى.',
  );

  factory AuthException.resetRateLimit() => const AuthException(
    'auth_reset_rate_limit',
    'Too many reset requests. Please wait a few minutes and try again.',
    'بہت زیادہ ری سیٹ درخواستیں۔ براہ کرم چند منٹ انتظار کریں اور دوبارہ کوشش کریں۔',
    'طلبات إعادة تعيين كثيرة جداً. يرجى الانتظار بضع دقائق والمحاولة مرة أخرى.',
  );

  factory AuthException.resetFailed() => const AuthException(
    'auth_reset_failed',
    'Could not send reset email. Check the address and try again.',
    'ری سیٹ ای میل نہیں بھیجی جا سکی۔ پتہ چیک کریں اور دوبارہ کوشش کریں۔',
    'تعذر إرسال البريد الإلكتروني لإعادة التعيين. تحقق من العنوان وحاول مرة أخرى.',
  );

  factory AuthException.fromFirebase(String firebaseCode) {
    return switch (firebaseCode) {
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' => AuthException.wrongCredentials(),
      'user-disabled' => AuthException.accountDisabled(),
      'too-many-requests' => AuthException.tooManyAttempts(),
      'invalid-email' => AuthException.invalidEmail(),
      'email-already-in-use' => AuthException.emailAlreadyInUse(),
      'weak-password' => AuthException.weakPassword(),
      'requires-recent-login' => AuthException.recentLoginRequired(),
      'network-request-failed' => AuthException.resetNetworkError(),
      _ => const AuthException(
        'auth_unknown',
        'Something went wrong. Please try again.',
        'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔',
        'حدث خطأ ما. حاول مرة أخرى.',
      ),
    };
  }
}

/// Thrown when owner-scoped data is requested while nobody is signed in.
class NoOwnerSession extends AppException {
  const NoOwnerSession()
    : super(
        'no_owner_session',
        'Please sign in to continue.',
        'جاری رکھنے کے لیے سائن ان کریں۔',
        'يرجى تسجيل الدخول للمتابعة.',
      );
}

class NetworkException extends AppException {
  const NetworkException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory NetworkException.offline() => const NetworkException(
    'network_offline',
    "You're offline. Your work is saved and will sync automatically when connected.",
    'آپ آف لائن ہیں۔ آپ کا کام محفوظ ہے اور کنکشن ملنے پر خود بخود سنک ہوگا۔',
    'أنت غير متصل. عملك محفوظ وسيتم المزامنة تلقائياً عند الاتصال.',
  );

  factory NetworkException.syncFailed() => const NetworkException(
    'network_sync_failed',
    "Couldn't sync your data. We'll retry automatically.",
    'ڈیٹا سنک نہیں ہو سکا۔ خود بخود دوبارہ کوشش ہوگی۔',
    'تعذرت مزامنة بياناتك. سنعيد المحاولة تلقائياً.',
  );
}

class SettingsException extends AppException {
  const SettingsException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory SettingsException.invalidPhoneCountry() => const SettingsException(
    'settings_invalid_phone_country',
    'Select a supported default phone country.',
    'فون کے لیے ایک معاون ملک منتخب کریں۔',
    'اختر دولة مدعومة كبلد افتراضي لأرقام الهاتف.',
  );
}

class JobException extends AppException {
  const JobException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory JobException.noInvoice() => const JobException(
    'job_no_invoice',
    'Please enter an invoice number.',
    'براہ کرم انوائس نمبر درج کریں۔',
    'يرجى إدخال رقم الفاتورة.',
  );

  factory JobException.noUnits() => const JobException(
    'job_no_units',
    'Add at least one AC unit before saving.',
    'محفوظ کرنے سے پہلے کم از کم ایک اے سی یونٹ شامل کریں۔',
    'أضف وحدة تكييف واحدة على الأقل قبل الحفظ.',
  );

  factory JobException.saveFailed() => const JobException(
    'job_save_failed',
    "Couldn't save your job. We'll retry in a moment.",
    'آپ کا کام محفوظ نہیں ہو سکا۔ تھوڑی دیر میں دوبارہ کوشش ہوگی۔',
    'تعذر حفظ عملك. سنعيد المحاولة بعد لحظات.',
  );

  factory JobException.loadFailed() => const JobException(
    'job_load_failed',
    "Couldn't load your jobs. Please try again.",
    'آپ کے کام لوڈ نہیں ہو سکے۔ دوبارہ کوشش کریں۔',
    'تعذر تحميل أعمالك. حاول مرة أخرى.',
  );

  factory JobException.notFound() => const JobException(
    'job_not_found',
    'This job could not be found. It may have been deleted.',
    'یہ کام نہیں ملا۔ ہو سکتا ہے اسے حذف کر دیا گیا ہو۔',
    'تعذر العثور على هذه المهمة. ربما تم حذفها.',
  );

  factory JobException.duplicateInvoice() => const JobException(
    'job_duplicate_invoice',
    'A job with this invoice number already exists.',
    'اس انوائس نمبر سے پہلے سے ایک کام موجود ہے۔',
    'يوجد عمل بهذا الرقم بالفعل.',
  );

  factory JobException.permissionDenied() => const JobException(
    'job_permission_denied',
    'Permission denied. Please sign in again and retry.',
    'اجازت نہیں۔ دوبارہ سائن ان کر کے کوشش کریں۔',
    'ليس لديك إذن. سجّل الدخول مرة أخرى وحاول.',
  );

  factory JobException.sharesMismatch() => const JobException(
    'job_shares_mismatch',
    'Technician shares must add up to the units on the invoice.',
    'ٹیکنیشن کے حصے انوائس کے یونٹس کے برابر ہونے چاہییں۔',
    'يجب أن يساوي مجموع حصص الفنيين وحدات الفاتورة.',
  );

  factory JobException.tooManyVisits({required int max}) => JobException(
    'job_too_many_visits',
    'A job can have at most $max visits.',
    'ایک کام میں زیادہ سے زیادہ $max وزٹ ہو سکتے ہیں۔',
    'يمكن أن تحتوي المهمة على $max زيارة كحد أقصى.',
  );
}

class TechnicianException extends AppException {
  const TechnicianException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory TechnicianException.duplicatePhone() => const TechnicianException(
    'technician_duplicate_phone',
    'This phone number already belongs to another technician.',
    'یہ فون نمبر پہلے سے کسی دوسرے ٹیکنیشن کا ہے۔',
    'رقم الهاتف هذا مسجل بالفعل لفني آخر.',
  );

  factory TechnicianException.notFound() => const TechnicianException(
    'technician_not_found',
    'This technician could not be found.',
    'یہ ٹیکنیشن نہیں ملا۔',
    'تعذر العثور على هذا الفني.',
  );

  factory TechnicianException.limitReached({
    required int max,
  }) => TechnicianException(
    'technician_limit_reached',
    'You can keep at most $max technicians. Archive one to add another.',
    'آپ زیادہ سے زیادہ $max ٹیکنیشن رکھ سکتے ہیں۔ نیا شامل کرنے کے لیے کسی کو آرکائیو کریں۔',
    'يمكنك الاحتفاظ بحد أقصى $max فني. أرشف فنياً لإضافة آخر.',
  );

  factory TechnicianException.saveFailed() => const TechnicianException(
    'technician_save_failed',
    "Couldn't save the technician. Please try again.",
    'ٹیکنیشن محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
    'تعذر حفظ الفني. حاول مرة أخرى.',
  );

  factory TechnicianException.loadFailed() => const TechnicianException(
    'technician_load_failed',
    "Couldn't load your technicians. Please try again.",
    'ٹیکنیشنز لوڈ نہیں ہو سکے۔ دوبارہ کوشش کریں۔',
    'تعذر تحميل الفنيين. حاول مرة أخرى.',
  );
}

class AccountWipeException extends AppException {
  const AccountWipeException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory AccountWipeException.failed() => const AccountWipeException(
    'wipe_failed',
    "Couldn't erase your data. Please check your connection and try again.",
    'آپ کا ڈیٹا مٹایا نہیں جا سکا۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
    'تعذر مسح بياناتك. تحقق من اتصالك وحاول مرة أخرى.',
  );

  factory AccountWipeException.requiresInternet() => const AccountWipeException(
    'wipe_requires_internet',
    'Erasing data requires a live internet connection. Reconnect and try again.',
    'ڈیٹا مٹانے کے لیے فعال انٹرنیٹ کنکشن ضروری ہے۔ دوبارہ کنکٹ ہو کر کوشش کریں۔',
    'يتطلب مسح البيانات اتصالاً مباشراً بالإنترنت. أعد الاتصال ثم حاول مرة أخرى.',
  );

  factory AccountWipeException.wrongPassword() => const AccountWipeException(
    'wipe_wrong_password',
    'Incorrect password. Please try again.',
    'غلط پاس ورڈ۔ دوبارہ کوشش کریں۔',
    'كلمة المرور غير صحيحة. حاول مرة أخرى.',
  );

  factory AccountWipeException.incomplete() => const AccountWipeException(
    'wipe_incomplete',
    'Erasing was interrupted. Open Reset Data again to finish it.',
    'مٹانے کا عمل رک گیا۔ اسے مکمل کرنے کے لیے ڈیٹا ری سیٹ دوبارہ کھولیں۔',
    'توقف المسح. افتح إعادة تعيين البيانات مرة أخرى لإكماله.',
  );
}

class ExpenseException extends AppException {
  const ExpenseException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory ExpenseException.saveFailed() => const ExpenseException(
    'expense_save_failed',
    "Couldn't save your entry. Please check your connection and try again.",
    'آپ کا اندراج محفوظ نہیں ہو سکا۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
    'تعذر حفظ الإدخال. تحقق من اتصالك وحاول مرة أخرى.',
  );

  factory ExpenseException.deleteFailed() => const ExpenseException(
    'expense_delete_failed',
    "Couldn't delete the entry. Please try again.",
    'اندراج حذف نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
    'تعذر حذف الإدخال. حاول مرة أخرى.',
  );

  factory ExpenseException.permissionDenied() => const ExpenseException(
    'expense_permission_denied',
    'Permission denied. Please sign in again and retry.',
    'اجازت نہیں۔ دوبارہ سائن ان کر کے کوشش کریں۔',
    'ليس لديك إذن. سجّل الدخول مرة أخرى وحاول.',
  );
}

class EarningException extends AppException {
  const EarningException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory EarningException.saveFailed() => const EarningException(
    'earning_save_failed',
    "Couldn't save your earning. Please check your connection and try again.",
    'آپ کی آمدنی محفوظ نہیں ہو سکی۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
    'تعذر حفظ الإيراد. تحقق من اتصالك وحاول مرة أخرى.',
  );

  factory EarningException.deleteFailed() => const EarningException(
    'earning_delete_failed',
    "Couldn't delete the earning. Please try again.",
    'آمدنی حذف نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر حذف الإيراد. حاول مرة أخرى.',
  );

  factory EarningException.updateFailed() => const EarningException(
    'earning_update_failed',
    "Couldn't save changes to the earning. Please try again.",
    'آمدنی میں تبدیلیاں محفوظ نہیں ہو سکیں۔ دوبارہ کوشش کریں۔',
    'تعذر حفظ تغييرات الإيراد. حاول مرة أخرى.',
  );

  factory EarningException.permissionDenied() => const EarningException(
    'earning_permission_denied',
    'Permission denied. Please sign in again and retry.',
    'اجازت نہیں۔ دوبارہ سائن ان کر کے کوشش کریں۔',
    'ليس لديك إذن. سجّل الدخول مرة أخرى وحاول.',
  );
}

class AcInstallException extends AppException {
  const AcInstallException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory AcInstallException.saveFailed() => const AcInstallException(
    'ac_install_save_failed',
    "Couldn't save the installation record. Please check your connection and try again.",
    'تنصیب ریکارڈ محفوظ نہیں ہو سکا۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
    'تعذر حفظ سجل التركيب. تحقق من اتصالك وحاول مرة أخرى.',
  );

  factory AcInstallException.deleteFailed() => const AcInstallException(
    'ac_install_delete_failed',
    "Couldn't delete the installation record. Please try again.",
    'تنصیب ریکارڈ حذف نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
    'تعذر حذف سجل التركيب. حاول مرة أخرى.',
  );

  factory AcInstallException.updateFailed() => const AcInstallException(
    'ac_install_update_failed',
    "Couldn't update the installation record. Please try again.",
    'تنصیب ریکارڈ اپ ڈیٹ نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
    'تعذر تحديث سجل التركيب. حاول مرة أخرى.',
  );
}

class DailyInvoiceException extends AppException {
  const DailyInvoiceException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory DailyInvoiceException.saveFailed() => const DailyInvoiceException(
    'daily_invoice_save_failed',
    "Couldn't save the daily invoice. Please try again.",
    'روزانہ انوائس محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر حفظ الفاتورة اليومية. حاول مرة أخرى.',
  );

  factory DailyInvoiceException.loadFailed() => const DailyInvoiceException(
    'daily_invoice_load_failed',
    "Couldn't load the daily invoices. Please try again.",
    'روزانہ انوائسز لوڈ نہیں ہو سکیں۔ دوبارہ کوشش کریں۔',
    'تعذر تحميل الفواتير اليومية. حاول مرة أخرى.',
  );

  factory DailyInvoiceException.updateFailed() => const DailyInvoiceException(
    'daily_invoice_update_failed',
    "Couldn't update the daily invoice. Please try again.",
    'روزانہ انوائس اپ ڈیٹ نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر تحديث الفاتورة اليومية. حاول مرة أخرى.',
  );

  factory DailyInvoiceException.alreadyConverted() =>
      const DailyInvoiceException(
        'daily_invoice_already_converted',
        'This daily invoice was already converted to a job.',
        'یہ روزانہ انوائس پہلے ہی کام میں تبدیل ہو چکی ہے۔',
        'تم تحويل هذه الفاتورة اليومية إلى مهمة بالفعل.',
      );
}

class InvoiceException extends AppException {
  const InvoiceException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory InvoiceException.saveFailed() => const InvoiceException(
    'invoice_save_failed',
    "Couldn't save the invoice. Please try again.",
    'انوائس محفوظ نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر حفظ الفاتورة. حاول مرة أخرى.',
  );

  factory InvoiceException.loadFailed() => const InvoiceException(
    'invoice_load_failed',
    "Couldn't load the invoices. Please try again.",
    'انوائسز لوڈ نہیں ہو سکیں۔ دوبارہ کوشش کریں۔',
    'تعذر تحميل الفواتير. حاول مرة أخرى.',
  );

  factory InvoiceException.notFound() => const InvoiceException(
    'invoice_not_found',
    'This invoice could not be found.',
    'یہ انوائس نہیں ملی۔',
    'تعذر العثور على هذه الفاتورة.',
  );

  factory InvoiceException.invalidVatNumber() => const InvoiceException(
    'invoice_invalid_vat_number',
    'The VAT number must be 15 digits, starting and ending with 3.',
    'ٹیکس نمبر 15 ہندسوں کا ہونا چاہیے جو 3 سے شروع اور 3 پر ختم ہو۔',
    'يجب أن يتكون الرقم الضريبي من 15 رقمًا يبدأ وينتهي بالرقم 3.',
  );

  factory InvoiceException.emptyLines() => const InvoiceException(
    'invoice_empty_lines',
    'Add at least one line to the invoice.',
    'انوائس میں کم از کم ایک آئٹم شامل کریں۔',
    'أضف بندًا واحدًا على الأقل إلى الفاتورة.',
  );

  factory InvoiceException.alreadyIssued() => const InvoiceException(
    'invoice_already_issued',
    'This invoice is already issued and cannot be changed. Use a credit or debit note instead.',
    'یہ انوائس جاری ہو چکی ہے اور تبدیل نہیں ہو سکتی۔ اس کے بجائے کریڈٹ یا ڈیبٹ نوٹ استعمال کریں۔',
    'تم إصدار هذه الفاتورة ولا يمكن تعديلها. استخدم إشعار دائن أو مدين بدلًا من ذلك.',
  );

  factory InvoiceException.numberAllocationFailed() => const InvoiceException(
    'invoice_number_allocation_failed',
    "Couldn't allocate the next invoice number. Please try again.",
    'اگلا انوائس نمبر مختص نہیں ہو سکا۔ دوبارہ کوشش کریں۔',
    'تعذر تخصيص رقم الفاتورة التالي. حاول مرة أخرى.',
  );

  factory InvoiceException.exportFailed() => const InvoiceException(
    'invoice_export_failed',
    "Couldn't export the invoice. Please try again.",
    'انوائس ایکسپورٹ نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر تصدير الفاتورة. حاول مرة أخرى.',
  );
}

class ImportException extends AppException {
  const ImportException(
    super.code,
    super.messageEn,
    super.messageUr,
    super.messageAr,
  );

  factory ImportException.unreadableFile() => const ImportException(
    'import_unreadable_file',
    "This file couldn't be read. Use an .xlsx or .csv file.",
    'یہ فائل پڑھی نہیں جا سکی۔ .xlsx یا .csv فائل استعمال کریں۔',
    'تعذر قراءة هذا الملف. استخدم ملف .xlsx أو .csv.',
  );

  factory ImportException.noHeaderRow() => const ImportException(
    'import_no_header_row',
    'No header row was found in this sheet.',
    'اس شیٹ میں ہیڈر قطار نہیں ملی۔',
    'لم يتم العثور على صف عناوين في هذه الورقة.',
  );

  factory ImportException.mappingIncomplete() => const ImportException(
    'import_mapping_incomplete',
    'Map the invoice number and client name columns to continue.',
    'جاری رکھنے کے لیے انوائس نمبر اور کلائنٹ کے نام کے کالم منتخب کریں۔',
    'اربط عمودي رقم الفاتورة واسم العميل للمتابعة.',
  );

  factory ImportException.commitFailed() => const ImportException(
    'import_commit_failed',
    "The import couldn't be completed. Please try again.",
    'امپورٹ مکمل نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر إكمال الاستيراد. حاول مرة أخرى.',
  );

  factory ImportException.rollbackFailed() => const ImportException(
    'import_rollback_failed',
    "The import couldn't be rolled back. Please try again.",
    'امپورٹ واپس نہیں ہو سکی۔ دوبارہ کوشش کریں۔',
    'تعذر التراجع عن الاستيراد. حاول مرة أخرى.',
  );
}
