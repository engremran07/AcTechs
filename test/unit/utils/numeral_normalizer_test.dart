import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';

void main() {
  group('NumeralNormalizer.toWesternDigits()', () {
    test('converts Arabic-Indic digits', () {
      expect(NumeralNormalizer.toWesternDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    });

    test('converts Extended (Urdu/Persian) digits', () {
      expect(NumeralNormalizer.toWesternDigits('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
    });

    test('converts full-width digits', () {
      expect(NumeralNormalizer.toWesternDigits('１２３４５'), '12345');
    });

    test('preserves surrounding non-digit text', () {
      expect(NumeralNormalizer.toWesternDigits('INV-١٢٣'), 'INV-123');
    });

    test('leaves Western digits unchanged', () {
      expect(NumeralNormalizer.toWesternDigits('2024'), '2024');
    });

    test('returns empty string for null', () {
      expect(NumeralNormalizer.toWesternDigits(null), '');
    });
  });

  group('NumeralNormalizer.normalizeForDisplay()', () {
    test('replaces Arabic decimal separator with dot', () {
      expect(NumeralNormalizer.normalizeForDisplay('١٢٫٥'), '12.5');
    });

    test('removes Arabic thousands separator', () {
      expect(NumeralNormalizer.normalizeForDisplay('١٬٢٣٤'), '1234');
    });

    test('handles mixed Western and Eastern digits', () {
      expect(NumeralNormalizer.normalizeForDisplay('12٣4'), '1234');
    });
  });

  group('NumeralNormalizer.tryParseDouble()', () {
    test('parses Arabic-Indic decimal', () {
      expect(NumeralNormalizer.tryParseDouble('١٢٫٥'), 12.5);
    });

    test('parses Urdu integer with thousands separator', () {
      expect(NumeralNormalizer.tryParseDouble('۱٬۰۰۰'), 1000);
    });

    test('strips currency text and Western commas', () {
      expect(NumeralNormalizer.tryParseDouble('SAR 1,250.00'), 1250.0);
    });

    test('returns null for empty / non-numeric input', () {
      expect(NumeralNormalizer.tryParseDouble(''), isNull);
      expect(NumeralNormalizer.tryParseDouble('abc'), isNull);
      expect(NumeralNormalizer.tryParseDouble(null), isNull);
      expect(NumeralNormalizer.tryParseDouble('-'), isNull);
    });

    test('collapses repeated decimal points', () {
      expect(NumeralNormalizer.tryParseDouble('12.5.6'), 12.56);
    });
  });

  group('NumeralNormalizer.tryParseInt()', () {
    test('parses Arabic-Indic integer', () {
      expect(NumeralNormalizer.tryParseInt('٤٢'), 42);
    });

    test('truncates decimals', () {
      expect(NumeralNormalizer.tryParseInt('١٢٫٩'), 12);
    });

    test('returns null for non-numeric input', () {
      expect(NumeralNormalizer.tryParseInt('--'), isNull);
    });
  });

  group('NumeralNormalizer.hasEasternDigits()', () {
    test('detects Arabic-Indic digits', () {
      expect(NumeralNormalizer.hasEasternDigits('قيمة ١٢'), isTrue);
    });

    test('detects Extended digits', () {
      expect(NumeralNormalizer.hasEasternDigits('۵'), isTrue);
    });

    test('returns false for pure Western digits', () {
      expect(NumeralNormalizer.hasEasternDigits('2024'), isFalse);
    });

    test('returns false for null/empty', () {
      expect(NumeralNormalizer.hasEasternDigits(null), isFalse);
      expect(NumeralNormalizer.hasEasternDigits(''), isFalse);
    });
  });
}
