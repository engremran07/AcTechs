import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/companies/presentation/companies_screen.dart';
import 'package:ac_techs/features/home/presentation/today_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/billing_screen.dart';
import 'package:ac_techs/features/invoices/presentation/billing/invoice_profile_screen.dart';
import 'package:ac_techs/features/invoices/presentation/invoices_screen.dart';
import 'package:ac_techs/features/jobs/presentation/jobs_screen.dart';
import 'package:ac_techs/features/money/presentation/ac_installations_screen.dart';
import 'package:ac_techs/features/money/presentation/daily_in_out_screen.dart';
import 'package:ac_techs/features/money/presentation/monthly_summary_screen.dart';
import 'package:ac_techs/features/payments/presentation/payments_screen.dart';
import 'package:ac_techs/features/reports/presentation/reports_hub_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/about_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/account_deletion_info_screen.dart';
import 'package:ac_techs/features/settings/presentation/legal/privacy_policy_screen.dart';
import 'package:ac_techs/features/settings/presentation/profile_screen.dart';
import 'package:ac_techs/features/settings/presentation/settings_screen.dart';
import 'package:ac_techs/features/technicians/presentation/technicians_screen.dart';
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
    '/about': AboutScreen,
    '/privacy-policy': PrivacyPolicyScreen,
    '/account-deletion': AccountDeletionInfoScreen,
  };
  const tabs = {'/today', '/jobs', '/invoices', '/money', '/billing'};

  for (final destination in destinations.entries) {
    testWidgets('${destination.key} renders a usable body with empty data', (
      tester,
    ) async {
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
      );
      final router = container.read(appRouterProvider);
      if (tabs.contains(destination.key)) {
        router.go(destination.key);
      } else {
        router.push(destination.key);
      }
      await tester.pumpAndSettle();
      final screen = find.byType(destination.value);
      expect(screen, findsOneWidget);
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
    });
  }
}
