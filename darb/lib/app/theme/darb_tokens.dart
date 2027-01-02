import 'package:flutter/widgets.dart';

/// Spacing on a 4-point grid.
abstract final class DarbSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Corners are nearly square. Only sheets, which slide over content, go larger.
abstract final class DarbRadius {
  static const double control = 4;
  static const double sheet = 12;
}

abstract final class DarbSize {
  /// Minimum touch target. Larger than the platform minimum because DARB is
  /// used in a moving car.
  static const double touch = 52;
  static const double icon = 24;
  static const double iconSmall = 20;
  static const double hairline = 1;

  /// Thickness of the red "route" segment that marks the current tab.
  static const double route = 3;

  /// Longest comfortable line for text pages.
  static const double pageWidth = 640;
  static const double sidePanelWidth = 380;
}

/// Window widths at which the layout changes.
abstract final class DarbBreakpoint {
  /// From here the navigation bar becomes a side rail.
  static const double rail = 720;
}

abstract final class DarbMotion {
  static const Duration quick = Duration(milliseconds: 140);
  static const Duration standard = Duration(milliseconds: 240);

  /// One pass of the loading mark along its road.
  static const Duration loader = Duration(milliseconds: 1400);

  static const Curve curve = Cubic(0.2, 0, 0, 1);
}

extension DarbMotionContext on BuildContext {
  /// [duration], or zero when the person has asked the system for less motion.
  Duration motion(Duration duration) =>
      MediaQuery.disableAnimationsOf(this) ? Duration.zero : duration;
}
