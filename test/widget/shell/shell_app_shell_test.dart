// Intended location: test/widget/shell/app_shell_test.dart (the shell/
// directory could not be created in this environment — move when possible).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/widgets/whats_new_dialog.dart';
import 'package:ac_techs/features/invoices/presentation/billing/billing_screen.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/features/settings/presentation/profile_screen.dart';
import 'package:ac_techs/features/settings/presentation/settings_screen.dart';
import 'package:ac_techs/features/shell/presentation/app_shell.dart';
import 'package:ac_techs/features/technicians/presentation/technicians_screen.dart';
import 'package:ac_techs/routing/app_router.dart';

import 'shell_app_router_test.dart'
    show currentLocation, pumpRouterApp, sessionOverrides;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_screen.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Profile and Settings belong to the owner account menu', (
    tester,
  ) async {
    await pumpRouterApp(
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
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    final account = find.byKey(const PageStorageKey('shellAccountMenu'));
    expect(
      find.descendant(of: account, matching: find.text('Owner Example')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: account, matching: find.text('owner@example.com')),
      findsNothing,
    );
    for (final label in ['Profile', 'Settings']) {
      expect(
        find.descendant(of: account, matching: find.text(label)),
        findsOneWidget,
      );
    }
    await tester.tap(
      find.descendant(of: account, matching: find.text('Profile')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: account, matching: find.text('Settings')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('real shell shows release notes once after build installation', (
    tester,
  ) async {
    final container = await pumpRouterApp(
      tester,
      sessionOverrides(uid: 'owner-1'),
      showReleaseNotes: true,
    );
    await tester.pumpAndSettle();
    final dialog = find.byType(WhatsNewDialog);
    expect(dialog, findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppConstants.lastSeenVersionKey), isNull);
    await tester.tap(
      find.descendant(of: dialog, matching: find.byType(FilledButton)),
    );
    await tester.pumpAndSettle();
    expect(prefs.getString(AppConstants.lastSeenVersionKey), '2.11.0+135');
    container.read(appRouterProvider).go('/jobs');
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('shell renders the five tabs in the floating bar', (
    tester,
  ) async {
    final container = await pumpRouterApp(
      tester,
      sessionOverrides(uid: 'owner-1'),
    );

    expect(currentLocation(container), '/today');
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    // Scope to the bar: screens may repeat a tab word (e.g. Today's header).
    final bar = find.byType(NavigationBar);
    for (final label in ['Today', 'All Jobs', 'Ingest', 'Money', 'Invoices']) {
      expect(
        find.descendant(of: bar, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
  });

  testWidgets('tapping a tab switches the branch', (tester) async {
    final container = await pumpRouterApp(
      tester,
      sessionOverrides(uid: 'owner-1'),
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Invoices'),
      ),
    );
    await tester.pumpAndSettle();

    expect(currentLocation(container), '/billing');

    await tester.tap(find.text('All Jobs'));
    await tester.pumpAndSettle();

    expect(currentLocation(container), '/jobs');
  });

  testWidgets('customer invoice action stays clear of the floating bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = await pumpRouterApp(tester, [
      ...sessionOverrides(uid: 'owner-1'),
      recentInvoicesProvider.overrideWith(
        (ref) => Stream.value(const <InvoiceModel>[]),
      ),
    ]);
    container.read(appRouterProvider).go('/billing');
    await tester.pumpAndSettle();

    expect(find.byType(BillingScreen), findsOneWidget);
    final action = find.byKey(const ValueKey('customer-invoice-create'));
    final actionRect = tester.getRect(action);
    final floatingBarRect = tester.getRect(find.byType(NavigationBar));
    expect(action.hitTestable(), findsOneWidget);
    expect(actionRect.bottom, lessThan(floatingBarRect.top));
  });

  testWidgets('left menu replaces More and opens secondary destinations', (
    tester,
  ) async {
    final container = await pumpRouterApp(
      tester,
      sessionOverrides(uid: 'owner-1'),
    );
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    expect(find.text('Company Payments'), findsOneWidget);
    expect(find.text('Customer Invoices'), findsOneWidget);
    expect(find.text('Reconciliation'), findsNothing);
    expect(find.text('Received invoices'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Technicians'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TechniciansScreen), findsOneWidget);
    expect(find.byType(Drawer).hitTestable(), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(currentLocation(container), '/today');
  });

  testWidgets('shows floating bar after returning from job detail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final jobs = List.generate(
      12,
      (i) => JobModel(
        id: 'j$i',
        invoiceNumber: 'INV-$i',
        clientName: 'Client $i',
        date: DateTime(2026, 12, 10),
      ),
    );
    final container = await pumpRouterApp(tester, [
      ...sessionOverrides(uid: 'owner-1'),
      jobQueryRepositoryProvider.overrideWithValue(_ShellJobQueries(jobs)),
      jobDetailProvider.overrideWith(
        (ref, id) => Stream.value(jobs.firstWhere((job) => job.id == id)),
      ),
    ]);

    container.read(appRouterProvider).go('/jobs');
    await tester.pumpAndSettle();

    final bar = find.byType(NavigationBar);
    final shownTop = tester.getTopLeft(bar).dy;
    await tester.drag(find.byType(ListView).first, const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(bar).dy, greaterThan(shownTop));

    container.read(appRouterProvider).push('/jobs/j0');
    await tester.pumpAndSettle();
    expect(find.byType(JobDetailsScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(bar).dy, closeTo(shownTop, 0.5));
  });

  testWidgets('keyboard keeps the form action clear of the floating bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(bottom: 34);
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.reset);

    final container = await pumpRouterApp(
      tester,
      sessionOverrides(uid: 'owner-1'),
    );
    container.read(appRouterProvider).go('/invoices');
    await tester.pumpAndSettle();

    final bar = find.byType(NavigationBar);
    final action = find.byKey(const Key('submit-job-save'));
    final shownBarTop = tester.getTopLeft(bar).dy;
    await tester.tap(find.byKey(const Key('submit-job-invoice')));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    final barRect = tester.getRect(bar);
    final actionRect = tester.getRect(action);
    expect(
      actionRect.bottom,
      lessThanOrEqualTo(barRect.top),
      reason: 'action=$actionRect bar=$barRect',
    );
    expect(actionRect.bottom, lessThanOrEqualTo(844 - 300));

    tester.view.viewInsets = const FakeViewPadding();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(bar).dy, greaterThan(shownBarTop));

    await tester.ensureVisible(find.byKey(const Key('submit-job-notes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('submit-job-notes')));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(bar).dy, closeTo(shownBarTop, 0.5));
  });

  testWidgets('ingest save action clears the floating bar on a compact phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1107, 2400);
    tester.view.devicePixelRatio = 3;
    tester.view.viewPadding = const FakeViewPadding(bottom: 72);
    tester.view.padding = const FakeViewPadding(bottom: 72);
    addTearDown(tester.view.reset);

    final container = await pumpRouterApp(
      tester,
      sessionOverrides(uid: 'owner-1'),
    );
    container.read(appRouterProvider).go('/invoices');
    await tester.pumpAndSettle();

    final save = tester.getRect(find.byKey(const Key('submit-job-save')));
    final bar = tester.getRect(find.byType(NavigationBar));
    expect(
      find.byKey(const Key('submit-job-save')).hitTestable(),
      findsOneWidget,
    );
    expect(
      save.bottom,
      lessThanOrEqualTo(bar.top),
      reason: 'save=$save bar=$bar',
    );
  });

  testWidgets('wide layouts use a navigation rail instead of the bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRouterApp(tester, sessionOverrides(uid: 'owner-1'));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}

class _ShellJobQueries extends JobQueryRepository {
  _ShellJobQueries(this.jobs)
    : super(OwnerPaths(FakeFirebaseFirestore(), 'owner-1'));

  final List<JobModel> jobs;

  @override
  Future<JobPage> fetchPage(
    JobQuery query, {
    Object? cursor,
    int pageSize = 30,
  }) async {
    return JobPage(jobs: jobs.where(query.matches).toList());
  }
}
