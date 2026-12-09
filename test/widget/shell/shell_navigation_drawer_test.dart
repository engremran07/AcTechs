import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/floating_nav_bar.dart';
import 'package:ac_techs/features/shell/presentation/app_navigation_drawer.dart';
import 'package:ac_techs/l10n/l10n.dart';

import '../../helpers/pump_app.dart';
import 'shell_app_router_test.dart' show sessionOverrides;

Widget _host() => Scaffold(
  appBar: AppBar(),
  drawer: const AppNavigationDrawer(),
  body: FloatingNavBar(
    destinations: const [
      FloatingNavDestination(
        icon: Icons.today,
        selectedIcon: Icons.today,
        label: 'Today',
      ),
      FloatingNavDestination(
        icon: Icons.receipt_long,
        selectedIcon: Icons.receipt_long,
        label: 'Invoices',
      ),
    ],
    currentIndex: 0,
    onSelected: (_) {},
    visible: true,
  ),
);

void main() {
  testWidgets(
    'menu exposes only two financial domains and closes on selection',
    (tester) async {
      await pumpApp(
        tester,
        _host(),
        overrides: sessionOverrides(
          uid: 'owner-1',
          user: const UserModel(
            uid: 'owner-1',
            name: 'Owner',
            email: 'owner@example.com',
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('Owner'), findsOneWidget);
      expect(find.text('owner@example.com'), findsNothing);
      expect(find.text('Customer Invoices'), findsOneWidget);
      expect(find.text('Company Payments'), findsOneWidget);
      expect(find.text('Reconciliation'), findsNothing);
      expect(find.text('Received invoices'), findsNothing);
      expect(find.text('Invoice profile'), findsNothing);
      await tester.tap(find.text('Technicians'));
      await tester.pumpAndSettle();
      expect(find.text('route:/technicians'), findsOneWidget);
    },
  );

  for (final locale in ['en', 'ur', 'ar']) {
    for (final size in [
      const Size(360, 640),
      const Size(390, 844),
      const Size(640, 360),
    ]) {
      testWidgets('Settings clears floating bar at $size in $locale', (
        tester,
      ) async {
        tester.view.viewPadding = const FakeViewPadding(bottom: 24);
        tester.view.padding = const FakeViewPadding(bottom: 24);
        addTearDown(tester.view.reset);
        await pumpApp(
          tester,
          _host(),
          overrides: sessionOverrides(uid: 'owner-1'),
          surfaceSize: size,
          locale: Locale(locale),
          bottomInset: ArcticNavBar.height + ArcticNavBar.bottomMargin + 24,
        );
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(AppNavigationDrawer));
        final settings = find.text(context.l10n.settings);
        await tester.scrollUntilVisible(
          settings,
          150,
          scrollable: find.descendant(
            of: find.byType(Drawer),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.ensureVisible(settings);
        await tester.pumpAndSettle();
        final tile = find.ancestor(
          of: settings,
          matching: find.byType(ListTile),
        );
        final bar = tester.getRect(find.byType(NavigationBar));
        expect(tester.getRect(tile).bottom, lessThanOrEqualTo(bar.top));
        expect(tile.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
