import 'package:flutter/widgets.dart';

/// Spacing scale (4-pt grid). Use these instead of literal numbers so
/// spacing stays consistent across screens.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Horizontal padding of page content.
  static const double page = 28;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;

  static const smAll = BorderRadius.all(Radius.circular(sm));
  static const mdAll = BorderRadius.all(Radius.circular(md));
  static const lgAll = BorderRadius.all(Radius.circular(lg));
  static const xlAll = BorderRadius.all(Radius.circular(xl));
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 120);
  static const medium = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 320);
  static const Curve curve = Curves.easeOutCubic;
}

/// Window-width breakpoints for the desktop layout.
abstract final class AppBreakpoints {
  /// Below this the sidebar collapses to icons automatically.
  static const double sidebarAutoCollapse = 1180;
}

abstract final class AppSizes {
  static const double sidebarExpanded = 280;
  static const double sidebarCollapsed = 76;
  static const double topBarHeight = 64;
}
