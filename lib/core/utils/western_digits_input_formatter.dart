import 'package:flutter/services.dart';

import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// Converts Eastern Arabic-Indic, Urdu/Persian and full-width digits to Western
/// `0-9` as the user types, so numeric fields always store and display normal
/// numbers even when the device keyboard inserts localized numerals.
///
/// Place this BEFORE any restrictive formatter such as
/// `FilteringTextInputFormatter.digitsOnly` so Eastern digits are westernized
/// first and survive the filter instead of being stripped.
class WesternDigitsInputFormatter extends TextInputFormatter {
  const WesternDigitsInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final converted = NumeralNormalizer.normalizeForDisplay(newValue.text);
    if (converted == newValue.text) return newValue;

    // The conversion is a 1:1 codepoint swap for digits, so selection offsets
    // remain valid against the new (same-length or shorter) string.
    final selectionIndex = newValue.selection.baseOffset.clamp(
      0,
      converted.length,
    );
    return TextEditingValue(
      text: converted,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }
}
