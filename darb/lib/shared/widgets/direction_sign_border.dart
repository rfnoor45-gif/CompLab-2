import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// The outline of a road direction sign: square at the start, pointed at the
/// end. It points the way the reader reads, left in Arabic and right in
/// English.
class DirectionSignBorder extends OutlinedBorder {
  const DirectionSignBorder({super.side});

  static const double _maxPoint = 20;

  /// How far the point reaches into a sign of the given [height].
  static double pointFor(double height) => math.min(height * 0.34, _maxPoint);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final point = math.min(pointFor(rect.height), rect.width / 2);
    final toLeft = textDirection == TextDirection.rtl;
    final start = toLeft ? rect.right : rect.left;
    final end = toLeft ? rect.left : rect.right;
    final shoulder = toLeft ? end + point : end - point;
    return Path()
      ..moveTo(start, rect.top)
      ..lineTo(shoulder, rect.top)
      ..lineTo(end, rect.center.dy)
      ..lineTo(shoulder, rect.bottom)
      ..lineTo(start, rect.bottom)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(
    rect.deflate(side.strokeInset),
    textDirection: textDirection,
  );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
      getOuterPath(rect, textDirection: textDirection),
      side.toPaint(),
    );
  }

  @override
  DirectionSignBorder copyWith({BorderSide? side}) =>
      DirectionSignBorder(side: side ?? this.side);

  @override
  ShapeBorder scale(double t) => DirectionSignBorder(side: side.scale(t));

  @override
  bool operator ==(Object other) =>
      other is DirectionSignBorder && other.side == side;

  @override
  int get hashCode => side.hashCode;
}
