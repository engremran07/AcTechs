import 'package:ac_techs/core/models/country_dial_code.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// Normalizes phone numbers of any country to E.164.
///
/// Pakistan and Saudi Arabia keep strict mobile validation (the business's
/// home markets): PK mobile = `+923XXXXXXXXX`, SA mobile = `+9665XXXXXXXX`,
/// with one trunk zero tolerated. Every other country accepts any plausible
/// E.164 national number (4–12 national digits, 7–15 total). International
/// input (`+`/`00`) resolves its country from the dial code; national input
/// belongs to the selected country.
class PhoneNormalizer {
  PhoneNormalizer._();

  static const String pakistan = 'PK';
  static const String saudiArabia = 'SA';

  /// Every selectable country (ISO 3166-1 alpha-2), from the shared dataset.
  static final List<String> countries = List.unmodifiable([
    for (final country in CountryDialCode.all) country.isoCode,
  ]);

  /// ISO code → dial prefix for every supported country.
  static final Map<String, String> dialCodes = Map.unmodifiable({
    for (final country in CountryDialCode.all)
      country.isoCode: country.dialCode,
  });

  /// Dial codes longest-first so `+1…` never shadows `+12…`-style prefixes.
  static final List<CountryDialCode> _byDialLength = [...CountryDialCode.all]
    ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));

  /// Canonical country for dial codes shared by several territories.
  static const Map<String, String> _sharedDialPreference = {
    '1': 'US',
    '7': 'RU',
    '44': 'GB',
    '61': 'AU',
    '33': 'FR',
    '39': 'IT',
    '47': 'NO',
    '358': 'FI',
    '212': 'MA',
    '262': 'RE',
    '590': 'GP',
    '596': 'MQ',
  };

  static final RegExp _separators = RegExp(
    '[\\s\\-().\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]',
  );
  static final RegExp _shape = RegExp(r'^\+?\d+$');
  static final RegExp _pkNational = RegExp(r'^3\d{9}$');
  static final RegExp _saNational = RegExp(r'^5\d{8}$');

  /// Returns the normalized phone, or `null` when [raw] is not valid.
  /// The result is never marked primary.
  static TechnicianPhone? normalize(
    String raw, {
    String defaultCountry = pakistan,
  }) {
    final cleaned = NumeralNormalizer.toWesternDigits(
      raw,
    ).replaceAll(_separators, '');
    if (cleaned.isEmpty || !_shape.hasMatch(cleaned)) return null;

    var digits = cleaned.startsWith('+') ? cleaned.substring(1) : cleaned;
    var international = cleaned.startsWith('+');
    if (!international && digits.startsWith('00')) {
      digits = digits.substring(2);
      international = true;
    }

    if (international) return _fromInternational(digits);

    // National input: the selected country first, then the unambiguous PK/SA
    // mobile shapes (so pasting a PK number into an SA field still works).
    final tried = <String>{};
    for (final country in [defaultCountry, pakistan, saudiArabia]) {
      if (!tried.add(country)) continue;
      final dial = dialCodes[country];
      if (dial == null) continue;
      final phone = _fromNational(digits, country, dial);
      if (phone != null) return phone;
    }
    return null;
  }

  /// Like [normalize], but a number typed without an international prefix
  /// must belong to [country] (used by the phone field's country selector).
  static TechnicianPhone? normalizeForCountry(String raw, String country) {
    final phone = normalize(raw, defaultCountry: country);
    if (phone == null) return null;
    if (phone.country == country || hasInternationalPrefix(raw)) return phone;
    return null;
  }

  /// True when [raw] starts with `+` or `00` (after western-digit conversion).
  static bool hasInternationalPrefix(String raw) {
    final cleaned = NumeralNormalizer.toWesternDigits(
      raw,
    ).replaceAll(_separators, '');
    return cleaned.startsWith('+') || cleaned.startsWith('00');
  }

  static bool isValid(String raw, {String defaultCountry = pakistan}) =>
      normalize(raw, defaultCountry: defaultCountry) != null;

  /// E.164 without the leading `+` (the form `wa.me` expects).
  static String digitsOf(String e164) =>
      NumeralNormalizer.toWesternDigits(e164).replaceAll(RegExp(r'\D'), '');

  /// Pretty-prints [phone] with Western digits, e.g. `+92 300 1234567`,
  /// `+966 50 123 4567`, or `+<dial> <national>` for other countries. Falls
  /// back to the stored text when the number cannot be parsed.
  static String format(TechnicianPhone phone) {
    final parsed = normalize(phone.e164, defaultCountry: phone.country);
    if (parsed == null) return NumeralNormalizer.toWesternDigits(phone.e164);
    final dial = dialCodes[parsed.country]!;
    final national = parsed.e164.substring(dial.length + 1);
    return switch (parsed.country) {
      pakistan => '+92 ${national.substring(0, 3)} ${national.substring(3)}',
      saudiArabia =>
        '+966 ${national.substring(0, 2)} ${national.substring(2, 5)} '
            '${national.substring(5)}',
      _ => '+$dial $national',
    };
  }

  static TechnicianPhone? _fromInternational(String digits) {
    for (final country in _byDialLength) {
      if (!digits.startsWith(country.dialCode)) continue;
      final preferred = _sharedDialPreference[country.dialCode];
      final iso = preferred != null && dialCodes.containsKey(preferred)
          ? preferred
          : country.isoCode;
      final phone = _fromNational(
        digits.substring(country.dialCode.length),
        iso,
        country.dialCode,
      );
      if (phone != null) return phone;
    }
    return null;
  }

  /// Builds a phone for [country] from national [digits] (one trunk zero is
  /// tolerated), or `null` when the national number is not valid there.
  static TechnicianPhone? _fromNational(
    String digits,
    String country,
    String dial,
  ) {
    var national = digits;
    // Tolerate a redundant dial prefix typed without `+` (e.g. `92300…`).
    if (national.startsWith(dial) &&
        _isValidNational(country, dial, national.substring(dial.length))) {
      national = national.substring(dial.length);
    }
    if (national.startsWith('0')) national = national.substring(1);
    if (!_isValidNational(country, dial, national)) return null;
    return TechnicianPhone(e164: '+$dial$national', country: country);
  }

  static bool _isValidNational(String country, String dial, String national) {
    return switch (country) {
      pakistan => _pkNational.hasMatch(national),
      saudiArabia => _saNational.hasMatch(national),
      // Generic E.164: 4–12 national digits, 7–15 digits in total, and no
      // leading zero after the dial code.
      _ =>
        national.length >= 4 &&
            national.length <= 12 &&
            !national.startsWith('0') &&
            (dial.length + national.length) >= 7 &&
            (dial.length + national.length) <= 15,
    };
  }
}
