import 'validation_error.dart';

/// Base class for all exceptions
abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Server-related exceptions
class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode, this.code});

  final int? statusCode;

  /// Machine-readable error code from the backend's `errors.code` field
  /// (e.g. `GUEST_LIMIT_REACHED`), when the response includes one.
  final String? code;

  @override
  String toString() =>
      'ServerException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
}

/// Not found exceptions (404)
class NotFoundException extends ServerException {
  const NotFoundException(super.message) : super(statusCode: 404);
}

/// Network-related exceptions
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// Cache-related exceptions
class CacheException extends AppException {
  const CacheException(super.message);
}

/// Validation-related exceptions
class ValidationException extends AppException {
  const ValidationException(super.message, {this.errors = const []});

  final List<ValidationError> errors;

  /// Get error message for a specific field
  String? getFieldError(String field) {
    try {
      final error = errors.firstWhere((e) => e.field == field);
      return error.message;
    } catch (e) {
      return null;
    }
  }

  /// Check if a specific field has an error
  bool hasFieldError(String field) {
    return errors.any((e) => e.field == field);
  }

  /// Get all error messages as a single string
  String getAllMessages() {
    if (errors.isEmpty) {
      return message;
    }
    return errors.map((e) => e.message).where((m) => m.isNotEmpty).join('\n');
  }

  @override
  String toString() {
    if (errors.isEmpty) {
      return 'ValidationException: $message';
    }
    return 'ValidationException: ${getAllMessages()}';
  }
}
