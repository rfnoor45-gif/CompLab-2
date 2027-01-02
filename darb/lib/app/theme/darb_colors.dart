import 'package:material_ui/material_ui.dart';

/// A quiet fill and the colour that stays legible on it.
@immutable
class DarbTone {
  const DarbTone({required this.ink, required this.soft});

  final Color ink;
  final Color soft;

  static DarbTone lerp(DarbTone a, DarbTone b, double t) => DarbTone(
    ink: Color.lerp(a.ink, b.ink, t)!,
    soft: Color.lerp(a.soft, b.soft, t)!,
  );
}

/// The DARB palette by role. Widgets use these roles, never raw hex values.
///
/// Red means "the way": the one primary action on a screen, the current
/// section, the destination. It is never a large surface.
@immutable
class DarbColors extends ThemeExtension<DarbColors> {
  const DarbColors({
    required this.background,
    required this.surface,
    required this.field,
    required this.control,
    required this.line,
    required this.outline,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.onAccent,
    required this.accentTone,
    required this.neutralTone,
    required this.trafficTone,
    required this.hazardTone,
    required this.closureTone,
    required this.mapCanvas,
    required this.mapZone,
    required this.mapLine,
    required this.shadow,
    required this.scrim,
  });

  /// Warm neutrals: paper, not glare.
  static const DarbColors light = DarbColors(
    background: Color(0xFFF6F4F1),
    surface: Color(0xFFFFFFFF),
    field: Color(0xFFF1EEEA),
    control: Color(0xFFFFFFFF),
    line: Color(0xFFE7E3DD),
    outline: Color(0xFF857F77),
    ink: Color(0xFF1D1B19),
    inkMuted: Color(0xFF5F5A54),
    accent: Color(0xFFD02B2E),
    onAccent: Color(0xFFFFFFFF),
    accentTone: DarbTone(ink: Color(0xFFB3201F), soft: Color(0xFFFBE8E6)),
    neutralTone: DarbTone(ink: Color(0xFF1D1B19), soft: Color(0xFFF1EEEA)),
    trafficTone: DarbTone(ink: Color(0xFF8A4B00), soft: Color(0xFFFBEBD3)),
    hazardTone: DarbTone(ink: Color(0xFF6B5D00), soft: Color(0xFFF5EFC9)),
    closureTone: DarbTone(ink: Color(0xFF3F4A52), soft: Color(0xFFE4E8EA)),
    mapCanvas: Color(0xFFE9E5DE),
    mapZone: Color(0xFFEFECE6),
    mapLine: Color(0xFFD6D0C6),
    shadow: Color(0x2E3A2F22),
    scrim: Color(0x661D1B19),
  );

  /// Deep charcoal. Surfaces rise by getting lighter.
  static const DarbColors dark = DarbColors(
    background: Color(0xFF14161A),
    surface: Color(0xFF1C1F24),
    field: Color(0xFF272B31),
    control: Color(0xFF3B4048),
    line: Color(0xFF2C3037),
    outline: Color(0xFF7D848D),
    ink: Color(0xFFF1EFEC),
    inkMuted: Color(0xFFA9ADB3),
    accent: Color(0xFFD02B2E),
    onAccent: Color(0xFFFFFFFF),
    accentTone: DarbTone(ink: Color(0xFFFF7A74), soft: Color(0xFF3B2023)),
    neutralTone: DarbTone(ink: Color(0xFFF1EFEC), soft: Color(0xFF272B31)),
    trafficTone: DarbTone(ink: Color(0xFFF2B05E), soft: Color(0xFF38291A)),
    hazardTone: DarbTone(ink: Color(0xFFE0CF62), soft: Color(0xFF322E17)),
    closureTone: DarbTone(ink: Color(0xFFB9C4CC), soft: Color(0xFF2A3238)),
    mapCanvas: Color(0xFF181B1F),
    mapZone: Color(0xFF1D2126),
    mapLine: Color(0xFF2B3037),
    shadow: Color(0x80000000),
    scrim: Color(0x99000000),
  );

  /// Behind everything.
  final Color background;

  /// Cards, bars, panels and sheets.
  final Color surface;

  /// Fills that can be typed into or chosen from.
  final Color field;

  /// The chosen segment, raised from a [field].
  final Color control;

  /// Separators between things of the same kind.
  final Color line;

  /// Boundaries that identify a control (3:1).
  final Color outline;

  final Color ink;
  final Color inkMuted;

  /// Red as a fill under [onAccent].
  final Color accent;
  final Color onAccent;

  /// Red as text or icon, and its soft fill.
  final DarbTone accentTone;
  final DarbTone neutralTone;

  /// Report categories. Accidents use [accentTone].
  final DarbTone trafficTone;
  final DarbTone hazardTone;
  final DarbTone closureTone;

  /// The map workspace before there is a map.
  final Color mapCanvas;
  final Color mapZone;
  final Color mapLine;

  final Color shadow;
  final Color scrim;

  @override
  DarbColors copyWith() => this;

  @override
  DarbColors lerp(DarbColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    DarbTone tone(DarbTone a, DarbTone b) => DarbTone.lerp(a, b, t);
    return DarbColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      field: mix(field, other.field),
      control: mix(control, other.control),
      line: mix(line, other.line),
      outline: mix(outline, other.outline),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentTone: tone(accentTone, other.accentTone),
      neutralTone: tone(neutralTone, other.neutralTone),
      trafficTone: tone(trafficTone, other.trafficTone),
      hazardTone: tone(hazardTone, other.hazardTone),
      closureTone: tone(closureTone, other.closureTone),
      mapCanvas: mix(mapCanvas, other.mapCanvas),
      mapZone: mix(mapZone, other.mapZone),
      mapLine: mix(mapLine, other.mapLine),
      shadow: mix(shadow, other.shadow),
      scrim: mix(scrim, other.scrim),
    );
  }
}

extension DarbColorsContext on BuildContext {
  DarbColors get colors => Theme.of(this).extension<DarbColors>()!;
}
