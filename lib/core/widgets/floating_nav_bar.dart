import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';

class FloatingNavDestination {
  const FloatingNavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// Shown as a count badge when greater than zero.
  final int badge;
}

/// Floating, rounded, auto-hiding bottom bar around a Material 3
/// [NavigationBar]. Place it at the bottom of the shell (for example in a
/// `Stack`); it centres itself and caps its width on wide screens.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onSelected,
    required this.visible,
  }) : assert(destinations.length >= 2),
       assert(currentIndex >= 0 && currentIndex < destinations.length);

  final List<FloatingNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelected;
  final bool visible;

  static const int _maxBadge = 99;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navTheme = theme.navigationBarTheme;
    final media = MediaQuery.of(context);
    final safe = media.viewPadding;
    final reduceMotion = media.disableAnimations;
    final duration = reduceMotion ? Duration.zero : ArcticNavBar.motionDuration;

    final outerBottom = ArcticNavBar.bottomMargin + safe.bottom;
    final hiddenOffset =
        (ArcticNavBar.height + outerBottom) / ArcticNavBar.height;

    final dividerSide = BorderSide(
      color: theme.dividerTheme.color ?? theme.colorScheme.outlineVariant,
      width: theme.dividerTheme.thickness ?? 1,
    );

    final bar = Material(
      color: navTheme.backgroundColor ?? theme.colorScheme.surfaceContainerHigh,
      elevation: ArcticNavBar.elevation,
      shadowColor: theme.shadowColor,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ArcticNavBar.radius),
        side: dividerSide,
      ),
      child: NavigationBarTheme(
        data: navTheme.copyWith(
          backgroundColor: Colors.transparent,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: NavigationBar(
            height: ArcticNavBar.height,
            selectedIndex: currentIndex,
            onDestinationSelected: _handleSelected,
            destinations: [for (final d in destinations) _buildDestination(d)],
          ),
        ),
      ),
    );

    final viewportWidth = MediaQuery.sizeOf(context).width;
    final responsiveMaxWidth = viewportWidth - (2 * ArcticSpacing.xl);
    final maxBarWidth = responsiveMaxWidth < ArcticNavBar.maxWidth
        ? responsiveMaxWidth
        : ArcticNavBar.maxWidth;

    return Align(
      alignment: AlignmentDirectional.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          ArcticNavBar.horizontalMargin + safe.left,
          0,
          ArcticNavBar.horizontalMargin + safe.right,
          outerBottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxBarWidth),
          child: ExcludeFocus(
            excluding: !visible,
            child: ExcludeSemantics(
              excluding: !visible,
              child: IgnorePointer(
                ignoring: !visible,
                child: AnimatedSlide(
                  offset: visible ? Offset.zero : Offset(0, hiddenOffset),
                  duration: duration,
                  curve: ArcticNavBar.motionCurve,
                  child: AnimatedOpacity(
                    opacity: visible ? 1 : 0,
                    duration: duration,
                    curve: ArcticNavBar.motionCurve,
                    child: bar,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleSelected(int index) {
    HapticFeedback.selectionClick();
    onSelected(index);
  }

  NavigationDestination _buildDestination(FloatingNavDestination d) {
    return NavigationDestination(
      icon: _withBadge(Icon(d.icon), d.badge),
      selectedIcon: _withBadge(Icon(d.selectedIcon), d.badge),
      label: d.label,
    );
  }

  Widget _withBadge(Widget icon, int count) {
    if (count <= 0) return icon;
    final text = count > _maxBadge ? '$_maxBadge+' : '$count';
    return Badge(label: Text(text), child: icon);
  }
}
