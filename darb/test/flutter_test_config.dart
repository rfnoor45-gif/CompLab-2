import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the real fonts. Overflow and contrast checks mean little with the
/// placeholder font that tests use by default.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<void> load(String family, List<String> files) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        File('assets/fonts/$file').readAsBytes().then(ByteData.sublistView),
      );
    }
    return loader.load();
  }

  await load('Figtree', ['figtree/Figtree-Variable.ttf']);
  await load('Vazirmatn', ['vazirmatn/Vazirmatn-Variable.ttf']);
  await testMain();
}
