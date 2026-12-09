import 'package:flutter/widgets.dart';

/// Centralised design tokens for the Arctic design system.
///
/// These replace scattered magic numbers for corner radii, spacing and motion
/// timings so the visual language stays consistent and is tuned in one place.
class ArcticRadius {
  ArcticRadius._();

  static const double sm = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
}

class ArcticSpacing {
  ArcticSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Floating bottom navigation bar metrics (see SOLO_MODEL_PLAN 2.3).
class ArcticNavBar {
  ArcticNavBar._();

  static const double height = 64;
  static const double horizontalMargin = 16;
  static const double bottomMargin = 12;
  static const double radius = 28;
  static const double maxWidth = 560;
  static const double elevation = 6;
  static const double minTouchTarget = 48;
  static const double fabGap = 16;
  static const double hideScrollThreshold = 24;
  static const Duration motionDuration = Duration(milliseconds: 220);
  static const Curve motionCurve = Curves.easeOutCubic;
}

class ArcticMotion {
  ArcticMotion._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve standard = Curves.easeInOut;
}
