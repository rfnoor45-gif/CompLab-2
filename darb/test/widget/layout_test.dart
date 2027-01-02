import 'dart:math' as math;

import 'package:darb/app/router/app_router.dart';
import 'package:darb/app/theme/darb_colors.dart';
import 'package:darb/app/theme/darb_icons.dart';
import 'package:darb/core/services/key_value_store.dart';
import 'package:darb/core/utilities/text_input.dart';
import 'package:darb/dev/sample_places.dart';
import 'package:darb/domain/trip_draft_controller.dart';
import 'package:darb/features/reports/report_category.dart';
import 'package:darb/shared/widgets/darb_logo.dart';
import 'package:darb/shared/widgets/darb_row.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

final Finder _paragraphs = find.descendant(
  of: find.byType(Text),
  matching: find.byType(RichText),
);

/// Fails when a word of DARB's own text is wider than its space, which would
/// break it in the middle. Names that people type may be: they can be anything.
void expectWholeWords(WidgetTester tester, {required String reason}) {
  final typed = {
    for (final sample in SamplePlaces.values) ...[
      ...sample.recent,
      ?sample.origin,
      ?sample.destination,
    ],
  };
  for (final element in _paragraphs.evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final text = paragraph.text.toPlainText();
    if (typed.contains(text)) continue;
    expect(
      paragraph.getMinIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(paragraph.size.width + 0.5),
      reason: 'a word of "$text" is cut on $reason',
    );
  }
}

