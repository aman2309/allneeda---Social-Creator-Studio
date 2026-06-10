import 'package:equatable/equatable.dart';

import 'validation_error.dart';

/// Base class for all failures
abstract class Failure extends Equatable {
  const Failure({this.message});

  final String? message;

  @override
  List<Object?> get props => [message];
}

/// Network-related failures
class NetworkFailure extends Failure {
  const NetworkFailure({super.message});

  @override
  String toString() => 'NetworkFailure: ${message ?? 'Network error occurred'}';
}

/// Server-related failures
class ServerFailure extends Failure {
  const ServerFailure({super.message, this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];

  @override
  String toString() =>
      'ServerFailure: ${message ?? 'Server error occurred'} (Status: $statusCode)';
}

/// Cache-related failures
class CacheFailure extends Failure {
  const CacheFailure({super.message});

  @override
  String toString() => 'CacheFailure: ${message ?? 'Cache error occurred'}';
}

/// Validation-related failures
class ValidationFailure extends Failure {
  const ValidationFailure({super.message, this.errors = const []});

  final List<ValidationError> errors;

  /// Get error message for a specific field
  String? getFieldError(String field) {
    try {
      return errors.firstWhere((e) => e.field == field).message;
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
      return message ?? 'Validation error occurred';
    }
    return errors.map((e) => e.message).join('\n');
  }

  @override
  List<Object?> get props => [message, errors];

  @override
  String toString() => 'ValidationFailure: ${getAllMessages()}';
}

/// Authentication-related failures
class AuthFailure extends Failure {
  const AuthFailure({super.message});

  @override
  String toString() =>
      'AuthFailure: ${message ?? 'Authentication error occurred'}';
}

/// Unknown failures
class UnknownFailure extends Failure {
  const UnknownFailure({super.message});

  @override
  String toString() =>
      'UnknownFailure: ${message ?? 'An unknown error occurred'}';
}
