import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/utils/month_palette.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MonthPalette', () {
    test('uses the default color for an empty month key', () {
      expect(MonthPalette.forMonthKey('  '), ArcticTheme.arcticBlue);
    });

    test('trims keys and returns a stable color', () {
      final color = MonthPalette.forMonthKey('2026-11');

      expect(MonthPalette.forMonthKey(' 2026-11 '), color);
      expect(MonthPalette.forMonthKey('2026-11'), color);
    });
  });
}
