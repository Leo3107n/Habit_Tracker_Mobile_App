import 'failure.dart';
import 'app_exception.dart';

/// Converts any [Object] thrown during a use-case or repository call into a
/// typed [Failure] that the presentation layer can safely consume.
class ErrorHandler {
  ErrorHandler._();

  static Failure handle(Object error) {
    if (error is AppException) {
      return _fromAppException(error);
    }
    return UnknownFailure('Unexpected error: $error');
  }

  static Failure _fromAppException(AppException e) {
    if (e is DatabaseException) return DatabaseFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is AuthException) return AuthFailure(e.message);
    if (e is NotFoundException) return NotFoundFailure(e.message);
    return UnknownFailure(e.message);
  }
}
