import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show PlatformException;
import 'package:url_launcher/url_launcher.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';

/// Opens WhatsApp chats (`wa.me`) and the dialer (`tel:`) for PK/SA numbers.
/// Failures throw a typed [AppException]; nothing is ignored silently.
class WhatsAppLauncher {
  WhatsAppLauncher._();

  /// `https://wa.me/<digits>` (+ `?text=` when [message] is not blank), or
  /// `null` when [e164] is not a valid PK/SA number.
  static Uri? buildWhatsAppUri(String e164, {String? message}) {
    final phone = PhoneNormalizer.normalize(e164);
    if (phone == null) return null;
    final digits = PhoneNormalizer.digitsOf(phone.e164);
    final text = message?.trim() ?? '';
    final query = text.isEmpty ? '' : '?text=${Uri.encodeComponent(text)}';
    return Uri.parse('https://wa.me/$digits$query');
  }

  /// `whatsapp://send?phone=<digits>` — both WhatsApp and WhatsApp Business
  /// register this scheme, so Android shows the app chooser when both are
  /// installed (a verified `wa.me` link would auto-resolve to one of them).
  static Uri? buildWhatsAppSchemeUri(String e164, {String? message}) {
    final phone = PhoneNormalizer.normalize(e164);
    if (phone == null) return null;
    final digits = PhoneNormalizer.digitsOf(phone.e164);
    final text = message?.trim() ?? '';
    return Uri.parse(
      'whatsapp://send?phone=$digits'
      '${text.isEmpty ? '' : '&text=${Uri.encodeComponent(text)}'}',
    );
  }

  /// `tel:+<digits>`, or `null` when [e164] is not a valid PK/SA number.
  static Uri? buildTelUri(String e164) {
    final phone = PhoneNormalizer.normalize(e164);
    if (phone == null) return null;
    return Uri(scheme: 'tel', path: phone.e164);
  }

  static Future<void> open(String e164, {String? message}) async {
    final schemeUri = buildWhatsAppSchemeUri(e164, message: message);
    final webUri = buildWhatsAppUri(e164, message: message);
    if (schemeUri == null || webUri == null) throw _invalidNumber();
    // Scheme first so the user can choose WhatsApp or WhatsApp Business;
    // fall back to wa.me when no app handles the scheme (e.g. web).
    try {
      if (await launchUri(schemeUri)) return;
    } on PlatformException {
      // Fall through to the wa.me fallback.
    }
    await _launch(webUri, _whatsAppUnavailable());
  }

  static Future<void> call(String e164) async {
    final uri = buildTelUri(e164);
    if (uri == null) throw _invalidNumber();
    await _launch(uri, _callUnavailable());
  }

  static Future<void> _launch(Uri uri, AppException failure) async {
    final bool launched;
    try {
      launched = await launchUri(uri);
    } on PlatformException {
      throw failure;
    }
    if (!launched) throw failure;
  }

  static Future<bool> _defaultLaunch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  /// Replaceable in tests so no platform channel is needed.
  @visibleForTesting
  static Future<bool> Function(Uri uri) launchUri = _defaultLaunch;

  @visibleForTesting
  static void resetLauncher() => launchUri = _defaultLaunch;

  static AppException _invalidNumber() => const NetworkException(
    'contact_invalid_number',
    'This phone number is not valid.',
    'یہ فون نمبر درست نہیں ہے۔',
    'رقم الهاتف هذا غير صالح.',
  );

  static AppException _whatsAppUnavailable() => const NetworkException(
    'whatsapp_unavailable',
    'WhatsApp is not available on this device.',
    'اس ڈیوائس پر واٹس ایپ دستیاب نہیں ہے۔',
    'واتساب غير متوفر على هذا الجهاز.',
  );

  static AppException _callUnavailable() => const NetworkException(
    'call_unavailable',
    "Couldn't start the call on this device.",
    'اس ڈیوائس پر کال شروع نہیں ہو سکی۔',
    'تعذر بدء المكالمة على هذا الجهاز.',
  );
}
