import '../core/config/app_config.dart';
import '../core/services/app_logger.dart';
import '../core/services/key_value_store.dart';
import '../features/map/map_surface.dart';
import '../features/map/pending_map_surface.dart';
import '../features/navigation/trip_draft_controller.dart';
import '../features/search/recent_searches_controller.dart';
import 'settings/settings_controller.dart';

/// Everything that lives as long as the app, built once at startup.
///
/// The router hands each screen exactly what it needs, so features never reach
/// for a global and tests can build any screen alone.
class AppDependencies {
  AppDependencies({
    required this.config,
    required this.logger,
    required KeyValueStore store,
    this.map = const PendingMapSurface(),
  }) : settings = SettingsController(store: store, logger: logger),
       recentSearches = RecentSearchesController(store: store, logger: logger);

  /// Throws an `AppException` when the app cannot start.
  static Future<AppDependencies> load(AppLogger logger) async =>
      AppDependencies(
        config: AppConfig.fromEnvironment(),
        logger: logger,
        store: await SharedPreferencesStore.open(),
      );

  final AppConfig config;
  final AppLogger logger;

  /// Phase 02 supplies the MapLibre surface here.
  final MapSurface map;
  final SettingsController settings;
  final RecentSearchesController recentSearches;
  final TripDraftController trip = TripDraftController();
}
