import 'dart:math' as math;

import 'package:darb/app/theme/darb_colors.dart';
import 'package:darb/app/theme/darb_theme.dart';
import 'package:darb/shared/widgets/direction_sign_border.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  for (final (name, c) in [
    ('dark', DarbColors.dark),
    ('light', DarbColors.light),
  ]) {
    test('$name palette is legible (WCAG AA)', () {
      for (final surface in [c.background, c.surface, c.surfaceRaised]) {
        for (final ink in [c.ink, c.inkMuted, c.accentInk]) {
          expect(contrast(ink, surface), greaterThanOrEqualTo(4.5));
        }
      }
      expect(contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
      // Inverted: selected options and messages.
      expect(contrast(c.background, c.ink), greaterThanOrEqualTo(4.5));
      // Graphics and control boundaries.
      for (final surface in [c.background, c.surface]) {
        expect(contrast(c.outline, surface), greaterThanOrEqualTo(3));
        expect(contrast(c.accent, surface), greaterThanOrEqualTo(3));
      }
    });
  }

  test('Arabic text is never letter-spaced', () {
    final text = DarbTheme.build(
      brightness: Brightness.dark,
      languageCode: 'ar',
    ).textTheme;
    for (final style in [
      text.displayLarge,
      text.displaySmall,
      text.headlineMedium,
      text.titleLarge,
      text.bodyMedium,
      text.labelLarge,
      text.labelSmall,
    ]) {
      expect(style!.letterSpacing, 0);
    }
  });

  test('the direction sign points the way the reader reads', () {
    const rect = Rect.fromLTWH(0, 0, 200, 50);
    const border = DirectionSignBorder();
    const leftCorner = Offset(1, 2);
    const rightCorner = Offset(199, 2);

    final ltr = border.getOuterPath(rect, textDirection: TextDirection.ltr);
    expect(ltr.contains(leftCorner), isTrue);
    expect(ltr.contains(rightCorner), isFalse);

    final rtl = border.getOuterPath(rect, textDirection: TextDirection.rtl);
    expect(rtl.contains(leftCorner), isFalse);
    expect(rtl.contains(rightCorner), isTrue);
  });
}
