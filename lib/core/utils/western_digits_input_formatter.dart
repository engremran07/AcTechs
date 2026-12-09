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

    // Separators may be dropped (e.g. U+066C), so remap offsets by converting
    // the text before each offset with the same rules.
    int remap(int offset) {
      if (offset < 0) return offset;
      final clamped = offset.clamp(0, newValue.text.length);
      return NumeralNormalizer.normalizeForDisplay(
        newValue.text.substring(0, clamped),
      ).length;
    }

    return TextEditingValue(
      text: converted,
      selection: TextSelection(
        baseOffset: remap(newValue.selection.baseOffset),
        extentOffset: remap(newValue.selection.extentOffset),
      ),
    );
  }
}
