import 'package:equatable/equatable.dart';

/// Base failure class representing handled errors in the domain layer.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Server responded with an error (e.g. 500, unhandled 4xx).
class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Network unreachable, connection timeout, or host resolution failure.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection or server unreachable.',
  ]);
}

/// Authentication or authorization failure (HTTP 401 / 403 or invalid credentials).
class AuthFailure extends Failure {
  const AuthFailure([
    super.message = 'Authentication failed. Please log in again.',
  ]);
}

/// Validation failure with field-specific errors (HTTP 422).
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.fieldErrors = const {}});

  final Map<String, List<String>> fieldErrors;

  @override
  List<Object?> get props => [message, fieldErrors];
}

/// Resource not found (HTTP 404).
class NotFoundFailure extends Failure {
  const NotFoundFailure([
    super.message = 'The requested resource was not found.',
  ]);
}

/// Local cache read or write failure.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Failed to load or save cached data.']);
}

/// Unexpected or unhandled runtime failure.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred.']);
}