/// Compares the colour each visible text is set in with the colour that is
/// really painted behind it.
///
/// Flutter's own contrast guideline guesses both from pixels. Small, light text
/// is mostly blurred edges, and it takes those for the text colour.
Future<void> expectReadableText(
  WidgetTester tester, {
  required String reason,
}) async {
  final texts = _paragraphs.hitTestable();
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

/// Every screen, with data from kind to unkind, in both languages, on real
/// window sizes and densities. A layout overflow fails a test by itself.
void main() {
  final locations = [
    AppRoutes.map,
    AppRoutes.trip,
    AppRoutes.reports,
    AppRoutes.profile,
    AppRoutes.gallery,
    AppRoutes.searchFor(TripStop.origin),
  ];

  Future<void> open(
    WidgetTester tester,
    String location, {
    required String language,
    SamplePlaces sample = SamplePlaces.worst,
    String theme = 'dark',
    Size size = phone,
    double textScale = 1,
    double density = 1,
  }) async {
    final app = testDependencies(
      store: FakeStore({
        ...savedSettings(language: language, theme: theme),
        StorageKeys.recentPlaces: sample.recent,
      }),
    );
    if (sample.origin case final origin?) {
      app.trip.setStop(TripStop.origin, origin);
    }
    if (sample.destination case final name?) {
      app.trip.setStop(TripStop.destination, name);
    }
    tester.useReducedMotion();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpDarb(
      dependencies: app,
      location: location,
      size: size,
      textScale: textScale,
      density: density,
    );
  }

  test('the worst case reaches the longest name DARB accepts', () {
    final lengths = SamplePlaces.worst.recent.map((name) => name.length);
    expect(lengths.reduce(math.max), greaterThan(maxPlaceNameLength - 10));
    for (final name in SamplePlaces.worst.recent) {
      expect(cleanTypedText(name), name);
    }
  });

  for (final language in ['arabic', 'english']) {
    for (final (device, size, density, textScale) in const [
      ('small phone', Size(320, 568), 2.0, 1.0),
      ('small phone, text x1.3', Size(320, 568), 2.0, 1.3),
      ('small phone, text x2', Size(320, 568), 2.0, 2.0),
      ('common phone', Size(360, 800), 3.0, 1.0),
      ('common phone, text x2', Size(360, 800), 3.0, 2.0),
      ('Pixel', Size(412, 915), 2.625, 1.0),
      ('large phone', Size(480, 1040), 3.5, 1.0),
      ('phone on its side', Size(800, 360), 3.0, 1.0),
      ('phone on its side, text x2', Size(800, 360), 3.0, 2.0),
      ('tablet', Size(1280, 800), 2.0, 1.0),
    ]) {
      testWidgets('holds its layout: $language, $device', (tester) async {
        for (final location in locations) {
          for (final sample in SamplePlaces.values) {
            final reason = '$location with ${sample.label} data';
            await open(
              tester,
              location,
              language: language,
              sample: sample,
              size: size,
              density: density,
              textScale: textScale,
            );
            expect(tester.takeException(), isNull, reason: reason);
            expectWholeWords(tester, reason: reason);
            // Lazy lists build the rest only once it is scrolled to.
            final list = find.byType(ListView);
            if (list.evaluate().isNotEmpty) {
              await tester.drag(list.first, const Offset(0, -3000));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: reason);
              expectWholeWords(tester, reason: reason);
            }
          }
        }
      });
    }

    for (final theme in ['dark', 'light']) {
      testWidgets('accessible: $language, $theme', (tester) async {
        final semantics = tester.ensureSemantics();
        for (final location in locations) {
          for (final sample in [SamplePlaces.worst, SamplePlaces.empty]) {
            await open(
              tester,
              location,
              language: language,
              theme: theme,
              sample: sample,
            );
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectReadableText(tester, reason: location);
          }
        }
        semantics.dispose();
      });
    }
  }

  for (final language in ['arabic', 'english']) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('every sheet fits: $language, text x$textScale', (
        tester,
      ) async {
        Future<void> check(String location, Finder opener) async {
          await open(
            tester,
            location,
            language: language,
            size: const Size(320, 568),
            textScale: textScale,
          );
          final list = find.byType(ListView);
          if (list.evaluate().isNotEmpty) {
            await tester.scrollUntilVisible(
              opener,
              120,
              scrollable: find
                  .descendant(of: list, matching: find.byType(Scrollable))
                  .first,
            );
            await tester.ensureVisible(opener);
            await tester.pumpAndSettle();
          }
          await tester.tap(opener);
          await tester.pumpAndSettle();
          expect(find.byType(BottomSheet), findsOneWidget, reason: '$opener');
          expect(tester.takeException(), isNull, reason: '$opener');
          expectWholeWords(tester, reason: 'the sheet of $opener');
        }

        Finder button(IconData icon) => find.widgetWithIcon(IconButton, icon);
        Finder row(IconData icon) => find.widgetWithIcon(DarbRow, icon);

        await check(AppRoutes.map, button(DarbIcons.stack));
        await check(AppRoutes.map, button(DarbIcons.gpsSlash));
        await check(AppRoutes.profile, row(DarbIcons.translate));
        await check(AppRoutes.profile, row(DarbIcons.trash));
        for (final category in ReportCategory.values) {
          await check(AppRoutes.reports, row(category.icon));
        }
        await check(
          AppRoutes.trip,
          find.text(language == 'arabic' ? 'خطط الطريق' : 'Plan route'),
        );

        // The last one shows both names in full, however long they are.
        final name = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(SamplePlaces.worst.origin!),
        );
        expect(
          tester
              .renderObject<RenderParagraph>(
                find.descendant(of: name, matching: find.byType(RichText)),
              )
              .didExceedMaxLines,
          isFalse,
        );
      });
    }
  }

  for (final language in ['arabic', 'english']) {
    for (final width in [320.0, 360.0, 411.0]) {
      testWidgets('the road keeps clear of the logo: $language, $width', (
        tester,
      ) async {
        await open(
          tester,
          AppRoutes.map,
          language: language,
          theme: 'light',
          size: Size(width, 800),
        );
        final more = find.widgetWithIcon(IconButton, DarbIcons.arrowsOut);
        for (final lowered in [false, true]) {
          if (lowered) {
            await tester.tap(more);
            await tester.pumpAndSettle();
          }
          final logo = tester.getRect(find.byType(DarbLogo));
          final clear = logo.inflate(logo.height / 3);
          final view = tester.binding.renderViews.single;
          final colours = <int>{};
          await tester.runAsync(() async {
            final image = await (view.debugLayer! as OffsetLayer).toImage(
              view.paintBounds,
            );
            final pixels = (await image.toByteData())!;
            for (var y = math.max(0, clear.top.ceil()); y < clear.bottom; y++) {
              for (
                var x = math.max(0, clear.left.ceil());
                x < math.min(clear.right, width);
                x++
              ) {
                colours.add(pixels.getUint32((y * image.width + x) * 4) >> 8);
              }
            }
            image.dispose();
          });
          final c = DarbColors.light;
          int rgb(Color colour) => colour.toARGB32() & 0xFFFFFF;
          expect(colours, contains(rgb(c.mapLand)));
          expect(colours, contains(rgb(c.ink)));
          for (final road in [c.mapRoad, c.mapEdge, c.mapLane]) {
            expect(
              colours,
              isNot(contains(rgb(road))),
              reason: 'lowered: $lowered',
            );
          }
        }
      });
    }
  }

  testWidgets('typed names keep the direction of their own letters', (
    tester,
  ) async {
    await open(tester, AppRoutes.trip, language: 'arabic');
    final name = tester.widget<Text>(
      find.text(SamplePlaces.worst.destination!).first,
    );
    expect(name.textDirection, TextDirection.ltr);
    expect(name.textAlign, TextAlign.right);

    // And while they are typed.
    await open(tester, AppRoutes.search, language: 'arabic');
    for (final (text, direction) in [
      ('Hospital (Gate 3).', TextDirection.ltr),
      ('الكرادة', TextDirection.rtl),
    ]) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(
        (field.textDirection, field.textAlign),
        (direction, TextAlign.right),
      );
    }
  });
}
