import 'package:darb/core/services/key_value_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  test('SharedPreferencesStore keeps values between launches', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    final first = await SharedPreferencesStore.open();
    expect(first.getString(StorageKeys.themeMode), isNull);
    await first.setString(StorageKeys.themeMode, 'dark');
    await first.setStringList(StorageKeys.recentSearches, ['الكرادة']);

    final second = await SharedPreferencesStore.open();
    expect(second.getString(StorageKeys.themeMode), 'dark');
    expect(second.getStringList(StorageKeys.recentSearches), ['الكرادة']);

    await second.remove(StorageKeys.themeMode);
    final third = await SharedPreferencesStore.open();
    expect(third.getString(StorageKeys.themeMode), isNull);
  });

  test('a value of the wrong type counts as missing', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
          StorageKeys.themeMode: 3,
          StorageKeys.recentSearches: 'not a list',
        });
    final store = await SharedPreferencesStore.open();
    expect(store.getString(StorageKeys.themeMode), isNull);
    expect(store.getStringList(StorageKeys.recentSearches), isNull);
  });
}
