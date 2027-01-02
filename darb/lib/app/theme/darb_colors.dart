import 'package:material_ui/material_ui.dart';

/// The DARB palette by role. Widgets use these roles, never raw hex values.
///
/// White, black and one Swiss red. Red means "the way": the primary action, the
/// current tab, the destination. It is never decoration.
@immutable
class DarbColors extends ThemeExtension<DarbColors> {
  const DarbColors({
    required this.background,
    required this.tint,
    required this.line,
    required this.outline,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.onAccent,
    required this.scrim,
  });

  static const DarbColors light = DarbColors(
    background: Color(0xFFFFFFFF),
    tint: Color(0xFFF7F7F8),
    line: Color(0xFFD9DBDD),
    outline: Color(0xFF74787B),
    ink: Color(0xFF121415),
    inkMuted: Color(0xFF55595C),
    accent: Color(0xFFE4002B),
    onAccent: Color(0xFFFFFFFF),
    scrim: Color(0x80000000),
  );

  /// The same sheet printed in negative, for driving at night.
  static const DarbColors dark = DarbColors(
    background: Color(0xFF0E0F10),
    tint: Color(0xFF212425),
    line: Color(0xFF2E3234),
    outline: Color(0xFF747B7F),
    ink: Color(0xFFF2F3F3),
    inkMuted: Color(0xFFA6ACAF),
    accent: Color(0xFFE4002B),
    onAccent: Color(0xFFFFFFFF),
    scrim: Color(0xB3000000),
  );

  /// The sheet everything is printed on. Areas are separated by lines, not by
  /// fills.
  final Color background;

  /// The one quiet fill, for what is disabled.
  final Color tint;

  /// Hairlines.
  final Color line;

  /// Boundaries that identify a control (3:1).
  final Color outline;

  /// Text, and the rule that opens a section.
  final Color ink;
  final Color inkMuted;

  /// Red as a fill. It is not used for text.
  final Color accent;
  final Color onAccent;

  final Color scrim;

  @override
  DarbColors copyWith({
    Color? background,
    Color? tint,
    Color? line,
    Color? outline,
    Color? ink,
    Color? inkMuted,
    Color? accent,
    Color? onAccent,
    Color? scrim,
  }) => DarbColors(
    background: background ?? this.background,
    tint: tint ?? this.tint,
    line: line ?? this.line,
    outline: outline ?? this.outline,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    scrim: scrim ?? this.scrim,
  );

  @override
  DarbColors lerp(DarbColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return DarbColors(
      background: mix(background, other.background),
      tint: mix(tint, other.tint),
      line: mix(line, other.line),
      outline: mix(outline, other.outline),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      scrim: mix(scrim, other.scrim),
    );
  }
}

extension DarbColorsContext on BuildContext {
  DarbColors get colors => Theme.of(this).extension<DarbColors>()!;
}
