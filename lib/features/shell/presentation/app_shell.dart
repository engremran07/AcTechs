import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/widgets/floating_nav_bar.dart';
import 'package:ac_techs/core/widgets/shell_back_navigation_scope.dart';
import 'package:ac_techs/core/widgets/shell_bar_controller.dart';
import 'package:ac_techs/core/widgets/shell_insets.dart';
import 'package:ac_techs/core/widgets/shell_menu_button.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/whats_new_dialog.dart';
import 'package:ac_techs/features/shell/presentation/app_navigation_drawer.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// The single app shell: hosts the five tab branches, the floating
/// auto-hiding bottom bar (or a [NavigationRail] on wide layouts), publishes
/// [ShellInsets] to every descendant, and owns root back handling.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Width at and above which the shell switches to a start-side rail.
  static const double railBreakpoint = 840;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final ShellBarController _barController = ShellBarController();
  double _lastKeyboardInset = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_showReleaseNotes());
    });
  }

  Future<void> _showReleaseNotes() async {
    try {
      await WhatsNewChecker.checkAndShow(context);
    } on PlatformException catch (error, stack) {
      _releaseNotesFailed(error, stack);
    } on MissingPluginException catch (error, stack) {
      _releaseNotesFailed(error, stack);
    }
  }

  void _releaseNotesFailed(Object error, StackTrace stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'release notes',
      ),
    );
    if (mounted) {
      AppFeedback.error(context, message: context.l10n.whatsNewLoadFailed);
    }
  }

  GoRouter? _observedRouter;
  int? _previousRouteDepth;

  static const _shellRootPaths = {
    '/today',
    '/jobs',
    '/invoices',
    '/money',
    '/billing',
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (identical(router, _observedRouter)) return;

    _observedRouter?.routerDelegate.removeListener(
      _onRouteConfigurationChanged,
    );
    _observedRouter = router;
    _previousRouteDepth =
        router.routerDelegate.currentConfiguration.matches.length;
    router.routerDelegate.addListener(_onRouteConfigurationChanged);
  }

  void _onRouteConfigurationChanged() {
    final router = _observedRouter;
    if (router == null) return;

    final configuration = router.routerDelegate.currentConfiguration;
    final currentPath = configuration.uri.path;
    final currentDepth = configuration.matches.length;
    final previousDepth = _previousRouteDepth;
    _previousRouteDepth = currentDepth;

    if (previousDepth != null &&
        currentDepth < previousDepth &&
        _shellRootPaths.contains(currentPath)) {
      _barController.forceShow();
    }
  }

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationShell.currentIndex !=
        widget.navigationShell.currentIndex) {
      _barController.forceShow();
    }
  }

  @override
  void dispose() {
    _observedRouter?.routerDelegate.removeListener(
      _onRouteConfigurationChanged,
    );
    _barController.dispose();
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
    _barController.forceShow();
  }

  List<FloatingNavDestination> _destinations(BuildContext context) {
    final l10n = context.l10n;
    return [
      FloatingNavDestination(
        icon: Icons.today_outlined,
        selectedIcon: Icons.today,
        label: l10n.today,
      ),
      FloatingNavDestination(
        icon: Icons.work_outline,
        selectedIcon: Icons.work,
        label: l10n.allJobs,
      ),
      FloatingNavDestination(
        icon: Icons.receipt_long_outlined,
        selectedIcon: Icons.receipt_long,
        label: l10n.shellTabIngest,
      ),
      FloatingNavDestination(
        icon: Icons.account_balance_wallet_outlined,
        selectedIcon: Icons.account_balance_wallet,
        label: l10n.shellTabMoney,
      ),
      FloatingNavDestination(
        icon: Icons.request_quote_outlined,
        selectedIcon: Icons.request_quote,
        label: l10n.shellCustomerInvoicesTab,
      ),
    ];
  }

  void _trackKeyboard(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    if (keyboardInset == 0 && _lastKeyboardInset > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _barController.forceShow();
      });
    }
    _lastKeyboardInset = keyboardInset;
  }

  @override
  Widget build(BuildContext context) {
    _trackKeyboard(context);

    final shell = widget.navigationShell;
    final useRail = MediaQuery.sizeOf(context).width >= AppShell.railBreakpoint;
    final destinations = _destinations(context);

    final content = ShellMenuScope(
      openMenu: () => _scaffoldKey.currentState!.openDrawer(),
      child: ShellInsets(
        bottomInset: useRail ? 0 : ShellInsets.barExtent(context),
        child: NotificationListener<ScrollNotification>(
          onNotification: _barController.handleScroll,
          child: shell,
        ),
      ),
    );

    final Widget body;
    if (useRail) {
      body = Row(
        children: [
          _ShellRail(
            destinations: destinations,
            currentIndex: shell.currentIndex,
            onSelected: _onDestinationSelected,
          ),
          const VerticalDivider(width: 1),
          Expanded(child: content),
        ],
      );
    } else {
      body = Stack(
        children: [
          Positioned.fill(child: content),
          ValueListenableBuilder<bool>(
            valueListenable: _barController,
            builder: (context, visible, _) => FloatingNavBar(
              destinations: destinations,
              currentIndex: shell.currentIndex,
              onSelected: _onDestinationSelected,
              visible: visible,
            ),
          ),
        ],
      );
    }

    return ShellBackNavigationScope(
      isHome: shell.currentIndex == 0,
      homeRoute: '/today',
      child: Scaffold(
        key: _scaffoldKey,
        drawer: ShellInsets(
          bottomInset: useRail ? 0 : ShellInsets.barExtent(context),
          child: const AppNavigationDrawer(),
        ),
        body: body,
      ),
    );
  }
}

class _ShellRail extends StatelessWidget {
  const _ShellRail({
    required this.destinations,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<FloatingNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: NavigationRail(
        selectedIndex: currentIndex,
        onDestinationSelected: onSelected,
        labelType: NavigationRailLabelType.all,
        destinations: [
          for (final destination in destinations)
            NavigationRailDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: Text(destination.label),
            ),
        ],
      ),
    );
  }
}
