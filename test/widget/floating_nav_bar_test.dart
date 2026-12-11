import 'dart:ui' show Tristate;

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/floating_nav_bar.dart';
import 'package:ac_techs/core/widgets/shell_bar_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _labels = ['Today', 'Jobs', 'Invoices', 'Money', 'More'];

List<FloatingNavDestination> _destinations({int moneyBadge = 0}) => [
  const FloatingNavDestination(
    icon: Icons.today_outlined,
    selectedIcon: Icons.today,
    label: 'Today',
  ),
  const FloatingNavDestination(
    icon: Icons.work_outline,
    selectedIcon: Icons.work,
    label: 'Jobs',
  ),
  const FloatingNavDestination(
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
    label: 'Invoices',
  ),
  FloatingNavDestination(
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet,
    label: 'Money',
    badge: moneyBadge,
  ),
  const FloatingNavDestination(
    icon: Icons.more_horiz,
    selectedIcon: Icons.more_horiz,
    label: 'More',
  ),
];

Widget _host({
  required bool visible,
  int currentIndex = 0,
  ValueChanged<int>? onSelected,
  TextDirection textDirection = TextDirection.ltr,
  bool disableAnimations = false,
  int moneyBadge = 0,
}) {
  return MaterialApp(
    theme: ThemeData(useMaterial3: true),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: disableAnimations),
      child: Directionality(textDirection: textDirection, child: child!),
    ),
    home: Scaffold(
      body: Stack(
        children: [
          FloatingNavBar(
            destinations: _destinations(moneyBadge: moneyBadge),
            currentIndex: currentIndex,
            onSelected: onSelected ?? (_) {},
            visible: visible,
          ),
        ],
      ),
    ),
  );
}

bool _hasSemanticsLabel(WidgetTester tester, String label) => tester.semantics
    .simulatedAccessibilityTraversal()
    .any((node) => node.label.contains(label));

class _FakeContext implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final BuildContext _ctx = _FakeContext();

ScrollUpdateNotification _scroll({
  required double pixels,
  required double delta,
  double max = 2000,
  int depth = 0,
  AxisDirection axisDirection = AxisDirection.down,
}) {
  return ScrollUpdateNotification(
    metrics: FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: max,
      pixels: pixels,
      viewportDimension: 600,
      axisDirection: axisDirection,
      devicePixelRatio: 1,
    ),
    context: _ctx,
    scrollDelta: delta,
    depth: depth,
  );
}

