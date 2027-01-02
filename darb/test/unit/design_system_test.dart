import 'dart:math' as math;

import 'package:darb/app/theme/darb_colors.dart';
import 'package:darb/app/theme/darb_theme.dart';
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
      for (final surface in [
        c.background,
        c.surface,
        c.field,
        c.control,
        c.mapCanvas,
        c.mapZone,
      ]) {
        expect(contrast(c.ink, surface), greaterThanOrEqualTo(4.5));
      }
      for (final surface in [
        c.background,
        c.surface,
        c.field,
        c.mapCanvas,
        c.mapZone,
      ]) {
        expect(contrast(c.inkMuted, surface), greaterThanOrEqualTo(4.5));
      }
      for (final tone in [
        c.accentTone,
        c.neutralTone,
        c.trafficTone,
        c.hazardTone,
        c.closureTone,
      ]) {
        expect(contrast(tone.ink, tone.soft), greaterThanOrEqualTo(4.5));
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

  test('type uses three weights and one display size', () {
    for (final language in ['ar', 'en']) {
      final text = DarbTheme.build(
        brightness: Brightness.light,
        languageCode: language,
      ).textTheme;
      final styles = [
        text.displayLarge!,
        text.displayMedium!,
        text.displaySmall!,
        text.headlineLarge!,
        text.headlineMedium!,
        text.headlineSmall!,
        text.titleLarge!,
        text.titleMedium!,
        text.titleSmall!,
        text.bodyLarge!,
        text.bodyMedium!,
        text.bodySmall!,
        text.labelLarge!,
        text.labelMedium!,
        text.labelSmall!,
      ];
      expect(styles.map((s) => s.fontWeight).toSet(), hasLength(3));
      expect(styles.map((s) => s.fontSize!).reduce(math.max), 30);
    }
  });
}
