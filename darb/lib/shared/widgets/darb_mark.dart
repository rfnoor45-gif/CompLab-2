import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../app/theme/darb_colors.dart';

/// The DARB mark: the letter dal drawn as a road that bends, its last stretch
/// in red. Drawn inside a 100-unit box.
///
/// The launcher icons repeat this geometry; see tool/generate_brand_assets.py.
abstract final class DarbMarkGeometry {
  static const double box = 100;
  static const double stroke = 16;

  static Path road() => Path()
    ..moveTo(40, 16)
    ..lineTo(72, 50)
    ..quadraticBezierTo(80, 60, 80, 66)
    ..quadraticBezierTo(80, 78, 66, 78)
    ..lineTo(50, 78);

  static Path destination() => Path()
    ..moveTo(40, 78)
    ..lineTo(18, 78);
}

/// It is a letter, so it never mirrors with the reading direction.
class DarbMark extends StatelessWidget {
  const DarbMark({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: DarbMarkPainter(
      ink: context.colors.ink,
      accent: context.colors.accent,
    ),
  );
}

class DarbMarkPainter extends CustomPainter {
  DarbMarkPainter({required this.ink, required this.accent, this.progress})
    : super(repaint: progress);

  final Color ink;
  final Color accent;

  /// How much of the road is drawn, from 0 to 1. Null draws all of it.
  final Animation<double>? progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / DarbMarkGeometry.box);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = DarbMarkGeometry.stroke;

    final road = DarbMarkGeometry.road();
    final destination = DarbMarkGeometry.destination();
    final t = progress?.value ?? 1;
    if (t >= 1) {
      canvas
        ..drawPath(road, paint..color = ink)
        ..drawPath(destination, paint..color = accent);
      return;
    }

    final roadMetric = road.computeMetrics().first;
    final endMetric = destination.computeMetrics().first;
    final drawn = (roadMetric.length + endMetric.length) * t;
    _drawStart(canvas, roadMetric, drawn, paint..color = ink);
    _drawStart(
      canvas,
      endMetric,
      drawn - roadMetric.length,
      paint..color = accent,
    );
  }

  void _drawStart(
    Canvas canvas,
    ui.PathMetric metric,
    double length,
    Paint paint,
  ) {
    if (length > 0) canvas.drawPath(metric.extractPath(0, length), paint);
  }

  @override
  bool shouldRepaint(DarbMarkPainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.accent != accent ||
      oldDelegate.progress != progress;
}
