import 'package:flutter/widgets.dart';

/// Spacing on a 4-point grid.
abstract final class DarbSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;

  /// Page margin, and padding inside surfaces.
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii. An element inside another takes the next smaller one, so that
/// both corners look concentric.
abstract final class DarbRadius {
  /// Icon tiles and small fills.
  static const double sm = 8;

  /// Buttons, fields and map controls.
  static const double md = 12;

  /// Groups of rows.
  static const double lg = 16;

  /// Sheets.
  static const double xl = 24;
}

/// How far a surface stands above what is behind it.
enum DarbElevation {
  /// On the page.
  flat,

  /// Over the map.
  floating,

  /// A sheet, whose shadow falls upwards.
  sheet;

  List<BoxShadow> shadows(Color colour) => switch (this) {
    flat => const [],
    floating => [
      BoxShadow(
        color: colour,
        blurRadius: 16,
        spreadRadius: -4,
        offset: const Offset(0, 4),
      ),
    ],
    sheet => [
      BoxShadow(
        color: colour,
        blurRadius: 28,
        spreadRadius: -6,
        offset: const Offset(0, -4),
      ),
    ],
  };
}

abstract final class DarbSize {
  /// The main control on a screen. Larger than the platform minimum because
  /// DARB is used in a moving car.
  static const double touch = 56;

  /// Every other control.
  static const double touchCompact = 48;

  static const double icon = 24;
  static const double iconSmall = 20;
  static const double iconTile = 44;
  static const double hairline = 1;

  static const double pageWidth = 640;
  static const double sidePanelWidth = 380;
  static const double railWidth = 88;
}

abstract final class DarbBreakpoint {
  /// From this window width the navigation bar becomes a side rail.
  static const double rail = 720;

  /// From this text size, things set side by side are set below each other.
  static const double stackedTextScale = 1.4;
}

abstract final class DarbMotion {
  /// Feedback and fades.
  static const Duration quick = Duration(milliseconds: 140);

  /// Anything that travels.
  static const Duration standard = Duration(milliseconds: 260);

  /// One pass of the loading mark along its road.
  static const Duration loader = Duration(milliseconds: 1400);

  static const Curve curve = Cubic(0.2, 0, 0, 1);

  /// How far a control gives way under a finger.
  static const double pressedScale = 0.98;
}

extension DarbMetricsContext on BuildContext {
  /// [duration], or zero when the person has asked the system for less motion.
  Duration motion(Duration duration) =>
      MediaQuery.disableAnimationsOf(this) ? Duration.zero : duration;

  /// True when text is set too large for two things to share a line.
  bool get stacksForText =>
      MediaQuery.textScalerOf(this).scale(100) >=
      DarbBreakpoint.stackedTextScale * 100;
}
