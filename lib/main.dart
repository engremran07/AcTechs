import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/providers/locale_provider.dart';
import 'package:ac_techs/core/providers/theme_provider.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/routing/app_router.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/features/update/presentation/app_update_boundary.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? bootstrapError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
    // Firestore will still work in offline mode via cached data;
    // auth will fail gracefully when user tries to sign in.
  }

  // App Check: Android (Play Integrity in release, debug token in debug mode)
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
  } else if (kIsWeb) {
    // Web App Check — reCAPTCHA Enterprise.
    // Release builds must fail closed; a missing site key should not silently
    // ship with App Check disabled.
    const webAppCheckSiteKey = String.fromEnvironment(
      'FIREBASE_APP_CHECK_WEB_KEY',
      defaultValue: '',
    );

    if (webAppCheckSiteKey.isEmpty) {
      debugPrint(
        'Web App Check is disabled for local development because '
        'FIREBASE_APP_CHECK_WEB_KEY is not set.',
      );
    } else {
      try {
        await FirebaseAppCheck.instance.activate(
          providerWeb: ReCaptchaEnterpriseProvider(webAppCheckSiteKey),
        );
      } catch (error) {
        debugPrint('Web App Check activation failed: $error');
        bootstrapError =
            'Web security could not be initialized. Check the deployment configuration and reload.';
      }
    }
  }

  if (bootstrapError != null) {
    runApp(_BootstrapFailureApp(message: bootstrapError));
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  final shouldClearFirestoreCache =
      prefs.getBool(AppConstants.clearFirestoreCacheOnLaunchKey) ?? false;
  if (shouldClearFirestoreCache) {
    try {
      await FirebaseFirestore.instance.clearPersistence();
    } catch (e) {
      debugPrint('Firestore persistence clear skipped: $e');
    } finally {
      await prefs.remove(AppConstants.clearFirestoreCacheOnLaunchKey);
    }
  }

  // Configure Firestore: enable offline persistence with a size limit
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: 40 * 1024 * 1024,
  );

  // Edge-to-edge system UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  if (!kIsWeb) {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  runApp(const ProviderScope(child: AcTechsApp()));
}

class _BootstrapFailureApp extends StatelessWidget {
  const _BootstrapFailureApp({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AC Techs',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SelectableText(
              message ?? 'Application bootstrap failed.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class AcTechsApp extends ConsumerWidget {
  const AcTechsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(appLocaleProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    final goRouter = ref.watch(appRouterProvider);
    final systemBrightness = MediaQuery.platformBrightnessOf(context);

    return MaterialApp.router(
      title: 'AC Techs',
      debugShowCheckedModeBanner: false,
      theme: ArcticTheme.themeForMode(
        themeMode,
        locale,
        systemBrightness: systemBrightness,
      ),
      locale: Locale(locale),
      routerConfig: goRouter,
      builder: (context, child) {
        final routedChild = child ?? const SizedBox.shrink();
        return AppUpdateBoundary(
          onOpenUpdate: () => goRouter.push('/update'),
          child: Stack(children: [routedChild, const NetworkStatusBanner()]),
        );
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ur'), Locale('ar')],
    );
  }
}
