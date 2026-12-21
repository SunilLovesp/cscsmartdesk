/// Base type for errors the UI is expected to show to the user.
///
/// Services throw these (or subclasses) with a user-safe [message]; the
/// original error is kept in [cause] for logging only.
class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => cause == null ? message : '$message ($cause)';
}

/// The current platform cannot perform the requested operation.
class UnsupportedPlatformException extends AppException {
  const UnsupportedPlatformException(super.message);
}

/// The user cancelled a system dialog (picker, scanner, print). Not an error
/// to display; callers usually just stop.
class UserCancelledException extends AppException {
  const UserCancelledException() : super('Cancelled');
}
