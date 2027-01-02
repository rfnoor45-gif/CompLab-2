/// Failures DARB knows how to explain to the person using it.
///
/// Sealed, so a new kind of failure does not compile until the UI handles it.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  /// For logs. Never shown in the interface.
  final String message;
  final Object? cause;

  @override
  String toString() =>
      '$runtimeType: $message${cause == null ? '' : ' (cause: $cause)'}';
}

final class ConfigurationException extends AppException {
  const ConfigurationException(super.message, {super.cause});
}

final class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}
