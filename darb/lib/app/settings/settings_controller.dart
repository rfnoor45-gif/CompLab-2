import 'package:material_ui/material_ui.dart';

import '../../core/errors/app_exception.dart';
import '../../core/services/app_logger.dart';
import '../../core/services/key_value_store.dart';

enum LanguagePreference {
  system(null),
  arabic(Locale('ar')),
  english(Locale('en'));

  const LanguagePreference(this.locale);

  /// Null follows the device.
  final Locale? locale;
}

/// Theme, language and privacy choices, kept on the device.
class SettingsController extends ChangeNotifier {
  SettingsController({required this._store, required this._logger})
    : _themeMode = _read(
        _store,
        StorageKeys.themeMode,
        ThemeMode.values,
        ThemeMode.system,
      ),
      _language = _read(
        _store,
        StorageKeys.language,
        LanguagePreference.values,
        LanguagePreference.system,
      ),
      _keepsRecent = _store.getString(StorageKeys.keepsRecent) != _off;

  static const String _on = 'on';
  static const String _off = 'off';

  final KeyValueStore _store;
  final AppLogger _logger;
  ThemeMode _themeMode;
  LanguagePreference _language;
  bool _keepsRecent;

  ThemeMode get themeMode => _themeMode;
  LanguagePreference get language => _language;

  /// Whether places the person enters may be remembered.
  bool get keepsRecent => _keepsRecent;

  /// Applies at once. Completes with false when it could not be saved.
  Future<bool> setKeepsRecent(bool value) {
    _keepsRecent = value;
    notifyListeners();
    return _save(StorageKeys.keepsRecent, value ? _on : _off);
  }

  /// Applies [mode] at once. Completes with false when it could not be saved.
  Future<bool> setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    return _save(StorageKeys.themeMode, mode.name);
  }

  /// Applies [language] at once. Completes with false when it could not be
  /// saved.
  Future<bool> setLanguage(LanguagePreference language) {
    _language = language;
    notifyListeners();
    return _save(StorageKeys.language, language.name);
  }

  Future<bool> _save(String key, String value) async {
    try {
      await _store.setString(key, value);
      return true;
    } on StorageException catch (error, stackTrace) {
      _logger.error('Setting not saved', error: error, stackTrace: stackTrace);
      return false;
    }
  }

  /// Unknown values, for example from a newer version, fall back.
  static T _read<T extends Enum>(
    KeyValueStore store,
    String key,
    List<T> values,
    T fallback,
  ) => values.asNameMap()[store.getString(key)] ?? fallback;
}
