import 'package:darb/app/router/app_router.dart';
import 'package:darb/core/services/key_value_store.dart';
import 'package:darb/core/utilities/text_input.dart';
import 'package:darb/features/home/home_screen.dart';
import 'package:darb/features/navigation/trip_screen.dart';
import 'package:darb/features/search/search_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  FakeStore storeWith(List<String> recent) => FakeStore({
    ...savedSettings(language: 'english'),
    StorageKeys.recentSearches: recent,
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
    expect(find.text('Al-Mutanabbi Street'), findsOneWidget);
    expect(app.trip.destination, 'Al-Mutanabbi Street');
    expect(app.recentSearches.items, ['Al-Mutanabbi Street']);

    await tester.tapText('Open');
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
    expect(app.recentSearches.items, ['Mansour', 'Karrada']);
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

    // It says beforehand, and again afterwards, that there is no route yet.
    expect(find.textContaining('Phase 04'), findsOneWidget);
    await tester.tapText('Plan route');
    expect(find.text('Your trip is ready'), findsOneWidget);
    expect(find.textContaining("can't calculate a route yet"), findsOneWidget);
    await tester.tapText('Close');
    expect(find.text('Your trip is ready'), findsNothing);
  });

  testWidgets('both ends can be swapped and cleared', (tester) async {
    final app = testDependencies(store: storeWith([]));
    app.trip
      ..setOrigin('Baghdad')
      ..setDestination('Basra');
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

  group('map controls', () {
    testWidgets('the map can be cleared and brought back', (tester) async {
      await tester.pumpDarb();
      Rect rect(String text) => tester.getRect(find.text(text));
      expect(rect('Where to?').top, greaterThan(0));

      await tester.tap(find.byTooltip('Show more map'));
      await tester.pumpAndSettle();
      expect(rect('Where to?').bottom, lessThan(0));
      // Under the navigation bar, out of sight and out of reach.
      expect(find.text('Plan your trip').hitTestable(), findsNothing);

      await tester.tap(find.byTooltip('Show search and trip'));
      await tester.pumpAndSettle();
      expect(find.text('Plan your trip').hitTestable(), findsOneWidget);
    });

    testWidgets('map options change the appearance', (tester) async {
      final app = await tester.pumpDarb();
      await tester.tap(find.byTooltip('Map options'));
      await tester.pumpAndSettle();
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
