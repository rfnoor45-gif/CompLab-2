import 'dart:developer' as developer;

enum LogLevel {
  info(800),
  warning(900),
  error(1000);

  const LogLevel(this.value);

  /// Matches the scale used by `dart:developer`.
  final int value;
}

typedef LogSink = void Function(
  LogLevel level,
  String message,
  Object? error,
  StackTrace? stackTrace,
);

/// The single exit for diagnostics. Crash reporting, when it is introduced,
/// replaces the sink and nothing else.
///
/// Never log places, routes or positions: they are personal data.
class AppLogger {
  const AppLogger({this._sink = _developerLog});

  final LogSink _sink;

  void info(String message) => _sink(LogLevel.info, message, null, null);

  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      _sink(LogLevel.warning, message, error, stackTrace);

  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      _sink(LogLevel.error, message, error, stackTrace);

  static void _developerLog(
    LogLevel level,
    String message,
    Object? error,
    StackTrace? stackTrace,
  ) {
    developer.log(
      message,
      name: 'darb',
      level: level.value,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
