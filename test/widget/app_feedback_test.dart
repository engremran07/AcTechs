import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<BuildContext> buildContext(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return context;
  }

  testWidgets('success and error feedback show their messages and icons', (
    tester,
  ) async {
    final context = await buildContext(tester);

    AppFeedback.success(context, message: 'Saved');
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    AppFeedback.error(context, message: 'Unable to save');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Unable to save'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
  });

  testWidgets('info and warning feedback show their messages and icons', (
    tester,
  ) async {
    final context = await buildContext(tester);

    AppFeedback.info(context, message: 'Connected');
    await tester.pump();
    expect(find.text('Connected'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);

    AppFeedback.warning(context, message: 'Check this');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Check this'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  testWidgets('undo feedback invokes its action', (tester) async {
    final context = await buildContext(tester);
    var undos = 0;

    AppFeedback.undo(
      context,
      message: 'Archived',
      undoLabel: 'Undo',
      onUndo: () => undos++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Archived'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    await tester.tap(find.text('Undo'));
    expect(undos, 1);
  });
}
