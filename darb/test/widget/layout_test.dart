import 'dart:math' as math;

import 'package:darb/app/router/app_router.dart';
import 'package:darb/core/services/key_value_store.dart';
import 'package:darb/features/search/search_screen.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

/// Compares the colour each visible text is set in with the colour that is
/// really painted behind it.
///
/// Flutter's own contrast guideline guesses both from pixels. Small, light text
/// is mostly blurred edges, and it takes those for the text colour.
Future<void> expectReadableText(
  WidgetTester tester, {
  required String reason,
}) async {
  final texts = find
      .descendant(of: find.byType(Text), matching: find.byType(RichText))
      .hitTestable();
  expect(texts, findsWidgets, reason: reason);

  final view = tester.binding.renderViews.single;
  final (pixels, width, height) = (await tester.runAsync(() async {
    final image = await (view.debugLayer! as OffsetLayer).toImage(
      view.paintBounds,
    );
    final bytes = (await image.toByteData())!;
    final size = (image.width, image.height);
    image.dispose();
    return (bytes, size.$1, size.$2);
  }))!;

  for (final element in texts.evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final area = (paragraph.localToGlobal(Offset.zero) & paragraph.size)
        .intersect(Rect.fromLTWH(0, 0, width * 1.0, height * 1.0));
    final counts = <int, int>{};
    for (var y = area.top.ceil(); y < area.bottom.floor(); y++) {
      for (var x = area.left.ceil(); x < area.right.floor(); x++) {
        final rgba = pixels.getUint32((y * width + x) * 4);
        counts[rgba] = (counts[rgba] ?? 0) + 1;
      }
    }
    final rgba = counts.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
    final behind = Color(0xFF000000 | rgba >> 8);
    final ink = paragraph.text.style!.color!;
    final (a, b) = (ink.computeLuminance(), behind.computeLuminance());
    expect(
      (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05),
      greaterThanOrEqualTo(4.5),
      reason: '"${paragraph.text.toPlainText()}" on $reason',
    );
  }
}

/// Every screen, in both languages, on windows from a small phone to a tablet.
/// A layout overflow fails the test by itself.
void main() {
  final locations = [
    AppRoutes.map,
    AppRoutes.trip,
    AppRoutes.reports,
    AppRoutes.profile,
    AppRoutes.gallery,
    AppRoutes.searchFor(SearchPurpose.origin),
  ];
  const longName =
      'مستشفى مدينة الطب التعليمي قرب جسر باب المعظم Baghdad Medical City '
      'Teaching Hospital Complex North Gate';

  Future<void> open(
    WidgetTester tester,
    String location, {
    required String language,
    String theme = 'dark',
    Size size = phone,
    double textScale = 1,
  }) async {
    final app = testDependencies(
      store: FakeStore({
        ...savedSettings(language: language, theme: theme),
        StorageKeys.recentSearches: [longName, 'x'],
      }),
    );
    app.trip
      ..setOrigin(longName)
      ..setDestination(longName);
    tester.useReducedMotion();
    await tester.pumpDarb(
      dependencies: app,
      location: location,
      size: size,
      textScale: textScale,
    );
  }

  for (final language in ['arabic', 'english']) {
    for (final (size, textScale) in const [
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
      (Size(390, 844), 1.0),
      (Size(844, 390), 1.0),
      (Size(740, 360), 2.0),
      (Size(1280, 800), 1.0),
    ]) {
      testWidgets('nothing overflows: $language, '
          '${size.width.round()}x${size.height.round()}, text x$textScale', (
        tester,
      ) async {
        for (final location in locations) {
          await tester.pumpWidget(const SizedBox());
          await open(
            tester,
            location,
            language: language,
            size: size,
            textScale: textScale,
          );
          // Lazy lists build the rest only once it is scrolled to.
          final list = find.byType(ListView);
          if (list.evaluate().isNotEmpty) {
            await tester.drag(list.first, const Offset(0, -3000));
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull, reason: location);
        }
      });
    }

    for (final theme in ['dark', 'light']) {
      testWidgets('accessible: $language, $theme', (tester) async {
        final semantics = tester.ensureSemantics();
        for (final location in locations) {
          await tester.pumpWidget(const SizedBox());
          await open(tester, location, language: language, theme: theme);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectReadableText(tester, reason: location);
        }
        semantics.dispose();
      });
    }
  }
}
