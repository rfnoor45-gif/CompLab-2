import '../errors/app_exception.dart';

enum AppEnvironment { development, staging, production }

/// Build-time configuration, supplied with
/// `--dart-define-from-file=config/<environment>.json`.
///
/// Later phases add their keys here (map style URL, Supabase URL, ...), so the
/// rest of the app never reads the environment directly.
class AppConfig {
  const AppConfig({required this.environment});

  /// Throws [ConfigurationException] when a value is not recognised, so a
  /// wrongly configured build fails at launch and not in the middle of a trip.
  factory AppConfig.fromValues({required String environment}) {
    for (final candidate in AppEnvironment.values) {
      if (candidate.name == environment) {
        return AppConfig(environment: candidate);
      }
    }
    throw ConfigurationException('Unknown DARB_ENV "$environment"');
  }

  factory AppConfig.fromEnvironment() => AppConfig.fromValues(
    environment: const String.fromEnvironment(
      'DARB_ENV',
      defaultValue: 'development',
    ),
  );

  final AppEnvironment environment;

  /// Developer-only screens, such as the design-system gallery.
  bool get showsDeveloperTools => environment != AppEnvironment.production;
}
