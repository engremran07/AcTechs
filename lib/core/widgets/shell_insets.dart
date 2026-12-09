import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';

/// Publishes the bottom clearance reserved by the floating navigation bar.
///
/// The value is stable: it does not change when the bar hides, so list and
/// form layouts never jump. It is `0` when no bar is mounted (rail layouts).
class ShellInsets extends InheritedWidget {
  const ShellInsets({
    super.key,
    required this.bottomInset,
    required super.child,
  });

  final double bottomInset;

  /// Bar height + bottom margin + the device's bottom safe area.
  ///
  /// Read it from a context whose [MediaQuery] still carries the safe area,
  /// the same one the `FloatingNavBar` is built under.
  static double barExtent(BuildContext context) {
    return ArcticNavBar.height +
        ArcticNavBar.bottomMargin +
        MediaQuery.viewPaddingOf(context).bottom;
  }

  static ShellInsets? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShellInsets>();
  }

  /// Returns the nearest [ShellInsets], or a zero-inset fallback when no
  /// shell ancestor exists (for example in isolated tests or pushed routes).
  static ShellInsets of(BuildContext context) {
    return maybeOf(context) ??
        const ShellInsets(bottomInset: 0, child: SizedBox.shrink());
  }

  @override
  bool updateShouldNotify(ShellInsets oldWidget) {
    return bottomInset != oldWidget.bottomInset;
  }
}
