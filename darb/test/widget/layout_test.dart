import 'package:darb/app/router/app_router.dart';
import 'package:darb/core/services/key_value_store.dart';
import 'package:darb/features/search/search_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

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

          // This guideline samples pixels. Small text is mostly blurred edges,
          // so it is measured enlarged. Palette pairs are checked exactly in
          // design_system_test.dart.
          await tester.pumpWidget(const SizedBox());
          await open(
            tester,
            location,
            language: language,
            theme: theme,
            textScale: 2,
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        semantics.dispose();
      });
    }
  }
}
