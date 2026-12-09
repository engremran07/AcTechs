import 'package:ac_techs/core/widgets/gesture_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(body: SizedBox(width: 400, height: 600, child: child)),
);

void main() {
  testWidgets('renders its child directly when there are no swipe actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const SwipeActionCard(child: Text('Job card'))),
    );

    expect(find.text('Job card'), findsOneWidget);
    expect(find.byType(Dismissible), findsNothing);
  });

  testWidgets('configures a single swipe direction and custom backgrounds', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SwipeActionCard(
          onSwipeRight: () {},
          rightBackground: const ColoredBox(color: Colors.green),
          child: const Text('Job card'),
        ),
      ),
    );

    final dismissible = tester.widget<Dismissible>(find.byType(Dismissible));
    expect(dismissible.direction, DismissDirection.startToEnd);
    expect(dismissible.background, isA<ColoredBox>());
  });

  testWidgets('runs the right action without dismissing the card', (
    tester,
  ) async {
    var actions = 0;
    await tester.pumpWidget(
      _app(
        SwipeActionCard(
          onSwipeRight: () => actions++,
          child: const Text('Job card'),
        ),
      ),
    );

    final dismissible = tester.widget<Dismissible>(find.byType(Dismissible));
    final confirmation = dismissible.confirmDismiss!(
      DismissDirection.startToEnd,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(await confirmation, isFalse);

    expect(actions, 1);
    expect(find.text('Job card'), findsOneWidget);
  });

  testWidgets('uses a supplied confirmDismiss callback', (tester) async {
    DismissDirection? confirmedDirection;
    await tester.pumpWidget(
      _app(
        SwipeActionCard(
          onSwipeLeft: () {},
          confirmDismiss: (direction) async {
            confirmedDirection = direction;
            return false;
          },
          child: const Text('Job card'),
        ),
      ),
    );

    final dismissible = tester.widget<Dismissible>(find.byType(Dismissible));
    await dismissible.confirmDismiss!(DismissDirection.endToStart);

    expect(confirmedDirection, DismissDirection.endToStart);
    expect(find.text('Job card'), findsOneWidget);
  });

  testWidgets('opens a context menu and returns its selected item', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      _app(
        ContextMenuRegion(
          menuItems: const [
            ContextMenuItem(id: 'approve', label: 'Approve', icon: Icons.check),
          ],
          onSelected: (value) => selected = value,
          child: const Text('Long press job'),
        ),
      ),
    );

    await tester.longPress(find.text('Long press job'));
    await tester.pumpAndSettle();
    expect(find.text('Approve'), findsOneWidget);
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(selected, 'approve');
  });

  testWidgets('refresh indicator awaits its refresh callback', (tester) async {
    var refreshes = 0;
    await tester.pumpWidget(
      _app(
        ArcticRefreshIndicator(
          onRefresh: () async {
            refreshes++;
          },
          child: ListView(children: const [Text('Refreshable list')]),
        ),
      ),
    );

    expect(find.byType(RefreshIndicator), findsOneWidget);
    await tester.drag(find.text('Refreshable list'), const Offset(0, 300));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(refreshes, 1);
  });
}
