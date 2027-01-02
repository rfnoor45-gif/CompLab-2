import 'package:flutter/widgets.dart';

/// Spacing on a 4-point grid.
abstract final class DarbSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;

  /// Also the page margin: text, rules and controls all start here.
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// There is no corner radius: every corner in DARB is square.
abstract final class DarbSize {
  /// Minimum touch target. Larger than the platform minimum because DARB is
  /// used in a moving car.
  static const double touch = 52;
  static const double icon = 24;
  static const double iconSmall = 20;

  /// Separates things of the same kind.
  static const double hairline = 1;

  /// Opens a section.
  static const double rule = 2;

  /// Thickness of the red "route" segment that marks the current tab.
  static const double route = 4;

  static const double pageWidth = 880;
  static const double sheetWidth = 640;
  static const double sidePanelWidth = 380;
}

/// Window widths at which the layout changes.
abstract final class DarbBreakpoint {
  /// From here the navigation bar becomes a side rail.
  static const double rail = 720;

  /// From here a section sets its title beside its content.
  static const double section = 600;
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
