import 'package:darb/app/settings/settings_controller.dart';
import 'package:darb/core/services/app_logger.dart';
import 'package:darb/core/services/key_value_store.dart';
import 'package:darb/domain/recent_places_controller.dart';
import 'package:darb/domain/trip_draft_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  late FakeStore store;
  late LogRecorder log;

  setUp(() {
    store = FakeStore();
    log = LogRecorder();
  });

  group('SettingsController', () {
    SettingsController create() =>
        SettingsController(store: store, logger: log.logger);

    test('follows the device by default', () {
      expect(create().themeMode, ThemeMode.system);
      expect(create().language, LanguagePreference.system);
    });

    test('keeps choices for the next start', () async {
      final settings = create();
      expect(await settings.setThemeMode(ThemeMode.dark), isTrue);
      expect(await settings.setLanguage(LanguagePreference.arabic), isTrue);

      expect(create().themeMode, ThemeMode.dark);
      expect(create().language, LanguagePreference.arabic);
    });

    test('ignores saved values it does not know', () {
      store.values.addAll(savedSettings(language: 'klingon', theme: 'sepia'));
      expect(create().themeMode, ThemeMode.system);
      expect(create().language, LanguagePreference.system);
    });

    test('still applies a choice that cannot be saved, and says so', () async {
      store.failWrites = true;
      final settings = create();
      expect(await settings.setThemeMode(ThemeMode.light), isFalse);
      expect(settings.themeMode, ThemeMode.light);
      expect(log.entries.single.$1, LogLevel.error);
    });
  });

  group('RecentPlacesController', () {
    RecentPlacesController create() =>
        RecentPlacesController(store: store, logger: log.logger);

    test('lists newest first without duplicates', () async {
      final recent = create();
      await recent.add('Karrada');
      await recent.add('Mansour');
      await recent.add(' karrada ');
      expect(recent.items, ['karrada', 'Mansour']);
      expect(create().items, recent.items);
    });

    test('ignores blank text', () async {
      final recent = create();
      await recent.add('   ');
      expect(recent.items, isEmpty);
    });

    test('keeps a limited number', () async {
      final recent = create();
      for (var i = 0; i < RecentPlacesController.maxItems + 3; i++) {
        await recent.add('$i');
      }
      expect(recent.items, hasLength(RecentPlacesController.maxItems));
      expect(recent.items.first, '10');
    });

    test('removes one, then all, from the device', () async {
      final recent = create();
      await recent.add('a');
      await recent.add('b');
      await recent.remove('a');
      expect(recent.items, ['b']);
      await recent.clear();
      expect(recent.items, isEmpty);
      expect(store.values, isNot(contains(StorageKeys.recentPlaces)));
    });

    test('never writes what was searched to the log', () async {
      store.failWrites = true;
      expect(await create().add('home address'), isFalse);
      expect(log.entries.single.toString(), isNot(contains('home address')));
    });
  });

  group('TripDraftController', () {
    test('swaps and clears, and notifies only on change', () {
      final trip = TripDraftController();
      var notifications = 0;
      trip.addListener(() => notifications++);

      trip.clear();
      expect(notifications, 0);

      trip.setStop(TripStop.origin, 'Baghdad');
      trip.setStop(TripStop.destination, 'Basra');
      trip.swap();
      expect((trip.origin, trip.destination), ('Basra', 'Baghdad'));

      trip.clear();
      expect(trip.isEmpty, isTrue);
      expect(notifications, 4);
    });

    test('asks for the destination first, then the starting point', () {
      final trip = TripDraftController();
      expect(trip.nextStop, TripStop.destination);
      trip.setStop(TripStop.destination, 'Basra');
      expect(trip.nextStop, TripStop.origin);
      expect(trip.isComplete, isFalse);
      trip.setStop(TripStop.origin, 'Baghdad');
      expect(trip.isComplete, isTrue);
      // A complete trip is most often changed by its destination.
      expect(trip.nextStop, TripStop.destination);
    });
  });
}
