import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/widgets/whats_new_dialog.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart';

const _delegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const _locales = [Locale('en'), Locale('ur'), Locale('ar')];

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

// The trigger is an OutlinedButton so find.byType(FilledButton) matches only
// the dialog's Continue button.
Widget _host({
  Locale locale = const Locale('en'),
  required void Function(BuildContext context) onPressed,
}) {
  return MaterialApp(
    locale: locale,
    theme: ArcticTheme.darkThemeForLocale(locale.languageCode),
    localizationsDelegates: _delegates,
    supportedLocales: _locales,
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: OutlinedButton(
            onPressed: () => onPressed(context),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
}

void _mockBuild({required String version, required String buildNumber}) {
  PackageInfo.setMockInitialValues(
    appName: 'AC Techs',
    packageName: 'com.actechs.pk',
    version: version,
    buildNumber: buildNumber,
    buildSignature: '',
  );
}

void main() {
  for (final locale in _locales) {
    testWidgets(
      'current highlights and history fit a small ${locale.languageCode} screen',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _host(
            locale: locale,
            onPressed: (context) => showDialog<void>(
              context: context,
              builder: (_) => const WhatsNewDialog(versionName: '2.11.3'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final dialog = find.byType(WhatsNewDialog);
        final l = tester.element(dialog).l10n;
        final continueButton = find.descendant(
          of: dialog,
          matching: find.byType(FilledButton),
        );
        expect(continueButton.hitTestable(), findsOneWidget);
        final history = find.text(l.whatsNewHistory);
        await tester.scrollUntilVisible(history, 160);
        await tester.tap(history);
        await tester.pumpAndSettle();
        expect(find.text('v2.11.0'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(continueButton);
        await tester.pumpAndSettle();
        expect(dialog, findsNothing);
      },
    );
  }

  for (final locale in _locales) {
    testWidgets(
      'renders the 3.0.10 maintenance note in ${locale.languageCode}',
      (tester) async {
        _useTallViewport(tester);
        await tester.pumpWidget(
          _host(
            locale: locale,
            onPressed: (context) => showDialog<void>(
              context: context,
              builder: (_) => const WhatsNewDialog(versionName: '3.0.10'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(WhatsNewDialog.hasChangelog('3.0.10'), isTrue);
        final entries = WhatsNewDialog.entriesFor('3.0.10');
        expect(entries, hasLength(1));
        expect(
          find.text(entries.single.forLanguage(locale.languageCode)),
          findsOneWidget,
        );
        expect(find.byIcon(entries.single.icon), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final locale in _locales) {
    testWidgets(
      'renders the 3.0.7 release highlights in ${locale.languageCode}',
      (tester) async {
        _useTallViewport(tester);
        await tester.pumpWidget(
          _host(
            locale: locale,
            onPressed: (context) => showDialog<void>(
              context: context,
              builder: (_) => const WhatsNewDialog(versionName: '3.0.7'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(WhatsNewDialog.hasChangelog('3.0.7'), isTrue);
        final entries = WhatsNewDialog.entriesFor('3.0.7');
        expect(entries, hasLength(4));
        for (final entry in entries) {
          expect(
            find.text(entry.forLanguage(locale.languageCode)),
            findsOneWidget,
          );
          expect(find.byIcon(entry.icon), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final locale in _locales) {
    testWidgets(
      'renders the 2.11.1 release highlights in ${locale.languageCode}',
      (tester) async {
        _useTallViewport(tester);
        await tester.pumpWidget(
          _host(
            locale: locale,
            onPressed: (context) => showDialog<void>(
              context: context,
              builder: (_) => const WhatsNewDialog(versionName: '2.11.1'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(WhatsNewDialog.hasChangelog('2.11.1'), isTrue);
        final entries = WhatsNewDialog.entriesFor('2.11.1');
        expect(entries, isNotEmpty);
        for (final entry in entries) {
          expect(
            find.text(entry.forLanguage(locale.languageCode)),
            findsOneWidget,
          );
          expect(find.byIcon(entry.icon), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final locale in _locales) {
    testWidgets(
      'renders the 2.11.6 release highlights in ${locale.languageCode}',
      (tester) async {
        _useTallViewport(tester);
        await tester.pumpWidget(
          _host(
            locale: locale,
            onPressed: (context) => showDialog<void>(
              context: context,
              builder: (_) => const WhatsNewDialog(versionName: '2.11.6'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(WhatsNewDialog.hasChangelog('2.11.6'), isTrue);
        final entries = WhatsNewDialog.entriesFor('2.11.6');
        expect(entries, hasLength(1));
        expect(
          find.text(entries.single.forLanguage(locale.languageCode)),
          findsOneWidget,
        );
        expect(find.byIcon(entries.single.icon), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final locale in _locales) {
    testWidgets(
      'renders the 2.11.5 release highlights in ${locale.languageCode}',
      (tester) async {
        _useTallViewport(tester);
        await tester.pumpWidget(
          _host(
            locale: locale,
            onPressed: (context) => showDialog<void>(
              context: context,
              builder: (_) => const WhatsNewDialog(versionName: '2.11.5'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(WhatsNewDialog.hasChangelog('2.11.5'), isTrue);
        final entries = WhatsNewDialog.entriesFor('2.11.5');
        expect(entries, hasLength(2));
        for (final entry in entries) {
          expect(
            find.text(entry.forLanguage(locale.languageCode)),
            findsOneWidget,
          );
          expect(find.byIcon(entry.icon), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final locale in _locales) {
    testWidgets(
      'renders the 2.11.4 release highlights in ${locale.languageCode}',
      (tester) async {
        _useTallViewport(tester);
        await tester.pumpWidget(
          _host(
            locale: locale,
            onPressed: (context) => showDialog<void>(
              context: context,
              builder: (_) => const WhatsNewDialog(versionName: '2.11.4'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(WhatsNewDialog.hasChangelog('2.11.4'), isTrue);
        final entries = WhatsNewDialog.entriesFor('2.11.4');
        expect(entries, hasLength(5));
        expect(
          entries.first.forLanguage(locale.languageCode),
          contains(
            locale.languageCode == 'en'
                ? 'phone'
                : locale.languageCode == 'ur'
                ? 'فون'
                : 'الهاتف',
          ),
        );
        for (final entry in entries) {
          expect(
            find.text(entry.forLanguage(locale.languageCode)),
            findsOneWidget,
          );
          expect(find.byIcon(entry.icon), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final locale in _locales) {
    testWidgets(
      'renders the 2.11.3 release highlights in ${locale.languageCode}',
      (tester) async {
        _useTallViewport(tester);
        await tester.pumpWidget(
          _host(
            locale: locale,
            onPressed: (context) => showDialog<void>(
              context: context,
              builder: (_) => const WhatsNewDialog(versionName: '2.11.3'),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(WhatsNewDialog.hasChangelog('2.11.3'), isTrue);
        final entries = WhatsNewDialog.entriesFor('2.11.3');
        expect(entries, hasLength(5));
        for (final entry in entries) {
          expect(
            find.text(entry.forLanguage(locale.languageCode)),
            findsOneWidget,
          );
          expect(find.byIcon(entry.icon), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final locale in _locales) {
    testWidgets('renders the 2.9.0 changelog with one icon per bullet '
        'in ${locale.languageCode}', (tester) async {
      _useTallViewport(tester);

      await tester.pumpWidget(
        _host(
          locale: locale,
          onPressed: (context) => showDialog<void>(
            context: context,
            builder: (_) => const WhatsNewDialog(versionName: '2.9.0'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('v2.9.0'), findsOneWidget);

      final entries = WhatsNewDialog.entriesFor('2.9.0');
      expect(WhatsNewDialog.hasChangelog('2.9.0'), isTrue);
      expect(entries, isNotEmpty);
      for (final entry in entries) {
        expect(
          find.text(entry.forLanguage(locale.languageCode)),
          findsOneWidget,
        );
        expect(find.byIcon(entry.icon), findsOneWidget);
      }

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });
  }

  testWidgets(
    'checker records the build only after dismissal and skips repeats',
    (tester) async {
      _useTallViewport(tester);
      _mockBuild(version: '2.9.0', buildNumber: '133');
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _host(onPressed: (context) => WhatsNewChecker.checkAndShow(context)),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(preferences.getString(AppConstants.lastSeenVersionKey), isNull);

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(
        preferences.getString(AppConstants.lastSeenVersionKey),
        '2.9.0+133',
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    },
  );

  testWidgets(
    'checker shows an unknown version once with the older-versions note '
    'and records it after dismissal',
    (tester) async {
      _useTallViewport(tester);
      _mockBuild(version: '2.9.1', buildNumber: '134');
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _host(onPressed: (context) => WhatsNewChecker.checkAndShow(context)),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('v2.9.1'), findsOneWidget);

      final fallback = WhatsNewDialog.entriesFor('2.9.1');
      expect(WhatsNewDialog.hasChangelog('2.9.1'), isFalse);
      expect(fallback, isNotEmpty);
      for (final entry in fallback) {
        expect(find.text(entry.forLanguage('en')), findsOneWidget);
        expect(find.byIcon(entry.icon), findsOneWidget);
      }
      expect(preferences.getString(AppConstants.lastSeenVersionKey), isNull);

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(
        preferences.getString(AppConstants.lastSeenVersionKey),
        '2.9.1+134',
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    },
  );

  testWidgets('checker shows again for a new build of the same version', (
    tester,
  ) async {
    _useTallViewport(tester);
    _mockBuild(version: '2.9.0', buildNumber: '134');
    SharedPreferences.setMockInitialValues({
      AppConstants.lastSeenVersionKey: '2.9.0+133',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      _host(onPressed: (context) => WhatsNewChecker.checkAndShow(context)),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);

    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(preferences.getString(AppConstants.lastSeenVersionKey), '2.9.0+134');
  });
}
