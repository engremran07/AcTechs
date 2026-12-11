import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/presentation/forgot_password_screen.dart';
import 'package:ac_techs/features/auth/presentation/login_screen.dart';
import 'package:ac_techs/features/auth/presentation/register_screen.dart';
import 'package:ac_techs/features/auth/presentation/splash_screen.dart';
import 'package:ac_techs/features/auth/presentation/verify_email_screen.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/companies/presentation/companies_screen.dart';
import 'package:ac_techs/features/home/presentation/today_screen.dart';
import 'package:ac_techs/features/import/presentation/historical_import_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/billing_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_editor_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_profile_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_view_screen.dart';
import 'package:ac_techs/features/invoices/presentation/invoices_screen.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_screen.dart';
import 'package:ac_techs/features/jobs/presentation/jobs_screen.dart';
import 'package:ac_techs/features/jobs/presentation/submit_job_screen.dart';
import 'package:ac_techs/features/money/presentation/ac_installations_screen.dart';
import 'package:ac_techs/features/money/presentation/daily_in_out_screen.dart';
import 'package:ac_techs/features/money/presentation/monthly_summary_screen.dart';
import 'package:ac_techs/features/payments/presentation/payments_screen.dart';
import 'package:ac_techs/features/reports/presentation/monthly_statement_screen.dart';
import 'package:ac_techs/features/reports/presentation/reports_hub_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/about_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/account_deletion_info_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/privacy_policy_screen.dart';
import 'package:ac_techs/features/settings/presentation/profile_screen.dart';
import 'package:ac_techs/features/settings/presentation/reset_data_screen.dart';
import 'package:ac_techs/features/settings/presentation/settings_screen.dart';
import 'package:ac_techs/features/shell/presentation/app_shell.dart';
import 'package:ac_techs/features/technicians/presentation/technician_detail_screen.dart';
import 'package:ac_techs/features/technicians/presentation/technicians_screen.dart';
import 'package:ac_techs/features/update/presentation/update_screen.dart';

/// Root navigator key. Detail/edit routes are pushed on this navigator, above
/// the tab shell.
final rootNavigatorKey = GlobalKey<NavigatorState>();

const _signedOutLocations = {'/login', '/register', '/forgot-password'};

const _authLocations = {
  '/splash',
  '/login',
  '/register',
  '/forgot-password',
  '/verify-email',
};

