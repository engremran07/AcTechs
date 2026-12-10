import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/companies/presentation/companies_screen.dart';
import 'package:ac_techs/features/home/presentation/today_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/billing_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_editor_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_profile_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_view_screen.dart';
import 'package:ac_techs/features/invoices/presentation/invoices_screen.dart';
import 'package:ac_techs/features/import/presentation/historical_import_screen.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_screen.dart';
import 'package:ac_techs/features/jobs/presentation/jobs_screen.dart';
import 'package:ac_techs/features/jobs/presentation/submit_job_screen.dart';
import 'package:ac_techs/features/money/presentation/ac_installations_screen.dart';
import 'package:ac_techs/features/money/presentation/daily_in_out_screen.dart';
import 'package:ac_techs/features/money/presentation/monthly_summary_screen.dart';
import 'package:ac_techs/features/payments/presentation/payments_screen.dart';
import 'package:ac_techs/features/reports/presentation/reports_hub_screen.dart';
import 'package:ac_techs/features/reports/presentation/monthly_statement_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/about_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/account_deletion_info_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/privacy_policy_screen.dart';
import 'package:ac_techs/features/settings/presentation/profile_screen.dart';
import 'package:ac_techs/features/settings/presentation/reset_data_screen.dart';
import 'package:ac_techs/features/settings/presentation/settings_screen.dart';
import 'package:ac_techs/features/technicians/presentation/technicians_screen.dart';
import 'package:ac_techs/features/technicians/presentation/technician_detail_screen.dart';
import 'package:ac_techs/features/update/presentation/update_screen.dart';
import 'package:ac_techs/routing/app_router.dart';

