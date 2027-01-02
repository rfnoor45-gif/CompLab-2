import 'package:flutter/widgets.dart';

import '../../app/theme/darb_colors.dart';

/// The DARB route sign: a ring where you start, a road, and a red square where
/// you arrive. It fills the height it is given, with a stop at a quarter and at
/// three quarters, so it lines up with two rows of equal height beside it.
class RouteLine extends StatelessWidget {
  const RouteLine({super.key});

  static const double width = 16;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(width, double.infinity),
      painter: _RouteLinePainter(
        start: context.colors.ink,
        road: context.colors.outline,
        end: context.colors.accent,
      ),
    ),
  );
}

class _RouteLinePainter extends CustomPainter {
  const _RouteLinePainter({
    required this.start,
    required this.road,
    required this.end,
  });

  static const double _stop = 6;
  static const double _gap = 5;

  final Color start;
  final Color road;
  final Color end;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final from = Offset(x, size.height / 4);
    final to = Offset(x, size.height * 3 / 4);

    // Dots, not a line: the road between the two isn't known yet.
    final dot = Paint()..color = road;
    final top = from.dy + _stop + _gap;
    final bottom = to.dy - _stop - _gap;
    final count = ((bottom - top) / 6).floor();
    for (var i = 0; i <= count; i++) {
      final y = count <= 0
          ? (top + bottom) / 2
          : top + (bottom - top) * i / count;
      canvas.drawCircle(Offset(x, y), 1.25, dot);
    }

    canvas
      ..drawCircle(
        from,
        _stop - 1.25,
        Paint()
          ..color = start
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: to, radius: _stop),
          const Radius.circular(3),
        ),
        Paint()..color = end,
      );
  }

  @override
  bool shouldRepaint(_RouteLinePainter oldDelegate) =>
      oldDelegate.start != start ||
      oldDelegate.road != road ||
      oldDelegate.end != end;
}
