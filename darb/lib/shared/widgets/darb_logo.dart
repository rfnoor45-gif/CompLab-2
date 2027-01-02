import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_typography.dart';

/// The DARB mark: the letter dal drawn as a road that bends, its last stretch
/// in red. Drawn on a 100-unit grid.
///
/// The launcher icons repeat this geometry; see tool/generate_brand_assets.py.
abstract final class DarbMarkGeometry {
  static const double stroke = 16;

  /// The square that holds the mark, without the empty part of the grid.
  static const Rect bounds = Rect.fromLTWH(14, 9, 78, 78);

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

/// The only way to show the logo inside the app. There are two forms:
///
/// * [DarbLogo.lockup], mark and name, wherever DARB introduces itself. The name
///   is in the language of the interface.
/// * [DarbLogo.mark], alone, where the name is already present or there is no
///   room for it.
///
/// Both keep the colours of the theme they stand on. The mark is a letter: it
/// never mirrors, tilts, fills or changes its red. See
/// phases/01-foundation/DESIGN_IDENTITY.md.
class DarbLogo extends StatelessWidget {
  const DarbLogo.mark({this.height = 28, super.key}) : _hasName = false;

  const DarbLogo.lockup({this.height = 28, super.key}) : _hasName = true;

  /// Height of the mark. Not below 20, where the gap before the red closes.
  final double height;
  final bool _hasName;

  @override
  Widget build(BuildContext context) {
    assert(height >= 20, 'The mark needs at least 20 pixels');
    final c = context.colors;
    final name = context.l10n.appName;
    final mark = CustomPaint(
      size: Size.square(height),
      painter: DarbMarkPainter(ink: c.ink, accent: c.accent),
    );
    return Semantics(
      label: name,
      image: true,
      child: ExcludeSemantics(
        child: _hasName
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  mark,
                  SizedBox(width: height * 0.36),
                  Text(
                    name,
                    textScaler: TextScaler.noScaling,
                    style: DarbTypography.wordmark(
                      size: height * 0.86,
                      color: c.ink,
                    ),
                  ),
                ],
              )
            : mark,
      ),
    );
  }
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
    const bounds = DarbMarkGeometry.bounds;
    canvas
      ..scale(size.width / bounds.width)
      ..translate(-bounds.left, -bounds.top);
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
