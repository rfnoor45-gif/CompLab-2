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
/// Two rules carry the identity:
///
/// * [solid] is the one heavy element on a screen: what to do next.
/// * [accent], the DARB red, means "the way": the destination, the section you
///   are in, and the end of the road in the logo. It is never a button.
@immutable
class DarbColors extends ThemeExtension<DarbColors> {
  const DarbColors({
    required this.page,
    required this.surface,
    required this.field,
    required this.line,
    required this.outline,
    required this.ink,
    required this.inkMuted,
    required this.solid,
    required this.onSolid,
    required this.accent,
    required this.accidentTone,
    required this.trafficTone,
    required this.hazardTone,
    required this.closureTone,
    required this.mapLand,
    required this.mapRoad,
    required this.mapEdge,
    required this.mapLane,
    required this.shadow,
    required this.scrim,
  });

  /// Warm white, like good map paper.
  static const DarbColors light = DarbColors(
    page: Color(0xFFF4F1EC),
    surface: Color(0xFFFFFFFF),
    field: Color(0xFFEFEBE4),
    line: Color(0xFFE2DCD2),
    outline: Color(0xFF847D73),
    ink: Color(0xFF1A1A19),
    inkMuted: Color(0xFF5C5852),
    solid: Color(0xFF1A1A19),
    onSolid: Color(0xFFF7F5F1),
    accent: Color(0xFFD8232A),
    accidentTone: DarbTone(ink: Color(0xFFB31B22), soft: Color(0xFFFBE7E5)),
    trafficTone: DarbTone(ink: Color(0xFF8A4B00), soft: Color(0xFFFBEBD3)),
    hazardTone: DarbTone(ink: Color(0xFF6B5D00), soft: Color(0xFFF4EEC6)),
    closureTone: DarbTone(ink: Color(0xFF3F4A52), soft: Color(0xFFE3E7E9)),
    mapLand: Color(0xFFE4DED3),
    mapRoad: Color(0xFFFBF9F6),
    mapEdge: Color(0xFFCFC7BA),
    mapLane: Color(0xFFDDD6CA),
    shadow: Color(0x33403626),
    scrim: Color(0x731A1A19),
  );

  /// Graphite. Surfaces rise by getting lighter, and nothing is pure white: it
  /// would dazzle at night.
  static const DarbColors dark = DarbColors(
    page: Color(0xFF111213),
    surface: Color(0xFF191B1C),
    field: Color(0xFF26292B),
    line: Color(0xFF2D3032),
    outline: Color(0xFF7C7F80),
    ink: Color(0xFFEFEDE8),
    inkMuted: Color(0xFFA8A6A1),
    solid: Color(0xFFE2DFD8),
    onSolid: Color(0xFF151617),
    accent: Color(0xFFD8232A),
    accidentTone: DarbTone(ink: Color(0xFFFF7C76), soft: Color(0xFF3A2022)),
    trafficTone: DarbTone(ink: Color(0xFFF2B05E), soft: Color(0xFF37291A)),
    hazardTone: DarbTone(ink: Color(0xFFDFCE62), soft: Color(0xFF322E18)),
    closureTone: DarbTone(ink: Color(0xFFB9C4CC), soft: Color(0xFF2A3136)),
    mapLand: Color(0xFF141617),
    mapRoad: Color(0xFF232729),
    mapEdge: Color(0xFF0A0B0C),
    mapLane: Color(0xFF363B3E),
    shadow: Color(0x8C000000),
    scrim: Color(0xA6000000),
  );

  /// Behind everything.
  final Color page;

  /// Groups, bars and sheets.
  final Color surface;

  /// Quiet fills inside a surface.
  final Color field;

  /// Separators between things of the same kind.
  final Color line;

  /// Boundaries that identify a control (3:1).
  final Color outline;

  final Color ink;
  final Color inkMuted;

  /// The one heavy element on a screen.
  final Color solid;
  final Color onSolid;

  /// The way.
  final Color accent;

  /// Report categories.
  final DarbTone accidentTone;
  final DarbTone trafficTone;
  final DarbTone hazardTone;
  final DarbTone closureTone;

  /// Ground, road, kerb and lane marking. They colour the artwork that stands
  /// in for the map, and are the starting point for the Phase 02 map style.
  final Color mapLand;
  final Color mapRoad;
  final Color mapEdge;
  final Color mapLane;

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
      page: mix(page, other.page),
      surface: mix(surface, other.surface),
      field: mix(field, other.field),
      line: mix(line, other.line),
      outline: mix(outline, other.outline),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      solid: mix(solid, other.solid),
      onSolid: mix(onSolid, other.onSolid),
      accent: mix(accent, other.accent),
      accidentTone: tone(accidentTone, other.accidentTone),
      trafficTone: tone(trafficTone, other.trafficTone),
      hazardTone: tone(hazardTone, other.hazardTone),
      closureTone: tone(closureTone, other.closureTone),
      mapLand: mix(mapLand, other.mapLand),
      mapRoad: mix(mapRoad, other.mapRoad),
      mapEdge: mix(mapEdge, other.mapEdge),
      mapLane: mix(mapLane, other.mapLane),
      shadow: mix(shadow, other.shadow),
      scrim: mix(scrim, other.scrim),
    );
  }
}

extension DarbColorsContext on BuildContext {
  DarbColors get colors => Theme.of(this).extension<DarbColors>()!;
}
