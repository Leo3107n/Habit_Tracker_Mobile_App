/// Typed exceptions thrown within the app before they are converted to [Failure].
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when a local database operation fails.
class DatabaseException extends AppException {
  const DatabaseException(super.message);
}

/// Thrown when input validation fails.
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Thrown when a network request fails.
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// Thrown when the user is not authenticated.
class AuthException extends AppException {
  const AuthException(super.message);
}

/// Thrown when a requested resource is not found.
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}
