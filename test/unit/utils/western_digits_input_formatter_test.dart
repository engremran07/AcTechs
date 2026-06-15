import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';

void main() {
  const formatter = WesternDigitsInputFormatter();

  TextEditingValue apply(String text) {
    return formatter.formatEditUpdate(
      const TextEditingValue(text: ''),
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
  }

  group('WesternDigitsInputFormatter', () {
    test('converts Arabic-Indic digits as typed', () {
      expect(apply('١٢٣').text, '123');
    });

    test('converts Urdu/Persian digits as typed', () {
      expect(apply('۴۵۶').text, '456');
    });

    test('normalizes Arabic decimal separator', () {
      expect(apply('١٢٫٥').text, '12.5');
    });

    test(
      'leaves Western input unchanged and keeps the same value instance',
      () {
        const original = TextEditingValue(
          text: '789',
          selection: TextSelection.collapsed(offset: 3),
        );
        final result = formatter.formatEditUpdate(
          const TextEditingValue(text: '78'),
          original,
        );
        expect(result, same(original));
      },
    );

    test('keeps caret within bounds after conversion', () {
      final result = apply('٩');
      expect(result.text, '9');
      expect(
        result.selection.baseOffset,
        lessThanOrEqualTo(result.text.length),
      );
    });
  });
}
