import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';

void main() {
  group('AppFormatters.date()', () {
    test('formats a date as dd/MM/yyyy', () {
      final dt = DateTime(2024, 3, 5);
      expect(AppFormatters.date(dt), '05/03/2024');
    });

    test('pads single-digit day and month with leading zero', () {
      final dt = DateTime(2023, 1, 9);
      expect(AppFormatters.date(dt), '09/01/2023');
    });

    test('returns empty string for null date', () {
      expect(AppFormatters.date(null), '');
    });

    test('formats the last day of the year correctly', () {
      final dt = DateTime(2025, 12, 31);
      expect(AppFormatters.date(dt), '31/12/2025');
    });

    test('formats February 28th correctly', () {
      final dt = DateTime(2024, 2, 28);
      expect(AppFormatters.date(dt), '28/02/2024');
    });
  });

  group('AppFormatters.dateTime()', () {
    test('formats date and time as dd/MM/yyyy  HH:mm', () {
      final dt = DateTime(2025, 6, 15, 9, 5);
      expect(AppFormatters.dateTime(dt), '15/06/2025  09:05');
    });

    test('pads single-digit hour and minute', () {
      final dt = DateTime(2025, 1, 1, 3, 7);
      expect(AppFormatters.dateTime(dt), '01/01/2025  03:07');
    });

    test('returns empty string for null', () {
      expect(AppFormatters.dateTime(null), '');
    });

    test('midnight formats as 00:00', () {
      final dt = DateTime(2025, 3, 31, 0, 0);
      expect(AppFormatters.dateTime(dt), '31/03/2025  00:00');
    });

    test('end of day formats as 23:59', () {
      final dt = DateTime(2025, 3, 31, 23, 59);
      expect(AppFormatters.dateTime(dt), '31/03/2025  23:59');
    });
  });

  group('AppFormatters.currency()', () {
    test('formats zero as SAR 0', () {
      expect(AppFormatters.currency(0), 'SAR 0');
    });

    test('formats a whole number without decimals', () {
      expect(AppFormatters.currency(1500), 'SAR 1500');
    });

    test('formats a decimal amount without decimals', () {
      expect(AppFormatters.currency(99.9), 'SAR 100');
    });

    test('formats a fractional amount by truncating to integer', () {
      expect(AppFormatters.currency(49.4), 'SAR 49');
    });

    test('has SAR prefix', () {
      final result = AppFormatters.currency(250);
      expect(result, startsWith('SAR '));
    });
  });

  group('AppFormatters.units()', () {
    test('returns "1 unit" for count 1', () {
      expect(AppFormatters.units(1), '1 unit');
    });

    test('returns "2 units" for count 2', () {
      expect(AppFormatters.units(2), '2 units');
    });

    test('returns "0 units" for count 0', () {
      expect(AppFormatters.units(0), '0 units');
    });

    test('returns "10 units" for count 10', () {
      expect(AppFormatters.units(10), '10 units');
    });

    test('singular form only for count 1', () {
      for (final count in [0, 2, 5, 100]) {
        expect(AppFormatters.units(count), endsWith('units'));
      }
      expect(AppFormatters.units(1), endsWith('unit'));
      expect(AppFormatters.units(1), isNot(endsWith('units')));
    });
  });

  group('AppFormatters.shortName()', () {
    test('returns full name when shorter than default max', () {
      expect(AppFormatters.shortName('Ali'), 'Ali');
    });

    test('returns full name when equal to default max', () {
      expect(AppFormatters.shortName('12345678'), '12345678');
    });

    test('truncates name longer than default max and appends ".."', () {
      expect(AppFormatters.shortName('123456789'), '12345678..');
    });

    test('uses custom max length', () {
      expect(AppFormatters.shortName('Hello World', 5), 'Hello..');
    });

    test('returns empty string for empty input', () {
      expect(AppFormatters.shortName(''), '');
    });

    test('appended ".." has exactly 2 dots', () {
      final result = AppFormatters.shortName('VeryLongNameHere');
      expect(result, endsWith('..'));
    });
  });

  group('AppFormatters.safeText()', () {
    test('handles null, trims whitespace, and flattens newlines', () {
      expect(AppFormatters.safeText(null), '');
      expect(AppFormatters.safeText('  first\nsecond  '), 'first second');
    });

    test('normalizes Eastern numerals to Western digits', () {
      expect(AppFormatters.safeText('فاتورة ١٢٣'), 'فاتورة 123');
    });
  });

  group('AppFormatters.isCustomerCashPaid()', () {
    test('recognizes cash and customer-paid notes case-insensitively', () {
      expect(AppFormatters.isCustomerCashPaid('Paid by customer'), isTrue);
      expect(AppFormatters.isCustomerCashPaid('CUSTOMER PAID'), isTrue);
      expect(AppFormatters.isCustomerCashPaid('Cash received'), isTrue);
    });

    test('rejects empty and unrelated notes', () {
      expect(AppFormatters.isCustomerCashPaid(null), isFalse);
      expect(AppFormatters.isCustomerCashPaid('  '), isFalse);
      expect(AppFormatters.isCustomerCashPaid('Invoice pending'), isFalse);
    });
  });

  test('returns a stable month color', () {
    expect(
      AppFormatters.monthColor('2026-11'),
      AppFormatters.monthColor(' 2026-11 '),
    );
  });

  group('AppFormatters date boundaries', () {
    final date = DateTime(2026, 11, 11, 14, 30);

    test('calculates start and end of day', () {
      expect(AppFormatters.startOfDay(date), DateTime(2026, 11, 11));
      expect(
        AppFormatters.endOfDay(date),
        DateTime(2026, 11, 11, 23, 59, 59, 999),
      );
    });

    test('calculates start and end of month including month transitions', () {
      expect(AppFormatters.startOfMonth(date), DateTime(2026, 11));
      expect(
        AppFormatters.endOfMonth(date),
        DateTime(2026, 11, 30, 23, 59, 59, 999),
      );
    });
  });

  test('slugifies filenames and strips leading or trailing separators', () {
    expect(
      AppFormatters.slugify('  Ahmed Shah / INV-001  '),
      'ahmed-shah-inv-001',
    );
    expect(AppFormatters.slugify('---'), '');
  });

  test(
    'formats month name and month-year tokens for all supported locales',
    () {
      final month = DateTime(2026, 11);

      expect(AppFormatters.monthNameToken(month), 'november');
      expect(AppFormatters.monthToken(month), 'november-2026');
      expect(AppFormatters.monthLabelForLocale('en', month), 'November 2026');
      expect(AppFormatters.monthLabelForLocale('ur', month), 'نومبر 2026');
      expect(AppFormatters.monthLabelForLocale('ar', month), 'نوفمبر 2026');
      expect(AppFormatters.monthLabelForLocale('fr', month), 'November 2026');
    },
  );
}
