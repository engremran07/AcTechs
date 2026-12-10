// PhoneInputField behaviour: PK default, normalized TechnicianPhone output,
// Western digit conversion, country switching, and required validation.
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/widgets/phone_input_field.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget host({
    TechnicianPhone? initialValue,
    ValueChanged<TechnicianPhone?>? onChanged,
    String defaultCountry = PhoneNormalizer.pakistan,
    bool optional = true,
    GlobalKey<FormState>? formKey,
  }) {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ur'), Locale('ar')],
      home: Scaffold(
        body: Form(
          key: formKey,
          child: PhoneInputField(
            initialValue: initialValue,
            onChanged: onChanged,
            defaultCountry: defaultCountry,
            optional: optional,
          ),
        ),
      ),
    );
  }

  testWidgets('defaults to Pakistan and emits a normalized phone', (
    tester,
  ) async {
    TechnicianPhone? changed;
    await tester.pumpWidget(host(onChanged: (value) => changed = value));

    expect(find.text('+92'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '0300 1234567');

    expect(changed, isNotNull);
    expect(changed!.e164, '+923001234567');
    expect(changed!.country, PhoneNormalizer.pakistan);
  });

  testWidgets('converts Eastern digits as typed', (tester) async {
    TechnicianPhone? changed;
    await tester.pumpWidget(
      host(
        onChanged: (value) => changed = value,
        defaultCountry: PhoneNormalizer.saudiArabia,
      ),
    );

    expect(find.text('+966'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '٠٥٥١٢٣٤٥٦٧');

    expect(find.text('0551234567'), findsOneWidget);
    expect(changed, isNotNull);
    expect(changed!.e164, '+966551234567');
  });

  testWidgets('pasting a +966 number switches the country selector', (
    tester,
  ) async {
    TechnicianPhone? changed;
    await tester.pumpWidget(host(onChanged: (value) => changed = value));

    await tester.enterText(find.byType(TextFormField), '+966551234567');
    await tester.pump();

    expect(changed!.country, PhoneNormalizer.saudiArabia);
    expect(find.text('+966'), findsOneWidget);
  });

  testWidgets('applies a loaded default while the field is still empty', (
    tester,
  ) async {
    var defaultCountry = PhoneNormalizer.pakistan;
    late StateSetter update;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Scaffold(
              body: PhoneInputField(defaultCountry: defaultCountry),
            );
          },
        ),
      ),
    );

    expect(find.text('+92'), findsOneWidget);
    update(() => defaultCountry = PhoneNormalizer.saudiArabia);
    await tester.pump();

    expect(find.text('+966'), findsOneWidget);
  });

  testWidgets('initial value selects its country and strips the dial code', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        initialValue: const TechnicianPhone(
          e164: '+923007654321',
          country: 'PK',
        ),
      ),
    );

    expect(find.text('+92'), findsOneWidget);
    expect(find.text('3007654321'), findsOneWidget);
  });

  testWidgets('country picker sheet switches the dial code', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(host());

    await tester.tap(find.text('+92'));
    await tester.pumpAndSettle();

    // Search narrows the global list; picking a country applies its code.
    await tester.enterText(find.byType(TextField).last, 'saudi');
    await tester.pumpAndSettle();
    expect(find.text('Saudi Arabia'), findsOneWidget);
    expect(find.text('Pakistan'), findsNothing);

    await tester.tap(find.text('Saudi Arabia'));
    await tester.pumpAndSettle();
    expect(find.text('+966'), findsOneWidget);

    // The global list is searchable for any country, e.g. the United States.
    await tester.tap(find.text('+966'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'united states');
    await tester.pumpAndSettle();
    await tester.tap(find.text('United States'));
    await tester.pumpAndSettle();
    expect(find.text('+1'), findsOneWidget);
  });

  testWidgets('required field rejects empty and invalid numbers', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(host(optional: false, formKey: formKey));

    expect(formKey.currentState!.validate(), isFalse);

    await tester.enterText(find.byType(TextFormField), '123');
    expect(formKey.currentState!.validate(), isFalse);

    await tester.enterText(find.byType(TextFormField), '03001234567');
    expect(formKey.currentState!.validate(), isTrue);
  });
}
