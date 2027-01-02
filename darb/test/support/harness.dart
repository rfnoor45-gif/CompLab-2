import 'package:darb/app/app.dart';
import 'package:darb/app/dependencies.dart';
import 'package:darb/app/shell/darb_navigation.dart';
import 'package:darb/core/config/app_config.dart';
import 'package:darb/core/errors/app_exception.dart';
import 'package:darb/core/services/app_logger.dart';
import 'package:darb/core/services/key_value_store.dart';
import 'package:darb/features/map/map_surface.dart';
import 'package:darb/features/map/pending_map_surface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeStore implements KeyValueStore {
  FakeStore([Map<String, Object>? values]) : values = {...?values};

  final Map<String, Object> values;
  bool failWrites = false;

  @override
  String? getString(String key) => values[key] as String?;

  @override
  List<String>? getStringList(String key) => values[key] as List<String>?;

  @override
  Future<void> setString(String key, String value) => _write(key, value);

  @override
  Future<void> setStringList(String key, List<String> value) =>
      _write(key, value);

  @override
  Future<void> remove(String key) async {
    _check();
    values.remove(key);
  }

  Future<void> _write(String key, Object value) async {
    _check();
    values[key] = value;
  }

  void _check() {
    if (failWrites) throw const StorageException('disk full');
  }
}

/// Collects what would have been logged.
class LogRecorder {
  final List<(LogLevel, String, Object?)> entries = [];

  late final AppLogger logger = AppLogger(
    sink: (level, message, error, _) => entries.add((level, message, error)),
  );
}

AppDependencies testDependencies({
  FakeStore? store,
  AppEnvironment environment = AppEnvironment.development,
  MapSurface map = const PendingMapSurface(),
}) => AppDependencies(
  map: map,
  config: AppConfig(environment: environment),
  logger: LogRecorder().logger,
  store: store ?? FakeStore(),
);

Map<String, Object> savedSettings({String? language, String? theme}) => {
  StorageKeys.language: ?language,
  StorageKeys.themeMode: ?theme,
};

const Size phone = Size(390, 844);

extension HarnessTester on WidgetTester {
  /// [size] is in logical pixels, whatever the [density].
  void useWindow(Size size, {double textScale = 1, double density = 1}) {
    view
      ..physicalSize = size * density
      ..devicePixelRatio = density;
    platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
  }

  /// Needed where the loading mark is on screen: it never settles.
  void useReducedMotion() {
    platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  void useDeviceLocales(List<Locale> locales) {
    platformDispatcher.localesTestValue = locales;
    addTearDown(platformDispatcher.clearLocalesTestValue);
  }

  /// Starts the complete app, in English unless [dependencies] says otherwise.
  Future<AppDependencies> pumpDarb({
    AppDependencies? dependencies,
    Size size = phone,
    double textScale = 1,
    double density = 1,
    String? location,
  }) async {
    useWindow(size, textScale: textScale, density: density);
    final app =
        dependencies ??
        testDependencies(store: FakeStore(savedSettings(language: 'english')));
    await pumpWidget(DarbApp(dependencies: app, initialLocation: location));
    await pumpAndSettle();
    return app;
  }

  /// Taps an entry of the main navigation.
  Future<void> openSection(String label) async {
    await tap(navigationItem(label));
    await pumpAndSettle();
  }

  Future<void> tapText(String text) async {
    await ensureVisible(find.text(text));
    await pumpAndSettle();
    await tap(find.text(text));
    await pumpAndSettle();
  }

  ThemeData get theme => Theme.of(element(find.byType(Scaffold).first));

  TextDirection get direction =>
      Directionality.of(element(find.byType(Scaffold).first));
}

Finder navigationItem(String label) => find.descendant(
  of: find.byType(DarbNavigation),
  matching: find.text(label),
);
