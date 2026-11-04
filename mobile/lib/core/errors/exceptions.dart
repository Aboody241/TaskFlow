/// Base exception class for data layer errors.
abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Thrown when the server returns an unexpected error (e.g. 500 or unknown status).
class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});

  final int? statusCode;
}

/// Thrown when network connection fails, times out, or DNS cannot be resolved.
class NetworkException extends AppException {
  const NetworkException([super.message = 'Network connection failed.']);
}

/// Thrown on 401 Unauthorized or 403 Forbidden.
class AuthException extends AppException {
  const AuthException([
    super.message = 'Authentication session invalid or expired.',
  ]);
}

/// Thrown on 422 Unprocessable Entity with validation errors mapped from API contract.
class ValidationException extends AppException {
  const ValidationException(super.message, {this.fieldErrors = const {}});

  final Map<String, List<String>> fieldErrors;
}

/// Thrown on 404 Not Found.
class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Resource not found.']);
}

/// Thrown on local storage or secure storage failures.
class CacheException extends AppException {
  const CacheException([super.message = 'Cache operation failed.']);
}
