import 'package:flutter/widgets.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_typography.dart';

/// The number of the phase that will build this part of DARB, set large.
///
/// It marks what isn't finished, and disappears from a screen when that phase
/// lands. It is drawn to the exact height of its digits, so it can sit on the
/// same lines as rules and text. The words beside it always name the phase too,
/// so it is hidden from screen readers.
class DarbFolio extends StatelessWidget {
  const DarbFolio({required this.phase, required this.height, super.key});

  final int phase;

  /// Height of the digits, not of a line of text.
  final double height;

  /// Measured from IBM Plex Sans Condensed Bold, as shares of the font size.
  static const double _digitHeight = 0.71;
  static const double _advance = 0.54;
  static const double _sideBearing = 0.03;

  /// Width of two digits set [height] tall.
  static double widthFor(double height) =>
      height / _digitHeight * (2 * _advance - 2 * _sideBearing);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(widthFor(height), height),
      painter: _FolioPainter(
        text: '$phase'.padLeft(2, '0'),
        colour: context.colors.ink,
      ),
    ),
  );
}

class _FolioPainter extends CustomPainter {
  const _FolioPainter({required this.text, required this.colour});

  final String text;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final fontSize = size.height / DarbFolio._digitHeight;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: DarbTypography.numerals,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
          color: colour,
        ),
      ),
      // Numbers read left to right in Arabic as well.
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    painter
      ..paint(
        canvas,
        Offset(-fontSize * DarbFolio._sideBearing, size.height - baseline),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(_FolioPainter oldDelegate) =>
      oldDelegate.text != text || oldDelegate.colour != colour;
}
