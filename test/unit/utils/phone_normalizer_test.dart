import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';

void main() {
  group('PhoneNormalizer.normalize', () {
    final valid = <String, String>{
      '03001234567': '+923001234567',
      '0300 123 4567': '+923001234567',
      '0300-1234567': '+923001234567',
      '3001234567': '+923001234567',
      '+923001234567': '+923001234567',
      '+92 300 1234567': '+923001234567',
      '+92 0300 1234567': '+923001234567',
      '00923001234567': '+923001234567',
      '923001234567': '+923001234567',
      '(0300) 123-4567': '+923001234567',
      '0501234567': '+966501234567',
      '501234567': '+966501234567',
      '+966501234567': '+966501234567',
      '+966 50 123 4567': '+966501234567',
      '00966501234567': '+966501234567',
      '966501234567': '+966501234567',
      '٠٣٠٠١٢٣٤٥٦٧': '+923001234567',
      '۰۵۰۱۲۳۴۵۶۷': '+966501234567',
      '+٩٦٦٥٠١٢٣٤٥٦٧': '+966501234567',
      '\u200E+92 300 1234567': '+923001234567',
    };

    valid.forEach((input, expected) {
      test('accepts "$input"', () {
        expect(PhoneNormalizer.normalize(input)?.e164, expected);
      });
    });

    test('infers country regardless of the default', () {
      expect(PhoneNormalizer.normalize('0501234567')?.country, 'SA');
      expect(PhoneNormalizer.normalize('03001234567')?.country, 'PK');
      expect(
        PhoneNormalizer.normalize('03001234567', defaultCountry: 'SA')?.e164,
        '+923001234567',
      );
      expect(
        PhoneNormalizer.normalize('0501234567', defaultCountry: 'SA')?.e164,
        '+966501234567',
      );
    });

    test('never marks the result primary', () {
      expect(PhoneNormalizer.normalize('03001234567')!.isPrimary, isFalse);
    });

    for (final bad in [
      '',
      '   ',
      'abc',
      '0300123456', // PK too short
      '030012345678', // PK too long
      '02001234567', // PK not starting with 3
      '050123456', // SA too short
      '05012345678', // SA too long
      '0401234567', // SA not starting with 5
      '+92',
      '0300123456a',
      '+92+923001234567',
      '+999123456789', // unassigned dial code
    ]) {
      test('rejects "$bad"', () {
        expect(PhoneNormalizer.normalize(bad), isNull);
        expect(PhoneNormalizer.isValid(bad), isFalse);
      });
    }

    // The app is used globally: any country resolvable from its dial code is
    // accepted with generic E.164 validation; PK/SA keep strict shapes.
    for (final (raw, e164, country) in [
      ('+971501234567', '+971501234567', 'AE'),
      ('+14155550123', '+14155550123', 'US'),
      ('+447911123456', '+447911123456', 'GB'),
      ('00971501234567', '+971501234567', 'AE'),
    ]) {
      test('accepts the international number "$raw" as $country', () {
        final phone = PhoneNormalizer.normalize(raw)!;
        expect(phone.e164, e164);
        expect(phone.country, country);
      });
    }

    test('national input for a generic country uses its dial code', () {
      final phone = PhoneNormalizer.normalize(
        '0501234567',
        defaultCountry: 'AE',
      )!;
      expect(phone.e164, '+971501234567');
      expect(phone.country, 'AE');
    });
  });

  group('PhoneNormalizer.normalizeForCountry', () {
    test('local numbers must match the selected country', () {
      expect(
        PhoneNormalizer.normalizeForCountry('0300 1234567', 'PK'),
        isNotNull,
      );
      expect(PhoneNormalizer.normalizeForCountry('0501234567', 'PK'), isNull);
      expect(PhoneNormalizer.normalizeForCountry('0300 1234567', 'SA'), isNull);
    });

    test('an international prefix overrides the selected country', () {
      expect(
        PhoneNormalizer.normalizeForCountry('+966501234567', 'PK')?.country,
        'SA',
      );
      expect(
        PhoneNormalizer.normalizeForCountry('00923001234567', 'SA')?.country,
        'PK',
      );
    });
  });

  group('PhoneNormalizer.format / digitsOf', () {
    test('pretty-prints with Western digits', () {
      expect(
        PhoneNormalizer.format(
          const TechnicianPhone(e164: '+923001234567', country: 'PK'),
        ),
        '+92 300 1234567',
      );
      expect(
        PhoneNormalizer.format(
          const TechnicianPhone(e164: '+966501234567', country: 'SA'),
        ),
        '+966 50 123 4567',
      );
      expect(
        PhoneNormalizer.format(
          const TechnicianPhone(e164: '+٩٦٦٥٠١٢٣٤٥٦٧', country: 'SA'),
        ),
        '+966 50 123 4567',
      );
    });

    test('returns invalid input unchanged', () {
      expect(
        PhoneNormalizer.format(const TechnicianPhone(e164: '12345')),
        '12345',
      );
    });

    test('digitsOf strips the plus', () {
      expect(PhoneNormalizer.digitsOf('+923001234567'), '923001234567');
    });
  });
}
