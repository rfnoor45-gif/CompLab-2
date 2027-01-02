import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';

/// What a [RouteStroke] draws: where the road begins, goes on, or ends.
enum RoutePart { start, middle, end }

/// The DARB route sign: a ring where you start, the road, and a red square where
/// you arrive, like the end of the road in the logo.
///
/// It fills the height it is given, with a stop at a quarter and at three
/// quarters, so it lines up with two rows of equal height beside it.
class RouteLine extends StatelessWidget {
  const RouteLine({super.key});

  static const double width = 14;

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: width,
    child: Column(
      children: [
        Expanded(child: RouteStroke(RoutePart.start)),
        Expanded(child: RouteStroke(RoutePart.end)),
      ],
    ),
  );
}

/// One stop of the sign and its share of the road, centred on the height it is
/// given.
class RouteStroke extends StatelessWidget {
  const RouteStroke(this.part, {super.key});

  final RoutePart part;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(RouteLine.width, double.infinity),
      painter: _RoutePainter(
        part: part,
        road: context.colors.ink,
        end: context.colors.accent,
      ),
    ),
  );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.part,
    required this.road,
    required this.end,
  });

  static const double _stop = 6;

  /// Runs into the next piece, so that no seam shows between them.
  static const double _overlap = 0.5;

  final RoutePart part;
  final Color road;
  final Color end;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final stroke = Paint()
      ..color = road
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    if (part != RoutePart.start) {
      canvas.drawLine(
        Offset(centre.dx, -_overlap),
        centre.translate(0, -_stop),
        stroke,
      );
    }
    if (part != RoutePart.end) {
      canvas.drawLine(
        centre.translate(0, _stop),
        Offset(centre.dx, size.height + _overlap),
        stroke,
      );
    }
    if (part == RoutePart.end) {
      canvas.drawRect(
        Rect.fromCircle(center: centre, radius: _stop),
        Paint()..color = end,
      );
    } else {
      canvas.drawCircle(centre, _stop - 1, stroke);
    }
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.part != part ||
      oldDelegate.road != road ||
      oldDelegate.end != end;
}

/// Steps in order, joined by the route sign: the last one is the arrival.
class RouteSteps extends StatelessWidget {
  const RouteSteps({required this.steps, super.key});

  final List<String> steps;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: DarbSpace.lg),
    child: Column(
      children: [
        for (final (index, step) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              children: [
                RouteStroke(
                  index == 0
                      ? RoutePart.start
                      : index == steps.length - 1
                      ? RoutePart.end
                      : RoutePart.middle,
                ),
                const SizedBox(width: DarbSpace.lg),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: DarbSpace.lg),
                    child: Text(
                      step,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
