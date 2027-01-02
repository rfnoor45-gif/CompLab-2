import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import 'map_surface.dart';

/// Stands where the map will be until Phase 02: one road, drawn large, taking
/// the same bend as the road in the logo, and a line that says what is missing.
///
/// It is an illustration and can't be mistaken for anything else. It has no
/// places, coordinates, distances or position, because DARB knows none yet.
class PendingMapSurface implements MapSurface {
  const PendingMapSurface();

  /// Below this much free height the sheet is all that matters.
  static const double _leastHeight = 96;

  /// Width left to the map controls beside the caption.
  static const double _controlsWidth = 184;

  @override
  Widget build(
    BuildContext context, {
    required ValueListenable<EdgeInsets> obscured,
  }) => LayoutBuilder(
    builder: (context, constraints) => Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _RoadPainter(
              obscured: obscured,
              colours: context.colors,
              mirrored: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
        ValueListenableBuilder(
          valueListenable: obscured,
          builder: (context, insets, caption) {
            final free = constraints.maxHeight - insets.vertical;
            return Padding(
              // Never more than there is, while the sheet covers everything.
              padding: free > 0 ? insets : EdgeInsets.zero,
              child: AnimatedOpacity(
                duration: context.motion(DarbMotion.quick),
                opacity: free < _leastHeight ? 0 : 1,
                child: caption,
              ),
            );
          },
          child: const Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                DarbSpace.lg,
                0,
                _controlsWidth,
                DarbSpace.lg,
              ),
              child: _Caption(),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Caption extends StatelessWidget {
  const _Caption();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.mapTitle, style: text.titleSmall),
            Text(l10n.mapStatus, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// A road that comes in at the top, bends, and leaves at the far side. It grows
/// and shrinks with the part of the map that can be seen.
class _RoadPainter extends CustomPainter {
  _RoadPainter({
    required this.obscured,
    required this.colours,
    required this.mirrored,
  }) : super(repaint: obscured);

  /// Kept clear at the start, where the logo lies over the map on phones.
  static const double _logoWidth = 152;

  /// How wide the road is, and how far its outer edge is from the centre of
  /// the bend, both in radii.
  static const double _road = 0.72;
  static const double _reach = 1 + _road / 2;

  final ValueListenable<EdgeInsets> obscured;
  final DarbColors colours;

  /// The road always bends away from where text starts.
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(colours.mapLand, BlendMode.src);
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }

    // Measured from the visible part, in the direction of reading.
    final insets = obscured.value;
    final left = mirrored ? insets.right : insets.left;
    final width = size.width - insets.horizontal;
    final height = math.max(size.height - insets.bottom, 160.0);

    final radius = math.min(
      height * 0.5,
      math.min(width * 0.5, (width - _logoWidth) / _reach),
    );
    final centre = Offset(left + width, height * 0.66 - radius);
    final road = radius * _road;

    Path lane(double offset) {
      final r = radius + offset;
      return Path()
        ..moveTo(centre.dx - r, math.min(-road, centre.dy - 1))
        ..lineTo(centre.dx - r, centre.dy)
        ..arcToPoint(
          Offset(centre.dx, centre.dy + r),
          radius: Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(size.width + road, centre.dy + r);
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = road + 5
      ..color = colours.mapEdge;
    canvas
      ..drawPath(lane(0), paint)
      ..drawPath(
        lane(0),
        paint
          ..strokeWidth = road
          ..color = colours.mapRoad,
      );

    paint
      ..strokeWidth = math.max(road * 0.018, 2)
      ..color = colours.mapLane;
    canvas.drawPath(lane(0), paint);
    for (final side in const [-1, 1]) {
      _dash(canvas, lane(side * road / 4), paint, road * 0.12);
    }
  }

  /// Collects the dashes first: one draw call each frame instead of dozens.
  void _dash(Canvas canvas, Path path, Paint paint, double length) {
    final dashes = Path();
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += length * 1.9) {
        dashes.addPath(metric.extractPath(at, at + length), Offset.zero);
      }
    }
    canvas.drawPath(dashes, paint);
  }

  @override
  bool shouldRepaint(_RoadPainter oldDelegate) =>
      oldDelegate.obscured != obscured ||
      oldDelegate.colours != colours ||
      oldDelegate.mirrored != mirrored;
}
