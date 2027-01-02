import 'package:shared_preferences/shared_preferences.dart';

import '../errors/app_exception.dart';

/// Small, non-sensitive values kept on the device.
///
/// Reads are synchronous once the store is open, so the first frame already
/// has the right theme and language.
abstract interface class KeyValueStore {
  String? getString(String key);
  List<String>? getStringList(String key);

  /// Writes throw [StorageException] on failure.
  Future<void> setString(String key, String value);
  Future<void> setStringList(String key, List<String> value);
  Future<void> remove(String key);
}

/// Every key DARB stores, in one place so that none collide.
abstract final class StorageKeys {
  static const String themeMode = 'settings.theme_mode';
  static const String language = 'settings.language';
  static const String keepsRecent = 'settings.keeps_recent';
  static const String recentSearches = 'search.recent';

  static const Set<String> all = {
    themeMode,
    language,
    keepsRecent,
    recentSearches,
  };
}

class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore._(this._preferences);

  static Future<SharedPreferencesStore> open() => _guard(
    'open',
    () async => SharedPreferencesStore._(
      await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: StorageKeys.all,
        ),
      ),
    ),
  );

  final SharedPreferencesWithCache _preferences;

  // A value of an unexpected type is treated as missing, not as a crash.
  @override
  String? getString(String key) => switch (_preferences.get(key)) {
    final String value => value,
    _ => null,
  };

  @override
  List<String>? getStringList(String key) => switch (_preferences.get(key)) {
    final List<Object?> value => value.whereType<String>().toList(),
    _ => null,
  };

  @override
  Future<void> setString(String key, String value) =>
      _guard('write $key', () => _preferences.setString(key, value));

  @override
  Future<void> setStringList(String key, List<String> value) =>
      _guard('write $key', () => _preferences.setStringList(key, value));

  @override
  Future<void> remove(String key) =>
      _guard('remove $key', () => _preferences.remove(key));

  static Future<T> _guard<T>(String action, Future<T> Function() body) async {
    try {
      return await body();
    } on Object catch (error, stackTrace) {
      Error.throwWithStackTrace(
        StorageException('Could not $action', cause: error),
        stackTrace,
      );
    }
  }
}
