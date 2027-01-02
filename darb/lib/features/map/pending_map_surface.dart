import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_surface.dart';
import 'map_surface.dart';

/// Stands where the map will be until Phase 02: the empty coordinate canvas a
/// map engine shows before its data arrives, centred on the pilot city.
///
/// Everything on it is true. The meridians and parallels are where they say, and
/// the rings are drawn at the distances they name. It shows no roads, water or
/// places, because DARB has no data for them yet, and it says so.
class PendingMapSurface implements MapSurface {
  const PendingMapSurface();

  /// Below this height the status moves to the top, away from the controls.
  static const double _lowHeight = 220;

  @override
  Widget build(BuildContext context, {required EdgeInsets obscured}) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: l10n.mapWorkspace,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final visible = obscured.deflateRect(
              Offset.zero & constraints.biggest,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: _CoordinateCanvasPainter(
                      obscured: obscured,
                      colours: context.colors,
                      city: l10n.mapCity,
                      distance: l10n.mapDistance,
                      direction: Directionality.of(context),
                      cityStyle: text.titleSmall!,
                      labelStyle: text.labelSmall!.copyWith(fontSize: 11),
                    ),
                  ),
                ),
                Padding(
                  padding: obscured + const EdgeInsets.all(DarbSpace.lg),
                  child: Align(
                    alignment: visible.height < _lowHeight
                        ? AlignmentDirectional.topStart
                        : AlignmentDirectional.bottomStart,
                    child: const _StatusPill(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  /// Keeps clear of the map controls on the other side.
  static const double _maxWidth = 240;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: _maxWidth),
    child: DarbSurface(
      radius: DarbRadius.sm,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DarbSpace.md,
          vertical: DarbSpace.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 16,
              color: context.colors.inkMuted,
            ),
            const SizedBox(width: DarbSpace.sm),
            Flexible(
              child: Text(
                context.l10n.mapStatus,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.3),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _CoordinateCanvasPainter extends CustomPainter {
  const _CoordinateCanvasPainter({
    required this.obscured,
    required this.colours,
    required this.city,
    required this.distance,
    required this.direction,
    required this.cityStyle,
    required this.labelStyle,
  });

  /// Baghdad, the pilot city.
  static const double _latitude = 33.3152;
  static const double _longitude = 44.3661;

  /// Mean length of one degree of latitude.
  static const double _kmPerDegree = 111.195;

  /// Lines every 0.025 degrees, every second one labelled.
  static const double _step = 0.025;
  static const List<int> _rings = [5, 10, 15, 20];

  final EdgeInsets obscured;
  final DarbColors colours;
  final String city;
  final String Function(int km) distance;
  final TextDirection direction;
  final TextStyle cityStyle;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(colours.mapCanvas, BlendMode.src);
    final visible = obscured.deflateRect(Offset.zero & size);
    final centre = visible.center;
    // The ten-kilometre ring fits what can be seen.
    final pxPerKm = math.max(
      math.min(visible.width, visible.height) * 0.42 / 10,
      4.0,
    );

    for (final km in _rings.reversed) {
      canvas.drawCircle(
        centre,
        km * pxPerKm,
        Paint()
          ..color = Color.lerp(
            colours.mapCanvas,
            colours.mapZone,
            // Each ring is a little lighter than the one around it.
            1 - _rings.indexOf(km) / _rings.length,
          )!,
      );
    }

    final labels = <(String, Offset)>[];
    _grid(canvas, size, visible, centre, pxPerKm, labels);

    final ring = Paint()
      ..color = colours.mapLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final km in _rings) {
      canvas.drawCircle(centre, km * pxPerKm, ring);
    }

    for (final (text, position) in labels) {
      _text(canvas, text, labelStyle, position);
    }
    for (final km in _rings) {
      final y = centre.dy + km * pxPerKm;
      if (y > visible.bottom - 72) break; // The status stands there.
      _text(
        canvas,
        distance(km),
        labelStyle,
        Offset(centre.dx, y),
        boxed: true,
      );
    }
    _city(canvas, centre);
  }

  void _grid(
    Canvas canvas,
    Size size,
    Rect visible,
    Offset centre,
    double pxPerKm,
    List<(String, Offset)> labels,
  ) {
    final minor = Paint()..color = colours.mapLine.withValues(alpha: 0.45);
    final major = Paint()..color = colours.mapLine;

    void lines({
      required double origin,
      required double pxPerDegree,
      required double low,
      required double high,
      required void Function(double offset, Paint paint) draw,
      required void Function(double offset, String label) label,
    }) {
      final first = ((origin + low / pxPerDegree) / _step).ceil();
      final last = ((origin + high / pxPerDegree) / _step).floor();
      for (var i = first; i <= last; i++) {
        final offset = (i * _step - origin) * pxPerDegree;
        draw(offset, i.isEven ? major : minor);
        if (i.isEven) label(offset, '${(i * _step).toStringAsFixed(2)}°');
      }
    }

    final isRtl = direction == TextDirection.rtl;

    lines(
      origin: _latitude,
      pxPerDegree: _kmPerDegree * pxPerKm,
      low: centre.dy - size.height,
      high: centre.dy,
      draw: (offset, paint) {
        final y = centre.dy - offset;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      },
      label: (offset, text) {
        final y = centre.dy - offset - 9;
        if (y < visible.top + 40 || y > visible.bottom - 64) return;
        labels.add((
          text,
          Offset(isRtl ? visible.right - 32 : visible.left + 32, y),
        ));
      },
    );
    lines(
      origin: _longitude,
      pxPerDegree: _kmPerDegree * math.cos(_latitude * math.pi / 180) * pxPerKm,
      low: -centre.dx,
      high: size.width - centre.dx,
      draw: (offset, paint) {
        final x = centre.dx + offset;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      },
      label: (offset, text) {
        final x = centre.dx + offset + 22;
        if (x < visible.left + 24 || x > visible.right - 24) return;
        if (visible.height < PendingMapSurface._lowHeight) return;
        labels.add((text, Offset(x, visible.top + 16)));
      },
    );
  }

  void _city(Canvas canvas, Offset centre) {
    canvas
      ..drawCircle(centre, 9, Paint()..color = colours.surface)
      ..drawCircle(centre, 5, Paint()..color = colours.ink);
    _text(canvas, city, cityStyle, centre + const Offset(0, 24));
  }

  /// Draws [text] centred on [position].
  void _text(
    Canvas canvas,
    String text,
    TextStyle style,
    Offset position, {
    bool boxed = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
    )..layout();
    final origin = position - painter.size.center(Offset.zero);
    if (boxed) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          (origin & painter.size).inflate(4),
          const Radius.circular(6),
        ),
        Paint()..color = colours.mapZone,
      );
    }
    painter
      ..paint(canvas, origin)
      ..dispose();
  }

  @override
  bool shouldRepaint(_CoordinateCanvasPainter oldDelegate) =>
      oldDelegate.obscured != obscured ||
      oldDelegate.colours != colours ||
      oldDelegate.city != city ||
      oldDelegate.direction != direction;
}
