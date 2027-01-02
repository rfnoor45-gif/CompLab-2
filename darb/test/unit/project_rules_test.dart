import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rules from docs/DEVELOPMENT_RULES.md that a machine can check.
void main() {
  final sources = {
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File &&
          file.path.endsWith('.dart') &&
          !file.path.contains('/generated/'))
        file.path: file.readAsStringSync(),
  };

  Iterable<String> offenders(String folder, RegExp forbidden) => sources.entries
      .where((e) => e.key.startsWith('lib/$folder/'))
      .where((e) => forbidden.hasMatch(e.value))
      .map((e) => e.key);

  test('the sources were found', () => expect(sources, isNotEmpty));

  test('core depends on no other layer', () {
    expect(
      offenders('core', RegExp(r"import '.*(app|features|shared)/")),
      isEmpty,
    );
  });

  test('shared depends on no feature', () {
    expect(offenders('shared', RegExp("import '.*features/")), isEmpty);
  });

  test('features never reach for the router or the app composition', () {
    expect(
      offenders(
        'features',
        RegExp("import '.*(go_router|app/dependencies|app/router|app/shell)"),
      ),
      isEmpty,
    );
  });

  test('nothing in the app depends on the developer tools', () {
    expect(
      sources.entries
          .where((e) => !e.key.startsWith('lib/dev/'))
          .where((e) => RegExp("import '.*dev/").hasMatch(e.value))
          .map((e) => e.key),
      isEmpty,
    );
  });

  test('raw colours appear only in the palette', () {
    expect(
      sources.entries
          .where((e) => e.value.contains('Color(0x'))
          .map((e) => e.key),
      ['lib/app/theme/darb_colors.dart'],
    );
  });

  test('Arabic and English cover the same messages', () {
    Map<String, dynamic> arb(String language) => jsonDecode(
      File('lib/app/localization/arb/app_$language.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    Set<String> keys(Map<String, dynamic> messages) =>
        messages.keys.where((key) => !key.startsWith('@')).toSet();

    final (en, ar) = (arb('en'), arb('ar'));
    expect(keys(ar), keys(en));
    for (final key in keys(ar)) {
      expect(
        ar[key],
        matches(RegExp(r'[\u0600-\u06FF]')),
        reason: '$key has no Arabic text',
      );
    }
  });
}
