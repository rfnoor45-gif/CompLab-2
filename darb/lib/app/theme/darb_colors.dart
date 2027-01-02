import 'package:material_ui/material_ui.dart';

/// The DARB palette by role. Widgets use these roles, never raw hex values.
///
/// Red means "the way": the primary action, the current tab, the destination.
/// It is never decoration, and never an error state on its own.
@immutable
class DarbColors extends ThemeExtension<DarbColors> {
  const DarbColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.line,
    required this.outline,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.onAccent,
    required this.accentInk,
    required this.scrim,
  });

  static const DarbColors dark = DarbColors(
    background: Color(0xFF0E0F10),
    surface: Color(0xFF17191A),
    surfaceRaised: Color(0xFF212425),
    line: Color(0xFF2E3234),
    outline: Color(0xFF747B7F),
    ink: Color(0xFFF2F3F3),
    inkMuted: Color(0xFFA6ACAF),
    accent: Color(0xFFD92B26),
    onAccent: Color(0xFFFFFFFF),
    accentInk: Color(0xFFFF6A61),
    scrim: Color(0xB3000000),
  );

  static const DarbColors light = DarbColors(
    background: Color(0xFFF1F2F2),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFE6E8E9),
    line: Color(0xFFD3D7D9),
    outline: Color(0xFF7B8387),
    ink: Color(0xFF121415),
    inkMuted: Color(0xFF50575B),
    accent: Color(0xFFD92B26),
    onAccent: Color(0xFFFFFFFF),
    accentInk: Color(0xFFB81F1B),
    scrim: Color(0x80000000),
  );

  /// Behind everything.
  final Color background;

  /// Panels, cards, bars.
  final Color surface;

  /// Pressed, selected and input fills.
  final Color surfaceRaised;

  /// Decorative hairlines.
  final Color line;

  /// Boundaries that identify a control (3:1 against every surface).
  final Color outline;

  final Color ink;
  final Color inkMuted;

  /// Red as a fill.
  final Color accent;
  final Color onAccent;

  /// Red as text or a small icon, adjusted for legibility.
  final Color accentInk;

  final Color scrim;

  @override
  DarbColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? line,
    Color? outline,
    Color? ink,
    Color? inkMuted,
    Color? accent,
    Color? onAccent,
    Color? accentInk,
    Color? scrim,
  }) => DarbColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    line: line ?? this.line,
    outline: outline ?? this.outline,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentInk: accentInk ?? this.accentInk,
    scrim: scrim ?? this.scrim,
  );

  @override
  DarbColors lerp(DarbColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return DarbColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceRaised: mix(surfaceRaised, other.surfaceRaised),
      line: mix(line, other.line),
      outline: mix(outline, other.outline),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentInk: mix(accentInk, other.accentInk),
      scrim: mix(scrim, other.scrim),
    );
  }
}

extension DarbColorsContext on BuildContext {
  DarbColors get colors => Theme.of(this).extension<DarbColors>()!;
}
