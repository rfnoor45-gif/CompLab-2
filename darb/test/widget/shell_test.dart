import 'package:darb/app/app.dart';
import 'package:darb/app/router/app_router.dart';
import 'package:darb/app/router/not_found_screen.dart';
import 'package:darb/app/shell/darb_navigation.dart';
import 'package:darb/core/config/app_config.dart';
import 'package:darb/features/home/home_screen.dart';
import 'package:darb/features/map/pending_map_surface.dart';
import 'package:darb/features/navigation/trip_screen.dart';
import 'package:darb/features/profile/design_gallery_screen.dart';
import 'package:darb/features/profile/profile_screen.dart';
import 'package:darb/features/reports/reports_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  testWidgets('opens on the map, which says it is not connected', (
    tester,
  ) async {
    final app = await tester.pumpDarb();
    expect(app.map, isA<PendingMapSurface>());
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Arrives in Phase\u00a002'), findsOneWidget);
  });

  testWidgets('each unfinished screen says which phase completes it', (
    tester,
  ) async {
    final app = testDependencies(
      store: FakeStore(savedSettings(language: 'english')),
    );
    for (final (location, phase) in [
      (AppRoutes.map, 2),
      (AppRoutes.search, 3),
      (AppRoutes.trip, 4),
      (AppRoutes.profile, 6),
      (AppRoutes.reports, 7),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpDarb(dependencies: app, location: location);
      expect(
        find.textContaining('Phase\u00a00$phase'),
        findsWidgets,
        reason: location,
      );
    }
  });

  testWidgets('a report category opens to what it covers, and says when', (
    tester,
  ) async {
    await tester.pumpDarb(location: AppRoutes.reports);
    await tester.tapText('Closure');
    expect(find.text('A closed bridge'), findsOneWidget);
    expect(find.text('Reports arrive in Phase\u00a007.'), findsNWidgets(2));
    await tester.tapText('Close');
    expect(find.text('A closed bridge'), findsNothing);
  });

  testWidgets('every section opens from the navigation bar', (tester) async {
    await tester.pumpDarb();
    for (final (label, screen) in [
      ('Trip', TripScreen),
      ('Reports', ReportsScreen),
      ('Profile', ProfileScreen),
      ('Map', HomeScreen),
    ]) {
      await tester.openSection(label);
      expect(find.byType(screen), findsOneWidget, reason: label);
      expect(
        tester.getSemantics(navigationItem(label)),
        isSemantics(isSelected: true, isButton: true, label: label),
      );
    }
  });

  testWidgets('a section keeps its place while another is open', (
    tester,
  ) async {
    tester.useReducedMotion();
    await tester.pumpDarb();
    await tester.openSection('Profile');
    await tester.tapText('Design system');
    expect(find.byType(DesignGalleryScreen), findsOneWidget);

    await tester.openSection('Map');
    await tester.openSection('Profile');
    expect(find.byType(DesignGalleryScreen), findsOneWidget);

    // Choosing the current section again goes back to its first screen.
    await tester.openSection('Profile');
    expect(find.byType(DesignGalleryScreen), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('back closes sub-pages, then returns to the map', (tester) async {
    tester.useReducedMotion();
    await tester.pumpDarb();
    await tester.openSection('Profile');
    await tester.tapText('Design system');

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(DesignGalleryScreen), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('wide windows get a rail on the starting side', (tester) async {
    for (final language in ['english', 'arabic']) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpDarb(
        size: const Size(1100, 760),
        dependencies: testDependencies(
          store: FakeStore(savedSettings(language: language)),
        ),
      );
      final navigation = find.byType(DarbNavigation);
      expect(tester.widget<DarbNavigation>(navigation).axis, Axis.vertical);
      final rail = tester.getRect(navigation);
      expect(rail.height, 760);
      expect(
        language == 'arabic' ? rail.right : rail.left,
        language == 'arabic' ? 1100 : 0,
      );
    }
  });

  testWidgets('turning the phone keeps the open section', (tester) async {
    await tester.pumpDarb();
    await tester.openSection('Trip');
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.byType(TripScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unknown address explains itself and leads to the map', (
    tester,
  ) async {
    await tester.pumpDarb(location: '/nowhere');
    expect(find.byType(NotFoundScreen), findsOneWidget);
    await tester.tapText('Go to map');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('production has no developer tools', (tester) async {
    final app = testDependencies(
      environment: AppEnvironment.production,
      store: FakeStore(savedSettings(language: 'english')),
    );
    await tester.pumpDarb(dependencies: app, location: AppRoutes.profile);
    await tester.scrollUntilVisible(find.text('Open-source licences'), 200);
    expect(find.text('Design system'), findsNothing);
    expect(find.text('Environment'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      DarbApp(dependencies: app, initialLocation: AppRoutes.gallery),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NotFoundScreen), findsOneWidget);
  });
}
