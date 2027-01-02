import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../../core/services/app_logger.dart';
import '../../core/services/key_value_store.dart';
import '../../core/utilities/text_input.dart';

/// Names the person has entered, newest first, kept on the device only.
class RecentSearchesController extends ChangeNotifier {
  RecentSearchesController({
    required this._store,
    required this._logger,
    this._isAllowed = _always,
  }) : _items = [...?_store.getStringList(StorageKeys.recentSearches)];

  static const int maxItems = 8;

  final KeyValueStore _store;
  final AppLogger _logger;
  final bool Function() _isAllowed;
  List<String> _items;

  static bool _always() => true;

  List<String> get items => List.unmodifiable(_items);

  /// False when the person has turned saving off. What was saved before stays
  /// until they clear it.
  bool get isAllowed => _isAllowed();

  /// Does nothing while saving is turned off.
  ///
  /// Every change applies at once and completes with false when it could not be
  /// saved.
  Future<bool> add(String query) {
    final text = cleanTypedText(query);
    if (text.isEmpty || !isAllowed) return Future.value(true);
    return _replace(
      [
        text,
        ..._items.where((item) => item.toLowerCase() != text.toLowerCase()),
      ].take(maxItems).toList(),
    );
  }

  Future<bool> remove(String item) =>
      _replace(_items.where((other) => other != item).toList());

  Future<bool> clear() => _replace(const []);

  Future<bool> _replace(List<String> items) async {
    _items = items;
    notifyListeners();
    try {
      if (items.isEmpty) {
        await _store.remove(StorageKeys.recentSearches);
      } else {
        await _store.setStringList(StorageKeys.recentSearches, items);
      }
      return true;
    } on StorageException catch (error, stackTrace) {
      _logger.error(
        'Recent searches not saved',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}
