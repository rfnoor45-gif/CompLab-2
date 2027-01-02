import 'package:darb/app/router/app_router.dart';
import 'package:darb/core/services/key_value_store.dart';
import 'package:darb/core/utilities/text_input.dart';
import 'package:darb/domain/trip_draft_controller.dart';
import 'package:darb/features/home/home_panel.dart';
import 'package:darb/features/home/home_screen.dart';
import 'package:darb/features/map/map_surface.dart';
import 'package:darb/features/navigation/trip_screen.dart';
import 'package:darb/features/reports/reports_screen.dart';
import 'package:darb/features/search/search_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  FakeStore storeWith(List<String> recent) => FakeStore({
    ...savedSettings(language: 'english'),
    StorageKeys.recentPlaces: recent,
  });

  testWidgets('a name typed from the map becomes the destination', (
    tester,
  ) async {
    final app = await tester.pumpDarb();
    await tester.tapText('Where to?');
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.textContaining('without a location'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Al-Mutanabbi   Street ');
    await tester.pump();
    await tester.tapText('Use as destination');

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Al-Mutanabbi Street'), findsNWidgets(2));
    expect(app.trip.destination, 'Al-Mutanabbi Street');
    expect(app.recentPlaces.items, ['Al-Mutanabbi Street']);

    await tester.tap(find.bySemanticsLabel(RegExp('^Open trip')));
    await tester.pumpAndSettle();
    expect(find.byType(TripScreen), findsOneWidget);
  });

  testWidgets('a recent place on the map is one tap from being the goal', (
    tester,
  ) async {
    final app = await tester.pumpDarb(
      dependencies: testDependencies(store: storeWith(['Karrada', 'Mansour'])),
    );
    await tester.tapText('Mansour');
    expect(app.trip.destination, 'Mansour');
    expect(app.recentPlaces.items, ['Mansour', 'Karrada']);
  });

  testWidgets('the trip button always names the next step', (tester) async {
    final app = await tester.pumpDarb(location: AppRoutes.trip);

    Future<void> typePlace(String name) async {
      expect(find.byType(SearchScreen), findsOneWidget);
      await tester.enterText(find.byType(TextField), name);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    final button = find.byType(TextButton).last;
    await tester.tap(button);
    await tester.pumpAndSettle();
    await typePlace('Basra');
    expect(app.trip.destination, 'Basra');

    expect(find.text('Choose a starting point'), findsNWidgets(2));
    await tester.tap(button);
    await tester.pumpAndSettle();
    await typePlace('Baghdad');
    expect(app.trip.origin, 'Baghdad');

    // The page says that there are no routes yet, and so does the next step.
    expect(find.text('No routes yet'), findsOneWidget);
    await tester.tapText('Plan route');
    expect(find.text('Your trip is ready'), findsOneWidget);
    expect(find.textContaining("can't calculate a route yet"), findsOneWidget);
    await tester.tapText('Close');
    expect(find.text('Your trip is ready'), findsNothing);
  });

  testWidgets('both ends can be swapped and cleared', (tester) async {
    final app = testDependencies(store: storeWith([]));
    app.trip
      ..setStop(TripStop.origin, 'Baghdad')
      ..setStop(TripStop.destination, 'Basra');
    await tester.pumpDarb(dependencies: app, location: AppRoutes.trip);

    await tester.tap(find.byTooltip('Swap start and destination'));
    await tester.pumpAndSettle();
    expect((app.trip.origin, app.trip.destination), ('Basra', 'Baghdad'));

    await tester.tapText('Clear');
    expect(app.trip.isEmpty, isTrue);
    expect(find.text('Clear'), findsNothing);
  });

  testWidgets('recent names can be reused and removed from search', (
    tester,
  ) async {
    final app = await tester.pumpDarb(
      dependencies: testDependencies(store: storeWith(['Karrada', 'Mansour'])),
      location: AppRoutes.search,
    );
    await tester.tap(find.byTooltip('Remove \u2068Karrada\u2069 from recent'));
    await tester.pumpAndSettle();
    expect(find.text('Karrada'), findsNothing);

    await tester.tapText('Mansour');
    expect(app.trip.destination, 'Mansour');
  });

  testWidgets('blank text is not a destination', (tester) async {
    final app = await tester.pumpDarb();
    await tester.tapText('Where to?');
    await tester.enterText(find.byType(TextField), '   ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(app.trip.isEmpty, isTrue);
  });

  testWidgets('typing stops at the longest name DARB accepts', (tester) async {
    await tester.pumpDarb(location: AppRoutes.search);
    await tester.enterText(find.byType(TextField), 'a' * 500);
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      hasLength(maxPlaceNameLength),
    );
  });

  testWidgets('search opened from a link still has a way out', (tester) async {
    await tester.pumpDarb(location: '/search?for=nonsense');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a recent place fills the stop that is asked for next', (
    tester,
  ) async {
    final app = await tester.pumpDarb(
      dependencies: testDependencies(store: storeWith(['Karrada', 'Mansour'])),
      location: AppRoutes.trip,
    );
    expect(find.textContaining('make it your destination'), findsOneWidget);
    await tester.tapText('Mansour');
    expect(app.trip.destination, 'Mansour');

    expect(find.textContaining('start from there'), findsOneWidget);
    await tester.tapText('Karrada');
    expect((app.trip.origin, app.trip.destination), ('Karrada', 'Mansour'));
  });

  testWidgets('a stop that is set can be corrected', (tester) async {
    final app = testDependencies(store: storeWith([]));
    app.trip.setStop(TripStop.destination, 'Mansur');
    await tester.pumpDarb(dependencies: app, location: AppRoutes.trip);
    await tester.tapText('Mansur');

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Mansur');
    // Selected, so that typing replaces it.
    expect(field.controller!.selection.textInside('Mansur'), 'Mansur');
    // The name it already has is no news.
    expect(find.text('Use as destination'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Mansour');
    await tester.pump();
    await tester.tapText('Use as destination');
    expect(app.trip.destination, 'Mansour');
  });

  group('home', () {
    double sheetTop(WidgetTester tester) =>
        tester.getRect(find.byType(HomeSheet)).top;

    testWidgets('the sheet follows the finger and the control', (tester) async {
      await tester.pumpDarb();
      final resting = sheetTop(tester);

      await tester.tap(find.byTooltip('Show more map'));
      await tester.pumpAndSettle();
      expect(sheetTop(tester), greaterThan(resting + 200));
      // Search stays within reach.
      expect(find.text('Where to?').hitTestable(), findsOneWidget);

      await tester.tap(find.byTooltip('Show less map'));
      await tester.pumpAndSettle();
      expect(sheetTop(tester), closeTo(resting, 1));

      await tester.drag(find.text('Recent'), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(sheetTop(tester), lessThan(resting - 100));
      // Nothing is left of the map, so its controls are gone too.
      expect(find.byTooltip('Map options').hitTestable(), findsNothing);
    });

    testWidgets('moving the sheet rebuilds neither the map nor the panel', (
      tester,
    ) async {
      final map = _CountingMap();
      final app = await tester.pumpDarb(
        dependencies: testDependencies(
          store: FakeStore(savedSettings(language: 'english')),
          map: map,
        ),
      );
      final builds = map.builds;
      final before = map.obscured!.value;
      final rebuilt = <Type>{};
      debugOnRebuildDirtyWidget = (element, _) {
        if (element.widget is HomePanel ||
            element.findAncestorWidgetOfExactType<HomePanel>() != null) {
          rebuilt.add(element.widget.runtimeType);
        }
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Recent')),
      );
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 20));
        await tester.pump(const Duration(milliseconds: 16));
      }
      // The map is told where the sheet is, and nothing is built for it.
      expect(map.obscured!.value.bottom, lessThan(before.bottom - 100));
      expect(map.builds, builds);
      expect(rebuilt, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();

      // The same probe does notice when the panel has something new to show.
      app.trip.setStop(TripStop.destination, 'Basra');
      await tester.pump();
      expect(rebuilt, isNotEmpty);
      debugOnRebuildDirtyWidget = null;
    });

    testWidgets('road information leads to reports', (tester) async {
      await tester.pumpDarb();
      await tester.tapText('No road reports');
      expect(find.byType(ReportsScreen), findsOneWidget);
    });

    testWidgets('the starting point can be set and changed', (tester) async {
      final app = await tester.pumpDarb();
      expect(find.text("Your location isn't available yet"), findsOneWidget);
      await tester.tapText('Starting point');
      await tester.enterText(find.byType(TextField), 'Karrada');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(app.trip.origin, 'Karrada');
      expect(find.text('Change'), findsOneWidget);
    });

    testWidgets('map options change the appearance', (tester) async {
      final app = await tester.pumpDarb();
      await tester.tap(find.byTooltip('Map options'));
      await tester.pumpAndSettle();
      expect(find.textContaining('an illustration, not a map'), findsOneWidget);
      await tester.tapText('Dark');
      expect(app.settings.themeMode, ThemeMode.dark);
      expect(tester.theme.brightness, Brightness.dark);
    });

    testWidgets('location says why it is off and offers another way', (
      tester,
    ) async {
      final app = await tester.pumpDarb();
      await tester.tap(find.byTooltip('My location'));
      await tester.pumpAndSettle();
      expect(find.text("Location isn't available yet"), findsOneWidget);

      await tester.tapText('Choose a starting point');
      await tester.enterText(find.byType(TextField), 'Karrada');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(app.trip.origin, 'Karrada');
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });
}

class _CountingMap implements MapSurface {
  int builds = 0;
  ValueListenable<EdgeInsets>? obscured;

  @override
  Widget build(
    BuildContext context, {
    required ValueListenable<EdgeInsets> obscured,
  }) {
    builds++;
    this.obscured = obscured;
    return const SizedBox.expand();
  }
}