void main() {
  group('FloatingNavBar', () {
    testWidgets('renders five labelled destinations and reports selection', (
      tester,
    ) async {
      int? selected;
      await tester.pumpWidget(
        _host(visible: true, onSelected: (i) => selected = i),
      );

      for (final label in _labels) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.tap(find.text('Invoices'));
      expect(selected, 2);
    });

    testWidgets('marks only the current destination as selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(visible: true, currentIndex: 1));

      final jobs = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Jobs')).first,
      );
      final today = tester.getSemantics(
        find.bySemanticsLabel(RegExp('Today')).first,
      );
      expect(jobs.flagsCollection.isSelected, Tristate.isTrue);
      expect(today.flagsCollection.isSelected, isNot(Tristate.isTrue));
      handle.dispose();
    });

    testWidgets('slides down and ignores taps and semantics when hidden', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      int? selected;
      await tester.pumpWidget(
        _host(visible: true, onSelected: (i) => selected = i),
      );
      final shownTop = tester.getTopLeft(find.byType(NavigationBar)).dy;
      expect(_hasSemanticsLabel(tester, 'Jobs'), isTrue);

      await tester.pumpWidget(
        _host(visible: false, onSelected: (i) => selected = i),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.byType(NavigationBar)).dy,
        greaterThan(shownTop + ArcticNavBar.height),
      );
      expect(_hasSemanticsLabel(tester, 'Jobs'), isFalse);
      await tester.tap(find.text('Jobs'), warnIfMissed: false);
      expect(selected, isNull);
      expect(
        tester
            .widget<AnimatedOpacity>(find.byType(AnimatedOpacity).first)
            .opacity,
        0,
      );

      await tester.pumpWidget(
        _host(visible: true, onSelected: (i) => selected = i),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(NavigationBar)).dy, shownTop);
      expect(_hasSemanticsLabel(tester, 'Jobs'), isTrue);
      await tester.tap(find.text('Jobs'));
      expect(selected, 1);
      handle.dispose();
    });

    testWidgets('animates over the token duration unless animations are off', (
      tester,
    ) async {
      await tester.pumpWidget(_host(visible: true));
      final shownTop = tester.getTopLeft(find.byType(NavigationBar)).dy;

      await tester.pumpWidget(_host(visible: false));
      await tester.pump(ArcticNavBar.motionDuration ~/ 2);
      final midTop = tester.getTopLeft(find.byType(NavigationBar)).dy;
      expect(midTop, greaterThan(shownTop));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(NavigationBar)).dy,
        greaterThan(midTop),
      );

      await tester.pumpWidget(_host(visible: true, disableAnimations: true));
      await tester.pumpWidget(_host(visible: false, disableAnimations: true));
      await tester.pump();
      final instantTop = tester.getTopLeft(find.byType(NavigationBar)).dy;
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(NavigationBar)).dy, instantTop);
    });

    testWidgets('orders destinations right-to-left in RTL', (tester) async {
      await tester.pumpWidget(_host(visible: true));
      expect(
        tester.getCenter(find.text('Today')).dx,
        lessThan(tester.getCenter(find.text('More')).dx),
      );

      await tester.pumpWidget(
        _host(visible: true, textDirection: TextDirection.rtl),
      );
      expect(
        tester.getCenter(find.text('Today')).dx,
        greaterThan(tester.getCenter(find.text('More')).dx),
      );
    });

    testWidgets(
      'centres each icon and label within its destination in LTR and RTL',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        for (final direction in [TextDirection.ltr, TextDirection.rtl]) {
          await tester.pumpWidget(
            _host(visible: true, textDirection: direction),
          );
          final destinations = tester
              .widgetList<NavigationDestination>(
                find.byType(NavigationDestination),
              )
              .toList();
          final bar = tester.getRect(find.byType(NavigationBar));
          expect(bar.center.dx, closeTo(195, 0.5));

          for (var index = 0; index < destinations.length; index++) {
            final destination = find.byWidget(destinations[index]);
            final bounds = tester.getRect(destination);
            final icon = find
                .descendant(of: destination, matching: find.byType(Icon))
                .first;
            final label = find.descendant(
              of: destination,
              matching: find.text(_labels[index]),
            );
            expect(
              tester.getCenter(icon).dx,
              closeTo(bounds.center.dx, 1),
              reason: '${_labels[index]} icon in $direction',
            );
            expect(
              tester.getCenter(label).dx,
              closeTo(bounds.center.dx, 1),
              reason: '${_labels[index]} label in $direction',
            );
          }
        }
      },
    );

    testWidgets('keeps phone bar compact and targets at least 48dp', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(visible: true));

      final bar = tester.getRect(find.byType(NavigationBar));
      expect(bar.width, lessThanOrEqualTo(390 - 2 * ArcticSpacing.xl));
      for (final destination in tester.widgetList(
        find.byType(NavigationDestination),
      )) {
        final size = tester.getSize(find.byWidget(destination));
        expect(size.width, greaterThanOrEqualTo(ArcticNavBar.minTouchTarget));
        expect(size.height, greaterThanOrEqualTo(ArcticNavBar.minTouchTarget));
      }
    });

    testWidgets('keeps 48dp targets and caps width on wide screens', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(visible: true));

      final bar = tester.getRect(find.byType(NavigationBar));
      expect(bar.width, lessThanOrEqualTo(ArcticNavBar.maxWidth));
      expect(bar.center.dx, closeTo(800, 0.5));
      expect(bar.height, ArcticNavBar.height);
      for (final d in tester.widgetList(find.byType(NavigationDestination))) {
        final size = tester.getSize(find.byWidget(d));
        expect(size.width, greaterThanOrEqualTo(ArcticNavBar.minTouchTarget));
        expect(size.height, greaterThanOrEqualTo(ArcticNavBar.minTouchTarget));
      }
    });

    testWidgets('safe-area clearance is outside the compact bar, once', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(visible: true));

      final bar = tester.getRect(find.byType(NavigationBar));
      final surface = tester.getRect(
        find
            .ancestor(
              of: find.byType(NavigationBar),
              matching: find.byWidgetPredicate(
                (widget) => widget is Material && widget.shape != null,
              ),
            )
            .first,
      );
      expect(surface.height, ArcticNavBar.height);
      expect(bar.height, ArcticNavBar.height);
      expect(surface.bottom, 844 - 34 - ArcticNavBar.bottomMargin);
    });

    testWidgets('shows a count badge only when badge is positive', (
      tester,
    ) async {
      await tester.pumpWidget(_host(visible: true));
      expect(find.byType(Badge), findsNothing);

      await tester.pumpWidget(_host(visible: true, moneyBadge: 120));
      expect(find.text('99+'), findsOneWidget);

      await tester.pumpWidget(_host(visible: true, moneyBadge: 3));
      expect(find.text('3'), findsOneWidget);
    });
  });

  group('ShellBarController.handleScroll', () {
    late ShellBarController controller;

    setUp(() => controller = ShellBarController());
    tearDown(() => controller.dispose());

    test('starts visible', () {
      expect(controller.visible, isTrue);
    });

    test('hides after scrolling down past the threshold', () {
      controller.handleScroll(_scroll(pixels: 100, delta: 10));
      expect(controller.visible, isTrue);
      controller.handleScroll(_scroll(pixels: 130, delta: 30));
      expect(controller.visible, isFalse);
    });

    test('shows again on upward scroll', () {
      controller.handleScroll(_scroll(pixels: 300, delta: 40));
      expect(controller.visible, isFalse);
      controller.handleScroll(_scroll(pixels: 295, delta: -5));
      expect(controller.visible, isTrue);
    });

    test('an upward move resets the accumulated downward distance', () {
      controller.handleScroll(_scroll(pixels: 100, delta: 20));
      controller.handleScroll(_scroll(pixels: 90, delta: -10));
      controller.handleScroll(_scroll(pixels: 110, delta: 20));
      expect(controller.visible, isTrue);
    });

    test('is visible at the top and at the end of the content', () {
      controller.handleScroll(_scroll(pixels: 300, delta: 40));
      controller.handleScroll(_scroll(pixels: 0, delta: 5));
      expect(controller.visible, isTrue);

      controller.handleScroll(_scroll(pixels: 300, delta: 40));
      expect(controller.visible, isFalse);
      controller.handleScroll(_scroll(pixels: 2000, delta: 40));
      expect(controller.visible, isTrue);
    });

    test('ignores nested scrollables and horizontal axes', () {
      controller.handleScroll(_scroll(pixels: 300, delta: 60, depth: 1));
      controller.handleScroll(
        _scroll(pixels: 300, delta: 60, axisDirection: AxisDirection.right),
      );
      expect(controller.visible, isTrue);
    });

    test('shows when the content is not scrollable', () {
      controller.handleScroll(_scroll(pixels: 300, delta: 40));
      expect(controller.visible, isFalse);
      controller.handleScroll(_scroll(pixels: 0, delta: 40, max: 0));
      expect(controller.visible, isTrue);
    });

    test('forceShow restores visibility', () {
      controller.handleScroll(_scroll(pixels: 300, delta: 40));
      controller.forceShow();
      expect(controller.visible, isTrue);
    });
  });
}
