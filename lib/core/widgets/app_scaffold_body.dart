import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/widgets/shell_insets.dart';

/// Applies the shell's bottom clearance to a screen body so content is never
/// covered by the floating navigation bar.
///
/// For `ListView` / `CustomScrollView` screens, keep content scrolling under
/// the bar: pass `includeBottomInset: false` here and give the scrollable
/// `padding: AppScaffoldBody.listPadding(context)`.
class AppScaffoldBody extends StatelessWidget {
  const AppScaffoldBody({
    super.key,
    required this.child,
    this.includeBottomInset = true,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final bool includeBottomInset;
  final EdgeInsets padding;

  /// Padding for a scrollable: [padding] plus the bottom inset.
  static EdgeInsets listPadding(
    BuildContext context, {
    EdgeInsets padding = EdgeInsets.zero,
  }) {
    return padding.copyWith(
      bottom: padding.bottom + ShellInsets.of(context).bottomInset,
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolved = includeBottomInset
        ? listPadding(context, padding: padding)
        : padding;
    if (resolved == EdgeInsets.zero) return child;
    return Padding(padding: resolved, child: child);
  }
}

/// Lifts a floating action button above the floating navigation bar at the
/// end (RTL-aware) edge.
class ShellFabLocation extends FloatingActionButtonLocation {
  const ShellFabLocation(this.bottomInset);

  /// Reads the inset from the nearest [ShellInsets] (0 without a shell).
  factory ShellFabLocation.of(BuildContext context) {
    return ShellFabLocation(ShellInsets.of(context).bottomInset);
  }

  final double bottomInset;

  static const double _margin = 16;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final fabSize = scaffoldGeometry.floatingActionButtonSize;
    final insets = scaffoldGeometry.minInsets;
    final fabX = switch (scaffoldGeometry.textDirection) {
      TextDirection.rtl => insets.left + _margin,
      TextDirection.ltr =>
        scaffoldGeometry.scaffoldSize.width -
            fabSize.width -
            _margin -
            insets.right,
    };

    final contentBottom = scaffoldGeometry.contentBottom;
    final bottomContentHeight =
        scaffoldGeometry.scaffoldSize.height - contentBottom;
    final defaultLift =
        scaffoldGeometry.minViewPadding.bottom - bottomContentHeight + _margin;
    final lift = bottomInset > 0
        ? bottomInset + _margin
        : defaultLift > _margin
        ? defaultLift
        : _margin;

    var fabY = contentBottom - fabSize.height - lift;
    final snackBarHeight = scaffoldGeometry.snackBarSize.height;
    if (snackBarHeight > 0) {
      final aboveSnackBar =
          contentBottom - snackBarHeight - fabSize.height - _margin;
      if (aboveSnackBar < fabY) fabY = aboveSnackBar;
    }
    final bottomSheetHeight = scaffoldGeometry.bottomSheetSize.height;
    if (bottomSheetHeight > 0) {
      final aboveSheet = contentBottom - bottomSheetHeight - fabSize.height / 2;
      if (aboveSheet < fabY) fabY = aboveSheet;
    }
    return Offset(fabX, fabY);
  }

  @override
  bool operator ==(Object other) =>
      other is ShellFabLocation && other.bottomInset == bottomInset;

  @override
  int get hashCode => Object.hash(ShellFabLocation, bottomInset);

  @override
  String toString() => 'ShellFabLocation($bottomInset)';
}
