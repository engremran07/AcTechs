import 'package:ac_techs/core/widgets/list_controls.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('search bar filters input and clears through its action', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <String>[];
    await tester.pumpWidget(
      _app(
        ArcticSearchBar(
          controller: controller,
          onChanged: changes.add,
          trailing: const Icon(Icons.filter_list),
        ),
      ),
    );

    expect(find.byIcon(Icons.filter_list), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'invoice');
    await tester.pump();
    expect(changes, ['invoice']);
    expect(find.byIcon(Icons.close), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    expect(controller.text, '');
    expect(changes, ['invoice', '']);
  });

  testWidgets(
    'search bar uses localized hint when no custom hint is supplied',
    (tester) async {
      await tester.pumpWidget(_app(const ArcticSearchBar()));
      final localizations = AppLocalizations.of(
        tester.element(find.byType(ArcticSearchBar)),
      )!;

      expect(find.text(localizations.search), findsOneWidget);
    },
  );

  testWidgets('sort button reports the selected menu option', (tester) async {
    String? selected;
    await tester.pumpWidget(
      _app(
        SortButton<String>(
          options: const [
            SortOption(label: 'Newest', value: 'newest'),
            SortOption(label: 'Oldest', value: 'oldest'),
          ],
          currentValue: 'newest',
          onSelected: (value) => selected = value,
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.sort_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Newest'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    await tester.tap(find.text('Oldest'));
    await tester.pumpAndSettle();

    expect(selected, 'oldest');
  });

  testWidgets('bulk action bar hides when no records are selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(BulkActionBar(selectedCount: 0, actions: const [], onClear: () {})),
    );

    expect(find.byType(TextButton), findsNothing);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('bulk action bar clears selection and invokes an action', (
    tester,
  ) async {
    var cleared = false;
    var approved = false;
    await tester.pumpWidget(
      _app(
        BulkActionBar(
          selectedCount: 2,
          onClear: () => cleared = true,
          actions: [
            BulkAction(
              label: 'Approve',
              icon: Icons.check,
              onPressed: () => approved = true,
            ),
          ],
        ),
      ),
    );

    final localizations = AppLocalizations.of(
      tester.element(find.byType(BulkActionBar)),
    )!;
    expect(find.text(localizations.selectedCount(2)), findsOneWidget);
    await tester.tap(find.text('Approve'));
    expect(approved, isTrue);
    await tester.tap(find.byIcon(Icons.close));
    expect(cleared, isTrue);
  });

  testWidgets('bulk action bar shows progress instead of actions while busy', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        BulkActionBar(
          selectedCount: 1,
          actions: [
            BulkAction(label: 'Approve', icon: Icons.check, onPressed: () {}),
          ],
          onClear: () {},
          isProcessing: true,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Approve'), findsNothing);
  });

  testWidgets('status chips show counts and optionally the shared filter', (
    tester,
  ) async {
    final selected = <String>[];
    await tester.pumpWidget(
      _app(
        StatusFilterChips(
          selected: 'pending',
          pendingCount: 2,
          approvedCount: 3,
          rejectedCount: 4,
          sharedCount: 5,
          onSelected: selected.add,
        ),
      ),
    );

    final localizations = AppLocalizations.of(
      tester.element(find.byType(StatusFilterChips)),
    )!;
    expect(find.text('${localizations.pending} (2)'), findsOneWidget);
    expect(find.text('${localizations.approved} (3)'), findsOneWidget);
    expect(find.text('${localizations.rejected} (4)'), findsOneWidget);
    expect(find.text('${localizations.sharedInstall} (5)'), findsOneWidget);

    await tester.tap(find.text('${localizations.approved} (3)'));
    expect(selected, ['approved']);
  });

  testWidgets('status chips omit the shared filter when no count is supplied', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(StatusFilterChips(selected: 'all', onSelected: (_) {})),
    );

    final localizations = AppLocalizations.of(
      tester.element(find.byType(StatusFilterChips)),
    )!;
    expect(find.text(localizations.sharedInstall), findsNothing);
    expect(find.byType(FilterChip), findsNWidgets(4));
  });
}
