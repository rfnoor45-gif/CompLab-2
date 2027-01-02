import 'package:material_ui/material_ui.dart';

import '../app/app.dart';
import '../app/dependencies.dart';
import '../core/config/app_config.dart';
import '../core/services/app_logger.dart';
import '../core/services/key_value_store.dart';
import '../domain/trip_draft_controller.dart';
import 'sample_places.dart';

/// Runs the complete app on prepared data, with a switch between good and bad.
///
/// ```sh
/// flutter run -t lib/dev/break_ui.dart
/// ```
///
/// This is a second entry point. `main.dart` never imports it, so none of it is
/// in a release build. Nothing is saved on the device.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _BreakUi());
}

class _BreakUi extends StatefulWidget {
  const _BreakUi();

  @override
  State<_BreakUi> createState() => _BreakUiState();
}

class _BreakUiState extends State<_BreakUi> {
  /// Shared by all data sets, so that theme and language stay when switching.
  final Map<String, Object> _settings = {};
  SamplePlaces _sample = SamplePlaces.worst;
  late AppDependencies _app = _load();

  AppDependencies _load() {
    final app = AppDependencies(
      config: const AppConfig(environment: AppEnvironment.development),
      logger: const AppLogger(),
      store: _MemoryStore(_settings, recent: _sample.recent),
    );
    if (_sample.origin case final origin?) {
      app.trip.setStop(TripStop.origin, origin);
    }
    if (_sample.destination case final name?) {
      app.trip.setStop(TripStop.destination, name);
    }
    return app;
  }

  // Kept plain on purpose: it must not pass for part of the design. It sits
  // below the app and covers nothing.
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: ColoredBox(
      color: Colors.grey.shade400,
      child: Column(
        children: [
          Expanded(
            child: ClipRect(
              child: DarbApp(key: ValueKey(_sample), dependencies: _app),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                for (final sample in SamplePlaces.values)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _sample = sample;
                        _app = _load();
                      }),
                      child: Container(
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: sample == _sample ? Colors.white : null,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          sample.label,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _MemoryStore implements KeyValueStore {
  _MemoryStore(this._settings, {required this._recent});

  final Map<String, Object> _settings;
  List<String>? _recent;

  @override
  String? getString(String key) => _settings[key] as String?;

  @override
  List<String>? getStringList(String key) => _recent;

  @override
  Future<void> setString(String key, String value) async =>
      _settings[key] = value;

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      _recent = value;

  @override
  Future<void> remove(String key) async => _recent = null;
}
