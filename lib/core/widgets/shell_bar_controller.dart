import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';

/// Drives the floating bottom bar's visibility from the shell's scroll events.
///
/// `value` / [visible] is `true` while the bar is shown. Feed it from a
/// `NotificationListener<ScrollNotification>` placed at the shell:
/// `onNotification: controller.handleScroll`.
class ShellBarController extends ValueNotifier<bool> {
  ShellBarController() : super(true);

  double _accumulated = 0;

  bool get visible => value;

  /// Evaluates a scroll notification. Always returns `false` so the
  /// notification keeps bubbling.
  bool handleScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;

    final scrollable = metrics.maxScrollExtent > metrics.minScrollExtent;
    final atTop = metrics.pixels <= metrics.minScrollExtent;
    final atEnd = metrics.pixels >= metrics.maxScrollExtent;
    if (!scrollable || atTop || atEnd) {
      _accumulated = 0;
      forceShow();
      return false;
    }

    if (notification is! ScrollUpdateNotification) return false;
    final delta = notification.scrollDelta ?? 0;
    if (delta == 0) return false;

    if (delta < 0) {
      _accumulated = 0;
      forceShow();
      return false;
    }

    _accumulated += delta;
    if (_accumulated > ArcticNavBar.hideScrollThreshold) {
      value = false;
    }
    return false;
  }

  /// Shows the bar immediately (tab change, route return, keyboard hidden).
  void forceShow() {
    _accumulated = 0;
    value = true;
  }
}
