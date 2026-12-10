import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/features/import/mapping/row_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the owner country default but preserves explicit prefixes', () {
    expect(
      ImportValueParsers.parsePhone(
        '0551234567',
        defaultCountry: PhoneNormalizer.saudiArabia,
      )?.e164,
      '+966551234567',
    );
    expect(
      ImportValueParsers.parsePhone(
        '+923001234567',
        defaultCountry: PhoneNormalizer.saudiArabia,
      )?.e164,
      '+923001234567',
    );
  });
}