/// Pure auth-redirect rules, exposed for tests.
///
/// Signed out goes to `/login`, signed in but unverified to `/verify-email`,
/// a profile mid-wipe to `/reset-data`, and a fully signed-in session away
/// from the auth screens to `/today`.
String? resolveAuthRedirect({
  required String matchedLocation,
  required bool isAuthLoading,
  required bool signedIn,
  required bool emailVerified,
  required bool isWiping,
}) {
  // Play updates must remain reachable even before sign-in or during recovery.
  if (matchedLocation == '/update') return null;
  if (isAuthLoading) {
    return matchedLocation == '/splash' ? null : '/splash';
  }
  if (!signedIn) {
    return _signedOutLocations.contains(matchedLocation) ? null : '/login';
  }
  if (!emailVerified) {
    return matchedLocation == '/verify-email' ? null : '/verify-email';
  }
  if (isWiping) {
    return matchedLocation == '/reset-data' ? null : '/reset-data';
  }
  if (_authLocations.contains(matchedLocation)) {
    return '/today';
  }
  return null;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefreshNotifier(ref);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final signedIn = ref.read(ownerUidProvider) != null;
      final emailVerified =
          ref.read(emailVerifiedProvider).value ??
          auth.value?.emailVerified ??
          false;
      final isWiping = ref.read(currentUserProvider).value?.isWiping ?? false;
      return resolveAuthRedirect(
        matchedLocation: state.matchedLocation,
        isAuthLoading: auth.isLoading && !auth.hasValue,
        signedIn: signedIn,
        emailVerified: emailVerified,
        isWiping: isWiping,
      );
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => SplashScreen(onComplete: refresh.ping),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/jobs',
                builder: (context, state) {
                  final query = state.uri.queryParameters;
                  return JobsScreen(
                    initialTechnicianId: query['tech'],
                    initialCompanyId: query['company'],
                    initialPayment: query['payment'],
                  );
                },
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    redirect: (context, state) => Uri(
                      path: '/invoices',
                      queryParameters: state.uri.queryParameters,
                    ).toString(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        JobDetailsScreen(jobId: state.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) =>
                            SubmitJobScreen(jobId: state.pathParameters['id']),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/invoices',
                builder: (context, state) => InvoicesScreen(
                  fromDailyInvoiceId: state.uri.queryParameters['fromInvoice'],
                ),
                routes: [
                  GoRoute(
                    path: 'import',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => HistoricalImportScreen(
                      todayOnly: state.uri.queryParameters['today'] == '1',
                      initialJobType:
                          state.uri.queryParameters['type'] == 'maintenance'
                          ? JobType.maintenance
                          : JobType.installation,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/money',
                builder: (context, state) => DailyInOutScreen(
                  selectedDate: _dateFrom(state.uri.queryParameters['date']),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/billing',
                builder: (context, state) => const BillingScreen(),
                routes: [
                  GoRoute(
                    path: 'setup',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const InvoiceProfileScreen(),
                  ),
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final query = state.uri.queryParameters;
                      return InvoiceEditorScreen(
                        kind: _invoiceKindFrom(query['kind']),
                        jobId: query['job'] ?? query['jobId'],
                        draftId: query['draft'],
                        selectJobOnOpen: query['linkJob'] == 'true',
                        referenceInvoiceId: query['ref'],
                      );
                    },
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => InvoiceViewScreen(
                      invoiceId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/technicians',
        builder: (context, state) => const TechniciansScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) => TechnicianDetailScreen(
              technicianId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/companies',
        builder: (context, state) => const CompaniesScreen(),
      ),
      GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
      GoRoute(
        path: '/privacy-policy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/account-deletion',
        builder: (context, state) => const AccountDeletionInfoScreen(),
      ),
      GoRoute(
        path: '/invoice-profile',
        builder: (context, state) => const InvoiceProfileScreen(),
      ),
      GoRoute(
        path: '/payments',
        builder: (context, state) => const PaymentsScreen(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsHubScreen(),
      ),
      GoRoute(
        path: '/statement',
        redirect: (context, state) =>
            state.extra is MonthlyStatementArgs ? null : '/summary',
        builder: (context, state) {
          return MonthlyStatementScreen(
            args: state.extra as MonthlyStatementArgs,
          );
        },
      ),
      GoRoute(
        path: '/import',
        redirect: (context, state) => Uri(
          path: '/invoices/import',
          queryParameters: state.uri.queryParameters,
        ).toString(),
      ),
      GoRoute(
        path: '/installs',
        builder: (context, state) => const AcInstallationsScreen(),
      ),
      GoRoute(
        path: '/summary',
        builder: (context, state) => const MonthlySummaryScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/reset-data',
        builder: (context, state) => const ResetDataScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/update',
        builder: (context, state) => const UpdateScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Re-runs the router redirect when the auth/session providers change.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref
      ..listen(authStateProvider, (_, _) => ping())
      ..listen(emailVerifiedProvider, (_, _) => ping())
      ..listen(currentUserProvider, (_, _) => ping());
  }

  /// Also called by the splash screen once it mounts, so a synchronously
  /// restored session leaves `/splash` without waiting for a stream event.
  void ping() => notifyListeners();
}

InvoiceKind? _invoiceKindFrom(String? name) {
  if (name == null || name.isEmpty) return null;
  for (final kind in InvoiceKind.values) {
    if (kind.name == name) return kind;
  }
  return null;
}

DateTime? _dateFrom(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}
