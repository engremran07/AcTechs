import 'package:ac_techs/core/models/app_exception.dart';

/// Saudi VAT registration number rules: 15 digits, first and last digit 3.
class VatNumberValidator {
  VatNumberValidator._();

  static final RegExp _shape = RegExp(r'^3\d{13}3$');

  /// Strips whitespace and dashes and maps Arabic-Indic, Extended
  /// Arabic-Indic (Urdu) and full-width digits to Western `0-9`.
  static String normalize(String raw) {
    final out = StringBuffer();
    for (final unit in raw.runes) {
      if (unit >= 0x0660 && unit <= 0x0669) {
        out.writeCharCode(0x30 + unit - 0x0660);
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        out.writeCharCode(0x30 + unit - 0x06F0);
      } else if (unit >= 0xFF10 && unit <= 0xFF19) {
        out.writeCharCode(0x30 + unit - 0xFF10);
      } else if (unit == 0x20 ||
          unit == 0x2D ||
          unit == 0xA0 ||
          unit == 0x200E ||
          unit == 0x200F ||
          unit == 0x09) {
        continue;
      } else {
        out.writeCharCode(unit);
      }
    }
    return out.toString();
  }

  /// True when [raw] normalizes to a well-formed VAT number.
  static bool isValid(String raw) => _shape.hasMatch(normalize(raw));

  /// Returns the normalized number or throws
  /// [InvoiceException.invalidVatNumber].
  static String requireValid(String raw) {
    final value = normalize(raw);
    if (!_shape.hasMatch(value)) throw InvoiceException.invalidVatNumber();
    return value;
  }
}
