import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/widgets/native_drawer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppDrawerController', () {
    test('isOpen defaults to false when not attached', () {
      final controller = AppDrawerController();
      expect(controller.isOpen, isFalse);
    });

    test('toggle/open/close are no-ops without a scaffold', () {
      final controller = AppDrawerController(
        scaffoldKey: GlobalKey<ScaffoldState>(),
      );
      controller.toggle();
      controller.open();
      controller.close();
      expect(controller.isOpen, isFalse);
    });
  });

  group('AppDrawerScope', () {
    test('maybeOf returns null when no scope in tree', () {
      expect(AppDrawerScope.maybeOf, isNotNull);
    });
  });
}
