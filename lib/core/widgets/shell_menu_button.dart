import 'package:material_ui/material_ui.dart';

/// Opens the one shell drawer from a nested tab scaffold.
class ShellMenuButton extends StatelessWidget {
  const ShellMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final menu = context.dependOnInheritedWidgetOfExactType<ShellMenuScope>();
    return IconButton(
      tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
      icon: const Icon(Icons.menu_rounded),
      onPressed: menu?.openMenu,
    );
  }
}

class ShellMenuScope extends InheritedWidget {
  const ShellMenuScope({
    super.key,
    required this.openMenu,
    required super.child,
  });

  final VoidCallback openMenu;

  @override
  bool updateShouldNotify(ShellMenuScope oldWidget) =>
      openMenu != oldWidget.openMenu;
}