import 'shell_app_router_test.dart' show pumpRouterApp, sessionOverrides;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const destinations = <String, Type>{
    '/today': TodayScreen,
    '/jobs': JobsScreen,
    '/invoices': InvoicesScreen,
    '/money': DailyInOutScreen,
    '/billing': BillingScreen,
    '/technicians': TechniciansScreen,
    '/companies': CompaniesScreen,
    '/payments': PaymentsScreen,
    '/reports': ReportsHubScreen,
    '/installs': AcInstallationsScreen,
    '/summary': MonthlySummaryScreen,
    '/profile': ProfileScreen,
    '/settings': SettingsScreen,
    '/update': UpdateScreen,
    '/billing/setup': InvoiceProfileScreen,
    '/invoice-profile': InvoiceProfileScreen,
    '/about': AboutScreen,
    '/privacy-policy': PrivacyPolicyScreen,
    '/account-deletion': AccountDeletionInfoScreen,
    '/reset-data': ResetDataScreen,
  };
  const tabs = {'/today', '/jobs', '/invoices', '/money', '/billing'};
  const nestedDestinations = <String, Type>{
    '/jobs/audit-job': JobDetailsScreen,
    '/jobs/audit-job/edit': SubmitJobScreen,
    '/invoices/import': HistoricalImportScreen,
    '/billing/new': InvoiceEditorScreen,
    '/billing/audit-invoice': InvoiceViewScreen,
    '/technicians/audit-technician': TechnicianDetailScreen,
    '/statement': MonthlyStatementScreen,
  };
  const viewports = [Size(390, 844), Size(900, 1000), Size(1440, 900)];
  const locales = [Locale('en'), Locale('ur'), Locale('ar')];

  for (final destination in destinations.entries) {
    testWidgets('${destination.key} renders a usable body with empty data', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final viewport in viewports) {
        tester.view.physicalSize = viewport;
        tester.view.viewPadding = FakeViewPadding(
          bottom: viewport.width < 600 ? 24 : 0,
        );
        for (final locale in locales) {
          final container = await pumpRouterApp(
            tester,
            sessionOverrides(
              uid: 'owner-1',
              user: const UserModel(
                uid: 'owner-1',
                name: 'Owner Example',
                email: 'owner@example.com',
              ),
            ),
            locale: locale,
          );
          final router = container.read(appRouterProvider);
          if (tabs.contains(destination.key)) {
            router.go(destination.key);
          } else {
            router.push(destination.key);
          }
          await tester.pumpAndSettle();

          final screen = find.byType(destination.value);
          expect(
            screen,
            findsOneWidget,
            reason: '${destination.key} at $viewport in ${locale.languageCode}',
          );
          final scaffold = find
              .descendant(of: screen, matching: find.byType(Scaffold))
              .first;
          final body = tester.widget<Scaffold>(scaffold).body;
          expect(body, isNotNull);
          expect(
            find.descendant(
              of: find.byWidget(body!),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Text &&
                    (widget.data ?? widget.textSpan?.toPlainText() ?? '')
                        .trim()
                        .isNotEmpty,
              ),
            ),
            findsWidgets,
            reason: 'The body must contain content, not only an app bar.',
          );
          expect(
            find.descendant(of: screen, matching: find.byType(ErrorCard)),
            findsNothing,
          );
          expect(find.byType(ErrorWidget), findsNothing);
          expect(tester.takeException(), isNull);

          final navigationBar = find.byType(NavigationBar);
          if (navigationBar.evaluate().isNotEmpty) {
            final barRect = tester.getRect(navigationBar);
            final controls = find.byWidgetPredicate(
              (widget) =>
                  widget is ListTile ||
                  widget is FilledButton ||
                  widget is OutlinedButton ||
                  widget is ElevatedButton ||
                  widget is TextButton ||
                  widget is IconButton ||
                  widget is FloatingActionButton ||
                  widget is TextField ||
                  widget is TextFormField ||
                  widget is DropdownButton ||
                  widget is Checkbox ||
                  widget is Switch ||
                  widget is Radio,
            );
            for (var index = 0; index < controls.evaluate().length; index++) {
              expect(
                tester.getRect(controls.at(index)).overlaps(barRect),
                isFalse,
                reason:
                    '${destination.key} has a control under the floating bar '
                    'at $viewport in ${locale.languageCode}',
              );
            }
          }

          expect(
            tester.takeException(),
            isNull,
            reason: '${destination.key} at $viewport in ${locale.languageCode}',
          );
        }
      }
    });
  }

  for (final destination in nestedDestinations.entries) {
    testWidgets('${destination.key} renders without route or layout errors', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final viewport in viewports) {
        tester.view.physicalSize = viewport;
        tester.view.viewPadding = FakeViewPadding(
          bottom: viewport.width < 600 ? 24 : 0,
        );
        for (final locale in locales) {
          final container = await pumpRouterApp(
            tester,
            sessionOverrides(
              uid: 'owner-1',
              user: const UserModel(
                uid: 'owner-1',
                name: 'Owner Example',
                email: 'owner@example.com',
              ),
            ),
            locale: locale,
          );
          final router = container.read(appRouterProvider);
          if (destination.key == '/statement') {
            router.push(
              destination.key,
              extra: MonthlyStatementArgs(month: DateTime(2026, 6)),
            );
          } else {
            router.push(destination.key);
          }
          await tester.pumpAndSettle();

          expect(
            find.byType(destination.value),
            findsOneWidget,
            reason: '${destination.key} at $viewport in ${locale.languageCode}',
          );
          final navigationBar = find.byType(NavigationBar);
          if (navigationBar.evaluate().isNotEmpty) {
            final barRect = tester.getRect(navigationBar);
            final controls = find.byWidgetPredicate(
              (widget) =>
                  widget is ListTile ||
                  widget is FilledButton ||
                  widget is OutlinedButton ||
                  widget is ElevatedButton ||
                  widget is TextButton ||
                  widget is IconButton ||
                  widget is FloatingActionButton ||
                  widget is TextField ||
                  widget is TextFormField ||
                  widget is DropdownButton ||
                  widget is Checkbox ||
                  widget is Switch ||
                  widget is Radio,
            );
            for (var index = 0; index < controls.evaluate().length; index++) {
              expect(
                tester.getRect(controls.at(index)).overlaps(barRect),
                isFalse,
                reason:
                    '${destination.key} has a control under the floating bar '
                    'at $viewport in ${locale.languageCode}',
              );
            }
          }
          expect(
            tester.takeException(),
            isNull,
            reason: '${destination.key} at $viewport in ${locale.languageCode}',
          );
        }
      }
    });
  }
}
