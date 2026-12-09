import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/shell_insets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _barExtent = ArcticNavBar.height + ArcticNavBar.bottomMargin;

void main() {
  group('ShellInsets', () {
    testWidgets('barExtent adds bar height, margin and the safe area', (
      tester,
    ) async {
      late double extent;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(viewPadding: EdgeInsets.only(bottom: 20)),
          child: Builder(
            builder: (context) {
              extent = ShellInsets.barExtent(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(extent, _barExtent + 20);
    });

    testWidgets('of returns the published value; zero without a shell', (
      tester,
    ) async {
      late double inside;
      late double outside;
      late ShellInsets? maybeOutside;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            outside = ShellInsets.of(context).bottomInset;
            maybeOutside = ShellInsets.maybeOf(context);
            return ShellInsets(
              bottomInset: 90,
              child: Builder(
                builder: (inner) {
                  inside = ShellInsets.of(inner).bottomInset;
                  return const SizedBox.shrink();
                },
              ),
            );
          },
        ),
      );
      expect(inside, 90);
      expect(outside, 0);
      expect(maybeOutside, isNull);
    });
  });

  group('AppScaffoldBody', () {
    Widget host(Widget body, {double inset = 90, TextDirection? direction}) {
      return Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: ShellInsets(bottomInset: inset, child: body),
        ),
      );
    }

    testWidgets('pads the child by the bottom inset plus own padding', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const AppScaffoldBody(
            padding: EdgeInsets.all(8),
            child: SizedBox.expand(key: Key('content')),
          ),
        ),
      );
      final rect = tester.getRect(find.byKey(const Key('content')));
      final root = tester.getRect(find.byType(AppScaffoldBody));
      expect(rect.bottom, root.bottom - 90 - 8);
      expect(rect.left, root.left + 8);
    });

    testWidgets('includeBottomInset false leaves only own padding', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const AppScaffoldBody(
            includeBottomInset: false,
            child: SizedBox.expand(key: Key('content')),
          ),
        ),
      );
      expect(
        tester.getRect(find.byKey(const Key('content'))),
        tester.getRect(find.byType(AppScaffoldBody)),
      );
    });

    testWidgets('listPadding adds the inset to the bottom only', (
      tester,
    ) async {
      late EdgeInsets padding;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              padding = AppScaffoldBody.listPadding(
                context,
                padding: const EdgeInsets.fromLTRB(1, 2, 3, 4),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(padding, const EdgeInsets.fromLTRB(1, 2, 3, 94));
    });
  });

  group('ShellFabLocation', () {
    Future<Rect> fabRect(
      WidgetTester tester, {
      required double inset,
      TextDirection direction = TextDirection.ltr,
    }) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: ShellInsets(
              bottomInset: inset,
              child: Builder(
                builder: (context) => MaterialApp(
                  builder: (_, child) =>
                      Directionality(textDirection: direction, child: child!),
                  home: Scaffold(
                    floatingActionButtonLocation: ShellFabLocation.of(context),
                    floatingActionButton: const SizedBox(
                      key: Key('fab'),
                      width: 56,
                      height: 56,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getRect(find.byKey(const Key('fab')));
    }

    testWidgets('lifts the FAB above the bar at the end edge', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final withBar = await fabRect(tester, inset: 90);
      expect(withBar.bottom, 800 - 90 - 16);
      expect(withBar.right, 400 - 16);

      final withoutBar = await fabRect(tester, inset: 0);
      expect(withoutBar.bottom, 800 - 16);
    });

    testWidgets('moves to the left edge in RTL', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final rect = await fabRect(
        tester,
        inset: 90,
        direction: TextDirection.rtl,
      );
      expect(rect.left, closeTo(16, 0.001));
      expect(rect.bottom, 800 - 90 - 16);
    });

    test('equal insets compare equal so Scaffold does not re-animate', () {
      expect(const ShellFabLocation(90), const ShellFabLocation(90));
      expect(const ShellFabLocation(90), isNot(const ShellFabLocation(0)));
    });
  });
}
