import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/providers/theme_provider.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/app_fonts.dart';

void main() {
  const modes = AppThemeMode.values;
  const locales = ['en', 'ur', 'ar'];

  group('ArcticTheme mode and locale selection', () {
    test(
      'selects each explicit mode and both automatic system brightnesses',
      () {
        for (final locale in locales) {
          expect(
            ArcticTheme.themeForMode(AppThemeMode.dark, locale).brightness,
            Brightness.dark,
          );
          expect(
            ArcticTheme.themeForMode(AppThemeMode.light, locale).brightness,
            Brightness.light,
          );
          expect(
            ArcticTheme.themeForMode(
              AppThemeMode.highContrast,
              locale,
            ).brightness,
            Brightness.dark,
          );
          expect(
            ArcticTheme.themeForMode(
              AppThemeMode.auto,
              locale,
              systemBrightness: Brightness.light,
            ).brightness,
            Brightness.light,
          );
          expect(
            ArcticTheme.themeForMode(
              AppThemeMode.auto,
              locale,
              systemBrightness: Brightness.dark,
            ).brightness,
            Brightness.dark,
          );
        }

        expect(ArcticTheme.darkTheme.brightness, Brightness.dark);
      },
    );

    test('builds accessible Material 3 themes with locale-specific fonts', () {
      for (final mode in modes) {
        for (final locale in locales) {
          final theme = ArcticTheme.themeForMode(mode, locale);
          final expectedFont = switch (locale) {
            'ur' => AppFonts.urduFamily,
            'ar' => AppFonts.arabicFamily,
            _ => AppFonts.dmSansFamily,
          };

          expect(theme.useMaterial3, isTrue);
          expect(theme.textTheme.bodyMedium?.fontFamily, expectedFont);
          expect(theme.appBarTheme.titleTextStyle?.fontFamily, switch (locale) {
            'ur' => AppFonts.urduFamily,
            'ar' => AppFonts.arabicFamily,
            _ => AppFonts.syneFamily,
          });
        }
      }
    });
  });

  group('ArcticTheme semantic colors', () {
    test('maps status and surface colors for every theme mode', () {
      const expectedColors = <AppThemeMode, List<Color>>{
        AppThemeMode.auto: [
          ArcticTheme.arcticCard,
          ArcticTheme.arcticDarkBg,
          ArcticTheme.arcticBlue,
          ArcticTheme.arcticSuccess,
          ArcticTheme.arcticError,
          ArcticTheme.arcticWarning,
          ArcticTheme.arcticPending,
          ArcticTheme.arcticTextPrimary,
          ArcticTheme.arcticTextSecondary,
        ],
        AppThemeMode.dark: [
          ArcticTheme.arcticCard,
          ArcticTheme.arcticDarkBg,
          ArcticTheme.arcticBlue,
          ArcticTheme.arcticSuccess,
          ArcticTheme.arcticError,
          ArcticTheme.arcticWarning,
          ArcticTheme.arcticPending,
          ArcticTheme.arcticTextPrimary,
          ArcticTheme.arcticTextSecondary,
        ],
        AppThemeMode.light: [
          ArcticTheme.lightCard,
          ArcticTheme.lightBg,
          ArcticTheme.lightBlue,
          ArcticTheme.lightSuccess,
          ArcticTheme.lightError,
          ArcticTheme.lightWarning,
          ArcticTheme.lightPending,
          ArcticTheme.lightTextPrimary,
          ArcticTheme.lightTextSecondary,
        ],
        AppThemeMode.highContrast: [
          ArcticTheme.hcCard,
          ArcticTheme.hcBg,
          ArcticTheme.hcBlue,
          ArcticTheme.hcSuccess,
          ArcticTheme.hcError,
          ArcticTheme.hcWarning,
          ArcticTheme.hcPending,
          ArcticTheme.hcTextPrimary,
          ArcticTheme.hcTextSecondary,
        ],
      };

      for (final mode in modes) {
        final expected = expectedColors[mode]!;
        expect(ArcticTheme.cardColor(mode), expected[0]);
        expect(ArcticTheme.bgColor(mode), expected[1]);
        expect(ArcticTheme.primaryColor(mode), expected[2]);
        expect(ArcticTheme.successColor(mode), expected[3]);
        expect(ArcticTheme.errorColor(mode), expected[4]);
        expect(ArcticTheme.warningColor(mode), expected[5]);
        expect(ArcticTheme.pendingColor(mode), expected[6]);
        expect(ArcticTheme.textPrimary(mode), expected[7]);
        expect(ArcticTheme.textSecondary(mode), expected[8]);
      }
    });
  });

  group('ArcticTheme widget state colors', () {
    test('resolves selected and unselected component states consistently', () {
      for (final mode in modes) {
        final theme = ArcticTheme.themeForMode(mode, 'en');
        final primary = ArcticTheme.primaryColor(mode);
        final secondary = ArcticTheme.textSecondary(mode);
        final contrastMode = mode == AppThemeMode.highContrast;
        final expectedTrackColor = mode == AppThemeMode.light
            ? ArcticTheme.lightDivider
            : mode == AppThemeMode.highContrast
            ? ArcticTheme.hcSurface
            : ArcticTheme.arcticDivider;
        final selectedTrack = primary.withValues(
          alpha: contrastMode ? 0.5 : 0.3,
        );
        final selectedDateForeground = mode == AppThemeMode.light
            ? Colors.white
            : ArcticTheme.bgColor(mode);
        final selected = {WidgetState.selected};
        const unselected = <WidgetState>{};

        expect(theme.switchTheme.thumbColor!.resolve(selected), primary);
        expect(theme.switchTheme.thumbColor!.resolve(unselected), secondary);
        expect(theme.switchTheme.trackColor!.resolve(selected), selectedTrack);
        expect(
          theme.switchTheme.trackColor!.resolve(unselected),
          expectedTrackColor,
        );
        expect(theme.checkboxTheme.fillColor!.resolve(selected), primary);
        expect(
          theme.checkboxTheme.fillColor!.resolve(unselected),
          Colors.transparent,
        );
        expect(
          theme.datePickerTheme.dayForegroundColor!.resolve(selected),
          selectedDateForeground,
        );
        expect(
          theme.datePickerTheme.dayForegroundColor!.resolve(unselected),
          ArcticTheme.textPrimary(mode),
        );
        expect(
          theme.datePickerTheme.dayBackgroundColor!.resolve(selected),
          primary,
        );
        expect(
          theme.datePickerTheme.dayBackgroundColor!.resolve(unselected),
          Colors.transparent,
        );
        expect(
          theme.navigationBarTheme.iconTheme!.resolve(selected)?.color,
          primary,
        );
        expect(
          theme.navigationBarTheme.iconTheme!.resolve(unselected)?.color,
          secondary,
        );
        expect(
          theme.navigationBarTheme.labelTextStyle!.resolve(selected)?.color,
          primary,
        );
        expect(
          theme.navigationBarTheme.labelTextStyle!.resolve(unselected)?.color,
          secondary,
        );
      }
    });
  });

  group('AppFonts', () {
    test('uses the PDF-compatible font for Arabic-script locales', () {
      expect(AppFonts.pdfFontAsset('ur'), 'assets/fonts/NotoNaskhArabic.ttf');
      expect(AppFonts.pdfFontAsset('ar'), 'assets/fonts/NotoNaskhArabic.ttf');
      expect(AppFonts.pdfFontAsset('en'), isNull);
    });
  });
}
