import 'package:darb/app/router/app_router.dart';
import 'package:darb/core/services/key_value_store.dart';
import 'package:darb/features/home/home_screen.dart';
import 'package:darb/features/navigation/trip_screen.dart';
import 'package:darb/features/search/search_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  testWidgets('a name typed from the map becomes the destination', (
    tester,
  ) async {
    final app = await tester.pumpDarb();
    await tester.tapText('Where to?');
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.textContaining("can't locate it"), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Al-Mutanabbi   Street ');
    await tester.pump();
    await tester.tapText('Set “Al-Mutanabbi Street” as destination');

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Al-Mutanabbi Street'), findsOneWidget);
    expect(app.trip.destination, 'Al-Mutanabbi Street');
    expect(app.recentSearches.items, ['Al-Mutanabbi Street']);

    await tester.tapText('Open trip');
    expect(find.byType(TripScreen), findsOneWidget);
  });

  testWidgets('both ends can be set, swapped and cleared', (tester) async {
    final app = await tester.pumpDarb(location: AppRoutes.trip);

    await tester.tapText('Set starting point');
    await tester.enterText(find.byType(TextField), 'Baghdad');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(app.trip.origin, 'Baghdad');
    expect(app.trip.destination, isNull);

    await tester.tap(find.byTooltip('Swap start and destination'));
    await tester.pumpAndSettle();
    expect((app.trip.origin, app.trip.destination), (null, 'Baghdad'));

    await tester.tapText('Clear trip');
    expect(app.trip.isEmpty, isTrue);
    expect(find.text('Clear trip'), findsNothing);
  });

  testWidgets('recent names can be reused and removed', (tester) async {
    final app = await tester.pumpDarb(
      dependencies: testDependencies(
        store: FakeStore({
          ...savedSettings(language: 'english'),
          StorageKeys.recentSearches: ['Karrada', 'Mansour'],
        }),
      ),
    );
    await tester.tapText('Where to?');
    await tester.tap(find.byTooltip('Remove “Karrada” from recent'));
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

  testWidgets('search opened from a link still has a way out', (tester) async {
    await tester.pumpDarb(location: '/search?for=nonsense');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
