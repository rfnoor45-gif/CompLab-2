/// Facts about this build that never change at runtime.
abstract final class AppInfo {
  /// Kept equal to `version` in pubspec.yaml; a unit test enforces it.
  static const String version = '0.1.0';
}
