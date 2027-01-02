import 'dart:io';

import 'package:darb/app/localization/localization.dart';
import 'package:darb/core/config/app_config.dart';
import 'package:darb/core/constants/app_info.dart';
import 'package:darb/core/errors/app_exception.dart';
import 'package:darb/core/utilities/text_input.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig', () {
    test('accepts every known environment', () {
      for (final environment in AppEnvironment.values) {
        expect(
          AppConfig.fromValues(environment: environment.name).environment,
          environment,
        );
      }
    });

    test('rejects an unknown environment', () {
      expect(
        () => AppConfig.fromValues(environment: 'prod'),
        throwsA(isA<ConfigurationException>()),
      );
    });

    test('hides developer tools in production only', () {
      expect(
        [
          for (final e in AppEnvironment.values)
            if (AppConfig(environment: e).showsDeveloperTools) e,
        ],
        [AppEnvironment.development, AppEnvironment.staging],
      );
    });

    test('ships one config file per environment', () {
      for (final environment in AppEnvironment.values) {
        expect(
          File('config/${environment.name}.json').readAsStringSync(),
          contains('"DARB_ENV": "${environment.name}"'),
        );
      }
    });
  });

  test('AppInfo.version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version: ([\d.]+)\+',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(AppInfo.version, version);
  });

  test('cleanTypedText trims and collapses whitespace', () {
    expect(cleanTypedText('  شارع   المتنبي \n'), 'شارع المتنبي');
    expect(cleanTypedText(' \t '), isEmpty);
  });

  test('cleanTypedText limits length without splitting a letter', () {
    // Each of these is one letter to a reader and several code units.
    final cleaned = cleanTypedText('بِ' * 200);
    expect(cleaned, 'بِ' * maxPlaceNameLength);
  });

  group('resolveSystemLocale', () {
    test('takes the first supported language', () {
      expect(
        resolveSystemLocale(const [Locale('fr'), Locale('en', 'GB')]),
        const Locale('en'),
      );
      expect(
        resolveSystemLocale(const [Locale('ar', 'IQ')]),
        const Locale('ar'),
      );
    });

    test('falls back to Arabic', () {
      expect(resolveSystemLocale(const [Locale('fr')]), const Locale('ar'));
      expect(resolveSystemLocale(const []), const Locale('ar'));
    });
  });
}
