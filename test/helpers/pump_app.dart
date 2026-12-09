import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/widgets/shell_insets.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart' show appLocalizationsDelegates;

/// Pumps [screen] at `/` inside a [ProviderScope] and a localized
/// `MaterialApp.router`, with [ShellInsets] publishing [bottomInset].
///
/// Any other location the screen navigates to renders `route:<uri>`, so tests
/// can assert navigation with `find.text('route:/jobs/j1')`. Returns the
/// router for direct inspection.
Future<GoRouter> pumpApp(
  WidgetTester tester,
  Widget screen, {
  List<Override> overrides = const [],
  Locale locale = const Locale('en'),
  double bottomInset = 0,
  Size? surfaceSize,
}) async {
  if (surfaceSize != null) {
    await tester.binding.setSurfaceSize(surfaceSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => screen)],
    errorBuilder: (_, state) => Scaffold(body: Text('route:${state.uri}')),
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      // No automatic retry in tests: an errored provider must stay errored so
      // error-state assertions are deterministic.
      retry: (retryCount, error) => null,
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          // Screens gate entrance animations on this flag; disabling them in
          // tests avoids pending animation timers and nondeterministic pumps.
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: ShellInsets(
            bottomInset: bottomInset,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return router;
}
