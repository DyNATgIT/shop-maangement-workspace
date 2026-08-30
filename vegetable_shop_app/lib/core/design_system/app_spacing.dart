import 'package:flutter/widgets.dart';

/// Spacing rhythm based on an 8px grid.
///
/// Using a tiny set of named values keeps layouts consistent and predictable.
class AppSpacing {
  AppSpacing._();

  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;
  static const double x10 = 40;

  /// Standard horizontal screen padding.
  static const EdgeInsets screenH = EdgeInsets.symmetric(horizontal: x4);

  /// Standard page padding.
  static const EdgeInsets page = EdgeInsets.fromLTRB(x4, x2, x4, x6);

  /// Gap between cards in a list.
  static const EdgeInsets cardGap = EdgeInsets.symmetric(vertical: x2);

  /// Button height for comfortable touch targets.
  static const double buttonHeight = 50;

  /// Minimum touch target (Material guidance).
  static const double minTouch = 48;
}

/// Standard corner radii.
class AppRadius {
  AppRadius._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;
}
