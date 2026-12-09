import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app(Widget child) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  testWidgets('shows the localized exception message without retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(ErrorCard(exception: AuthException.wrongCredentials(), locale: 'ur')),
    );

    expect(
      find.text(AuthException.wrongCredentials().message('ur')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('invokes retry when the localized action is tapped', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      app(
        ErrorCard(
          exception: AuthException.wrongCredentials(),
          onRetry: () => retries++,
        ),
      ),
    );

    expect(find.text('Try Again'), findsOneWidget);
    await tester.tap(find.byType(TextButton));
    expect(retries, 1);
  });
}
