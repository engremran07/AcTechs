import 'package:ac_techs/core/utils/responsive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<BuildContext> buildContext(WidgetTester tester, double width) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: Size(width, 800)),
          child: Builder(
            builder: (buildContext) {
              context = buildContext;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return context;
  }

  group('Responsive breakpoints', () {
    testWidgets('classifies small, tablet, desktop, and wide widths', (
      tester,
    ) async {
      var context = await buildContext(tester, 359);
      expect(Responsive.isSmall(context), isTrue);
      expect(Responsive.isTablet(context), isFalse);
      expect(Responsive.isDesktop(context), isFalse);
      expect(Responsive.isDesktopWide(context), isFalse);

      context = await buildContext(tester, 600);
      expect(Responsive.isSmall(context), isFalse);
      expect(Responsive.isTablet(context), isTrue);

      context = await buildContext(tester, 1024);
      expect(Responsive.isDesktop(context), isTrue);
      expect(Responsive.isDesktopWide(context), isFalse);

      context = await buildContext(tester, 1440);
      expect(Responsive.isDesktopWide(context), isTrue);
    });

    testWidgets('selects padding and font scale at width boundaries', (
      tester,
    ) async {
      var context = await buildContext(tester, 359);
      expect(Responsive.screenPadding(context).horizontal, 24);
      expect(Responsive.scaledFontSize(context, 20), 17);

      context = await buildContext(tester, 320);
      expect(Responsive.screenPadding(context).horizontal, 24);
      expect(Responsive.scaledFontSize(context, 20), 17);

      context = await buildContext(tester, 360);
      expect(Responsive.screenPadding(context).horizontal, 32);
      expect(Responsive.scaledFontSize(context, 20), 20);

      context = await buildContext(tester, 500);
      expect(Responsive.screenPadding(context).horizontal, 32);
      context = await buildContext(tester, 600);
      expect(Responsive.screenPadding(context).horizontal, 48);
      context = await buildContext(tester, 1024);
      expect(Responsive.screenPadding(context).horizontal, 64);
    });

    testWidgets('constrains mobile, tablet, desktop, and wide content', (
      tester,
    ) async {
      for (final (width, expected) in [
        (500.0, 500.0),
        (600.0, 600.0),
        (1024.0, 900.0),
        (1440.0, 1200.0),
      ]) {
        final context = await buildContext(tester, width);
        expect(Responsive.maxContentWidth(context), expected);
      }
    });
  });

  testWidgets('ResponsiveBody applies its width constraint and padding', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: Size(700, 800)),
          child: ResponsiveBody(
            padding: EdgeInsets.all(8),
            child: Text('content'),
          ),
        ),
      ),
    );

    final constraints = tester.widget<ConstrainedBox>(
      find.descendant(
        of: find.byType(ResponsiveBody),
        matching: find.byType(ConstrainedBox),
      ),
    );
    expect(constraints.constraints.maxWidth, 600);
    expect(
      tester
          .widget<Padding>(
            find.descendant(
              of: find.byType(ResponsiveBody),
              matching: find.byType(Padding),
            ),
          )
          .padding,
      const EdgeInsets.all(8),
    );
    expect(find.text('content'), findsOneWidget);
  });
}
