import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/base64_image_codec.dart';
import 'package:ac_techs/features/settings/presentation/branding_logo_preview.dart';
import 'package:ac_techs/features/settings/presentation/branding_logo_processor.dart';
import 'package:ac_techs/features/settings/presentation/branding_section.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

import '../../helpers/pump_app.dart';

Uint8List _pngBytes() {
  final image = img.Image(width: 4, height: 4);
  img.fill(image, color: img.ColorRgb8(10, 120, 200));
  return Uint8List.fromList(img.encodePng(image));
}

final _logoBase64 = Base64ImageCodec.encode(_pngBytes());

AppBrandingConfig _branding({String logoBase64 = ''}) => AppBrandingConfig(
  companyName: 'Polar AC',
  phoneNumber: '0501234567',
  logoBase64: logoBase64,
);

void main() {
  List<Override> overrides({
    required AppBrandingConfig config,
    required List<AppBrandingConfig> saved,
    Uint8List? pickedBytes,
    BrandingLogoProcess? processor,
    String defaultPhoneCountry = 'PK',
  }) {
    return [
      appBrandingProvider.overrideWith((ref) async => config),
      saveBrandingProvider.overrideWithValue((updated) async {
        saved.add(updated);
      }),
      defaultPhoneCountryProvider.overrideWith(
        (ref) async => defaultPhoneCountry,
      ),
      brandingLogoBytesPickerProvider.overrideWithValue(
        () async => pickedBytes,
      ),
      if (processor != null)
        brandingLogoProcessorProvider.overrideWithValue(processor),
    ];
  }

  Future<AppLocalizations> pumpSection(
    WidgetTester tester,
    List<Override> overrides,
  ) async {
    await pumpApp(
      tester,
      const Scaffold(body: SingleChildScrollView(child: BrandingSection())),
      overrides: overrides,
      surfaceSize: const Size(800, 1200),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(BrandingSection)))!;
  }

  Future<void> openEditDialog(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.edit_rounded));
    await tester.pumpAndSettle();
  }

  /// Lets success/error snackbar timers expire so no timers stay pending.
  Future<void> flushSnackbars(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('renders the existing logo in the branding card', (tester) async {
    await pumpSection(
      tester,
      overrides(
        config: _branding(logoBase64: _logoBase64),
        saved: [],
      ),
    );

    expect(
      find.descendant(
        of: find.byType(BrandingLogoPreview),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.storefront_rounded), findsNothing);
  });

  testWidgets('shows the placeholder icon when no logo is set', (tester) async {
    await pumpSection(tester, overrides(config: _branding(), saved: []));

    expect(find.byIcon(Icons.storefront_rounded), findsOneWidget);
  });

  testWidgets('upload flow saves branding with a non-empty logo', (
    tester,
  ) async {
    final saved = <AppBrandingConfig>[];
    final l = await pumpSection(
      tester,
      overrides(config: _branding(), saved: saved, pickedBytes: _pngBytes()),
    );

    await openEditDialog(tester);
    expect(find.text(l.uploadLogo), findsOneWidget);

    await tester.tap(find.text(l.uploadLogo));
    await tester.pumpAndSettle();

    // The processed logo now previews inside the dialog and the action
    // switches to replace.
    expect(find.text(l.replaceLogo), findsOneWidget);
    expect(find.text(l.removeLogo), findsOneWidget);

    await tester.tap(find.text(l.save));
    await tester.pumpAndSettle();

    expect(saved, hasLength(1));
    expect(saved.single.logoBase64, isNotEmpty);
    expect(saved.single.companyName, 'Polar AC');
    await flushSnackbars(tester);
  });

  testWidgets('remove clears the saved logo', (tester) async {
    final saved = <AppBrandingConfig>[];
    final l = await pumpSection(
      tester,
      overrides(
        config: _branding(logoBase64: _logoBase64),
        saved: saved,
      ),
    );

    await openEditDialog(tester);
    await tester.tap(find.text(l.removeLogo));
    await tester.pumpAndSettle();

    expect(find.text(l.uploadLogo), findsOneWidget);

    await tester.tap(find.text(l.save));
    await tester.pumpAndSettle();

    expect(saved, hasLength(1));
    expect(saved.single.logoBase64, isEmpty);
    await flushSnackbars(tester);
  });

  testWidgets('branding phone uses the owner default country', (tester) async {
    final saved = <AppBrandingConfig>[];
    final l = await pumpSection(
      tester,
      overrides(
        config: _branding().copyWith(phoneNumber: ''),
        saved: saved,
        defaultPhoneCountry: 'SA',
      ),
    );

    await openEditDialog(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, l.settingsBrandingPhoneLabel),
      '0551234567',
    );
    await tester.tap(find.text(l.save));
    await tester.pumpAndSettle();

    expect(saved.single.phoneNumber, '+966551234567');
    await flushSnackbars(tester);
  });

  testWidgets('oversize image shows the friendly error and saves nothing', (
    tester,
  ) async {
    final saved = <AppBrandingConfig>[];
    final l = await pumpSection(
      tester,
      overrides(
        config: _branding(),
        saved: saved,
        pickedBytes: _pngBytes(),
        processor: (_) => const BrandingLogoTooLarge(),
      ),
    );

    await openEditDialog(tester);
    await tester.tap(find.text(l.uploadLogo));
    await tester.pumpAndSettle();

    expect(find.text(l.settingsBrandingLogoTooLarge), findsOneWidget);
    // The logo stays empty, so the action is still upload.
    expect(find.text(l.uploadLogo), findsOneWidget);
    expect(saved, isEmpty);
    await flushSnackbars(tester);
  });
}
