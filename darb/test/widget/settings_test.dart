import 'package:darb/app/router/app_router.dart';
import 'package:darb/app/theme/darb_colors.dart';
import 'package:darb/app/theme/darb_icons.dart';
import 'package:darb/app/theme/darb_tokens.dart';
import 'package:darb/core/constants/app_info.dart';
import 'package:darb/core/services/key_value_store.dart';
import 'package:darb/shared/widgets/darb_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  group('theme', () {
    testWidgets('switches at once and is saved', (tester) async {
      final store = FakeStore(savedSettings(language: 'english'));
      await tester.pumpDarb(
        dependencies: testDependencies(store: store),
        location: AppRoutes.profile,
      );
      for (final (label, name, brightness, colours) in [
        ('Dark', 'dark', Brightness.dark, DarbColors.dark),
        ('Light', 'light', Brightness.light, DarbColors.light),
      ]) {
        await tester.tapText(label);
        expect(tester.theme.brightness, brightness);
        expect(tester.theme.scaffoldBackgroundColor, colours.page);
        expect(store.values[StorageKeys.themeMode], name);
      }
    });

    testWidgets('follows the device on System', (tester) async {
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpDarb();
      expect(tester.theme.brightness, Brightness.dark);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(tester.theme.brightness, Brightness.light);
    });
  });

  group('language', () {
    testWidgets('switches at once, mirrors the layout and is saved', (
      tester,
    ) async {
      final store = FakeStore(savedSettings(language: 'english'));
      await tester.pumpDarb(
        dependencies: testDependencies(store: store),
        location: AppRoutes.profile,
      );
      expect(tester.direction, TextDirection.ltr);
      expect(
        tester.getCenter(navigationItem('Map')).dx,
        lessThan(tester.getCenter(navigationItem('Profile')).dx),
      );

      await tester.tapText('English');
      await tester.tapText('العربية');
      expect(tester.direction, TextDirection.rtl);
      expect(store.values[StorageKeys.language], 'arabic');
      expect(
        tester.getCenter(navigationItem('الخريطة')).dx,
        greaterThan(tester.getCenter(navigationItem('حسابي')).dx),
      );

      await tester.tapText('العربية');
      await tester.tapText('English');
      expect(tester.direction, TextDirection.ltr);
    });

    testWidgets('follows the device, also when it changes', (tester) async {
      tester.useDeviceLocales(const [Locale('en', 'US')]);
      await tester.pumpDarb(dependencies: testDependencies());
      expect(tester.direction, TextDirection.ltr);

      tester.useDeviceLocales(const [Locale('ar', 'IQ')]);
      await tester.pumpAndSettle();
      expect(tester.direction, TextDirection.rtl);
    });

    testWidgets('is Arabic when the device uses neither', (tester) async {
      tester.useDeviceLocales(const [Locale('fr')]);
      await tester.pumpDarb(dependencies: testDependencies());
      expect(find.text('إلى أين؟'), findsOneWidget);
    });
  });

  testWidgets('says so when a choice cannot be saved', (tester) async {
    final store = FakeStore(savedSettings(language: 'english'))
      ..failWrites = true;
    await tester.pumpDarb(
      dependencies: testDependencies(store: store),
      location: AppRoutes.profile,
    );
    await tester.tapText('Dark');
    expect(tester.theme.brightness, Brightness.dark);
    expect(find.textContaining("Couldn't save"), findsOneWidget);
  });

  testWidgets('recent places are cleared only after confirming', (
    tester,
  ) async {
    final store = FakeStore({
      ...savedSettings(language: 'english'),
      StorageKeys.recentPlaces: ['Karrada', 'Mansour'],
    });
    final app = await tester.pumpDarb(
      dependencies: testDependencies(store: store),
      location: AppRoutes.profile,
    );
    expect(find.text('2 places saved'), findsOneWidget);

    await tester.tapText('Clear recent places');
    await tester.tapText('Cancel');
    expect(app.recentPlaces.items, hasLength(2));

    await tester.tapText('Clear recent places');
    await tester.tapText('Clear');
    expect(app.recentPlaces.items, isEmpty);
    expect(find.text('Nothing saved'), findsOneWidget);
  });

  testWidgets('turning off saving keeps new places out of the list', (
    tester,
  ) async {
    final store = FakeStore({
      ...savedSettings(language: 'english'),
      StorageKeys.recentPlaces: ['Karrada'],
    });
    final app = await tester.pumpDarb(
      dependencies: testDependencies(store: store),
      location: AppRoutes.profile,
    );
    await tester.tapText('Save recent places');
    expect(app.settings.keepsRecent, isFalse);

    await tester.openSection('Map');
    await tester.tapText('Where to?');
    await tester.enterText(find.byType(TextField), 'Mansour');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(app.trip.destination, 'Mansour');
    expect(app.recentPlaces.items, ['Karrada']);

    // The choice survives a restart.
    expect(testDependencies(store: store).settings.keepsRecent, isFalse);
  });

  testWidgets('a fact in a row sits at its end', (tester) async {
    await tester.pumpDarb(location: AppRoutes.profile);
    await tester.scrollUntilVisible(find.text('Version'), 200);
    final row = tester.getRect(
      find.ancestor(of: find.text('Version'), matching: find.byType(DarbRow)),
    );
    expect(
      tester.getRect(find.text(AppInfo.version)).right,
      row.right - DarbSpace.lg,
    );
  });

  testWidgets('licences open and close', (tester) async {
    await tester.pumpDarb(location: AppRoutes.profile);
    await tester.scrollUntilVisible(find.text('Open-source licences'), 200);
    await tester.ensureVisible(find.text('Open-source licences'));
    await tester.pumpAndSettle();
    // The chevron, not the label: the whole row has to respond.
    await tester.tap(find.byIcon(DarbIcons.caretRight).last);
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsNothing);
  });
}
