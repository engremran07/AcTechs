import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/responsive.dart';
import 'package:ac_techs/core/widgets/widgets.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  final _drawerController = AppDrawerController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) WhatsNewChecker.checkAndShow(context);
    });
  }

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/admin/approvals')) return 1;
    if (location.startsWith('/admin/analytics')) return 2;
    if (location.startsWith('/admin/team')) return 3;
    if (location.startsWith('/admin/all-jobs')) return 4;
    if (location.startsWith('/admin/companies')) return 5;
    if (location.startsWith('/admin/import')) return 6;
    if (location.startsWith('/admin/daily-assignments')) return 7;
    if (location.startsWith('/admin/settlements')) return 8;
    if (location.startsWith('/admin/received-invoices')) return 9;
    if (location.startsWith('/admin/reconcile')) return 10;
    if (location.startsWith('/admin/jobs/shared')) return -1;
    if (location.startsWith('/admin/statement')) return -1;
    if (location.startsWith('/admin/settings')) return 13;
    if (location.startsWith('/admin/flush')) return 14;
    if (location.startsWith('/admin/submit')) return -1;
    if (location.startsWith('/admin/jobs/filter/')) return -1;
    if (location.startsWith('/admin/job/')) return -1;
    return 0;
  }

  void _desktopNavigateTo(int index) {
    switch (index) {
      case 0:
        context.go('/admin');
      case 1:
        context.go('/admin/approvals');
      case 2:
        context.go('/admin/analytics');
      case 3:
        context.go('/admin/team');
      case 4:
        context.push('/admin/all-jobs');
      case 5:
        context.push('/admin/companies');
      case 6:
        context.push('/admin/import');
      case 7:
        context.push('/admin/daily-assignments');
      case 8:
        context.push('/admin/settlements');
      case 9:
        context.push('/admin/received-invoices');
      case 10:
        context.push('/admin/reconcile');
      case 11:
        context.push('/admin/jobs/shared');
      case 12:
        context.push('/admin/statement');
      case 13:
        context.push('/admin/settings');
      case 14:
        context.push('/admin/flush');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final idx = _currentIndex(context);
    final isSupervisor =
        ref.watch(currentUserProvider).value?.isSupervisor == true;
    final isHome = isSupervisor ? idx == 8 : idx == 0;
    final isDesktop = kIsWeb && Responsive.isDesktop(context);

    final mainContent = ShellBackNavigationScope(
      isHome: isHome,
      homeRoute: isSupervisor ? '/admin/daily-assignments' : '/admin',
      child: Scaffold(
        key: _drawerController.scaffoldKey,
        drawer: const Drawer(child: DrawerMenuContent(isAdmin: true)),
        body: ResponsiveBody(padding: EdgeInsets.zero, child: widget.child),
        bottomNavigationBar: isDesktop
            ? null
            : Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(
                        context,
                      ).dividerColor.withValues(alpha: 0.6),
                      width: 0.5,
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: idx >= 0 && idx <= 3 ? idx : 0,
                  onDestinationSelected: (index) {
                    final current = idx;
                    if (current == index) {
                      HapticFeedback.selectionClick();
                      return;
                    }
                    switch (index) {
                      case 0:
                        context.go('/admin');
                      case 1:
                        context.go('/admin/approvals');
                      case 2:
                        context.go('/admin/analytics');
                      case 3:
                        context.go('/admin/team');
                    }
                  },
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.dashboard_outlined),
                      selectedIcon: const Icon(Icons.dashboard_rounded),
                      label: l.dashboard,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.pending_actions_outlined),
                      selectedIcon: const Icon(Icons.pending_actions_rounded),
                      label: l.approvals,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.analytics_outlined),
                      selectedIcon: const Icon(Icons.analytics_rounded),
                      label: l.analytics,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.people_outline_rounded),
                      selectedIcon: const Icon(Icons.people_rounded),
                      label: l.team,
                    ),
                  ],
                ),
              ),
      ),
    );

    if (isDesktop) {
      if (isSupervisor) {
        return AppDrawerScope(
          controller: _drawerController,
          child: mainContent,
        );
      }
      // Desktop: NavigationDrawer with all admin operational routes
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 280,
              child: NavigationDrawer(
                selectedIndex: idx < 0 ? 0 : idx,
                onDestinationSelected: _desktopNavigateTo,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 24, 16, 16),
                    child: Text(
                      l.appName,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const Divider(),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.dashboard_outlined),
                    selectedIcon: const Icon(Icons.dashboard_rounded),
                    label: Text(l.dashboard),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.pending_actions_outlined),
                    selectedIcon: const Icon(Icons.pending_actions_rounded),
                    label: Text(l.approvals),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.analytics_outlined),
                    selectedIcon: const Icon(Icons.analytics_rounded),
                    label: Text(l.analytics),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.people_outline_rounded),
                    selectedIcon: const Icon(Icons.people_rounded),
                    label: Text(l.team),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(28, 8, 16, 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l.jobs,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.list_alt_outlined),
                    selectedIcon: const Icon(Icons.list_alt_rounded),
                    label: Text(l.allJobs),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.business_outlined),
                    selectedIcon: const Icon(Icons.business_rounded),
                    label: Text(l.companies),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.upload_file_outlined),
                    selectedIcon: const Icon(Icons.upload_file_rounded),
                    label: Text(l.importHistoryData),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.assignment_turned_in_outlined),
                    selectedIcon: const Icon(
                      Icons.assignment_turned_in_rounded,
                    ),
                    label: Text(l.dailyDispatchTitle),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.receipt_long_outlined),
                    selectedIcon: const Icon(Icons.receipt_long_rounded),
                    label: Text(l.settlements),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.fact_check_outlined),
                    selectedIcon: const Icon(Icons.fact_check_rounded),
                    label: Text(l.reconcileInvoices),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.assignment_turned_in_outlined),
                    selectedIcon: const Icon(
                      Icons.assignment_turned_in_rounded,
                    ),
                    label: Text(l.reconciliation),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.groups_2_outlined),
                    selectedIcon: const Icon(Icons.groups_2_rounded),
                    label: Text(l.sharedInstallReport),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.calendar_month_outlined),
                    selectedIcon: const Icon(Icons.calendar_month_rounded),
                    label: Text(l.monthlyStatement),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(28, 8, 16, 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l.settings,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.settings_outlined),
                    selectedIcon: const Icon(Icons.settings_rounded),
                    label: Text(l.settings),
                  ),
                  NavigationDrawerDestination(
                    icon: const Icon(Icons.delete_sweep_outlined),
                    selectedIcon: const Icon(Icons.delete_sweep_rounded),
                    label: Text(l.flushDatabase),
                  ),
                ],
              ),
            ),
            const VerticalDivider(thickness: 0.5, width: 1),
            Expanded(child: mainContent),
          ],
        ),
      );
    }

    return AppDrawerScope(controller: _drawerController, child: mainContent);
  }
}
