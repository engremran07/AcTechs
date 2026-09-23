import 'package:flutter/material.dart';

class AppDrawerController {
  AppDrawerController({GlobalKey<ScaffoldState>? scaffoldKey})
    : scaffoldKey = scaffoldKey ?? GlobalKey<ScaffoldState>();

  final GlobalKey<ScaffoldState> scaffoldKey;

  bool get isOpen => scaffoldKey.currentState?.isDrawerOpen ?? false;

  void open() => scaffoldKey.currentState?.openDrawer();

  void close() => scaffoldKey.currentState?.closeDrawer();

  void toggle() {
    if (isOpen) {
      close();
    } else {
      open();
    }
  }
}

class AppDrawerScope extends InheritedWidget {
  const AppDrawerScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final AppDrawerController controller;

  static AppDrawerController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppDrawerScope>();
    assert(scope != null, 'No AppDrawerScope found in context');
    return scope!.controller;
  }

  static AppDrawerController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppDrawerScope>()
        ?.controller;
  }

  @override
  bool updateShouldNotify(AppDrawerScope oldWidget) =>
      controller != oldWidget.controller;
}
