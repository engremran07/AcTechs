/// Universal numeral normalization for AC Techs.
///
/// Converts Eastern Arabic-Indic, Urdu/Persian (Extended Arabic-Indic) and
/// full-width digits to plain Western (ASCII) `0-9`, and normalizes Arabic
/// decimal/thousands separators. This guarantees every number displayed in the
/// app, exported to Excel/PDF, or read in from a spreadsheet uses normal
/// Western digits regardless of the source or the device locale.
///
/// Digit ranges handled:
/// - Arabic-Indic:            U+0660–U+0669 (٠١٢٣٤٥٦٧٨٩)
/// - Extended (Urdu/Persian): U+06F0–U+06F9 (۰۱۲۳۴۵۶۷۸۹)
/// - Full-width:              U+FF10–U+FF19 (０１２３４５６７８９)
///
/// Separators handled:
/// - Arabic decimal separator   U+066B (٫) → `.`
/// - Arabic thousands separator U+066C (٬) → removed
/// - Full-width full stop U+FF0E (．) → `.`, comma U+FF0C (，) → `,`,
///   hyphen-minus U+FF0D (－) → `-`
///
/// [tryParseDouble]/[tryParseInt] additionally treat the Arabic comma
/// U+060C (،) as a thousands separator and U+2212 (−) as a minus sign.
class NumeralNormalizer {
  NumeralNormalizer._();

  static const int _arabicIndicZero = 0x0660; // ٠
  static const int _arabicIndicNine = 0x0669; // ٩
  static const int _extendedZero = 0x06F0; // ۰
  static const int _extendedNine = 0x06F9; // ۹
  static const int _fullWidthZero = 0xFF10; // ０
  static const int _fullWidthNine = 0xFF19; // ９
  static const int _asciiZero = 0x30; // 0

  static const String _arabicDecimalSeparator = '\u066B'; // ٫
  static const String _arabicThousandsSeparator = '\u066C'; // ٬
  static const String _arabicComma = '\u060C'; // ،
  static const String _fullWidthPeriod = '\uFF0E'; // ．
  static const String _fullWidthComma = '\uFF0C'; // ，
  static const String _fullWidthMinus = '\uFF0D'; // －
  static const String _unicodeMinus = '\u2212'; // −

  /// Converts every Eastern/full-width digit in [input] to a Western digit.
  /// Non-digit characters are preserved. Returns `''` for null/empty input.
  static String toWesternDigits(String? input) {
    if (input == null || input.isEmpty) return '';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      buffer.writeCharCode(_mapRune(rune));
    }
    return buffer.toString();
  }

  /// Normalizes [input] for display: Western digits plus Western decimal/
  /// thousands separators. Arabic decimal `٫` becomes `.` and Arabic thousands
  /// `٬` is removed so the number is machine-parseable and visually normal.
  static String normalizeForDisplay(String? input) {
    if (input == null || input.isEmpty) return '';
    final digits = toWesternDigits(input);
    return digits
        .replaceAll(_arabicDecimalSeparator, '.')
        .replaceAll(_arabicThousandsSeparator, '')
        .replaceAll(_fullWidthPeriod, '.')
        .replaceAll(_fullWidthComma, ',')
        .replaceAll(_fullWidthMinus, '-');
  }

  /// Parses a possibly Eastern-numeral string into a [double].
  ///
  /// Handles Arabic/Urdu digits, Arabic decimal/thousands separators, Western
  /// thousands commas, surrounding currency text and bidi/zero-width marks.
  /// Returns null when no numeric value can be extracted (so callers can leave
  /// a cell blank instead of writing `0`).
  static double? tryParseDouble(String? input) {
    if (input == null) return null;
    final cleaned = _cleanNumeric(input);
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  /// Parses a possibly Eastern-numeral string into an [int].
  /// Returns null when no integer value can be extracted.
  static int? tryParseInt(String? input) {
    final value = tryParseDouble(input);
    if (value == null) return null;
    return value.truncate();
  }

  /// True when [input] contains at least one Eastern or full-width digit.
  static bool hasEasternDigits(String? input) {
    if (input == null || input.isEmpty) return false;
    for (final rune in input.runes) {
      if ((rune >= _arabicIndicZero && rune <= _arabicIndicNine) ||
          (rune >= _extendedZero && rune <= _extendedNine) ||
          (rune >= _fullWidthZero && rune <= _fullWidthNine)) {
        return true;
      }
    }
    return false;
  }

  // ── Internal helpers ──────────────────────────────────────────────────────

  static int _mapRune(int rune) {
    if (rune >= _arabicIndicZero && rune <= _arabicIndicNine) {
      return _asciiZero + (rune - _arabicIndicZero);
    }
    if (rune >= _extendedZero && rune <= _extendedNine) {
      return _asciiZero + (rune - _extendedZero);
    }
    if (rune >= _fullWidthZero && rune <= _fullWidthNine) {
      return _asciiZero + (rune - _fullWidthZero);
    }
    return rune;
  }

  /// Reduces [input] to a parseable numeric string: normalizes digits and
  /// separators, strips zero-width/bidi marks, currency and any character that
  /// is not a digit, sign, or decimal point. Collapses multiple decimal points
  /// to the first one.
  static String _cleanNumeric(String input) {
    var text = normalizeForDisplay(input);
    // Strip zero-width, BOM and bidi control marks.
    text = text.replaceAll(
      RegExp(
        '[\u200B\u200C\u200D\uFEFF\u200E\u200F\u202A-\u202E\u2066-\u2069]',
      ),
      '',
    );
    // Western and Arabic-comma thousands separators; Unicode minus → hyphen.
    text = text
        .replaceAll(',', '')
        .replaceAll(_arabicComma, '')
        .replaceAll(_unicodeMinus, '-');
    // Keep only digits, sign and decimal point.
    text = text.replaceAll(RegExp(r'[^0-9.\-+]'), '');
    // Collapse repeated decimal points to the first.
    final firstDot = text.indexOf('.');
    if (firstDot != -1) {
      final head = text.substring(0, firstDot + 1);
      final tail = text.substring(firstDot + 1).replaceAll('.', '');
      text = head + tail;
    }
    // A lone sign or dot is not a number.
    if (text == '-' || text == '+' || text == '.' || text.isEmpty) return '';
    return text;
  }
}
