import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/core/error/failures.dart';

void main() {
  group('Failure classes', () {
    test('NetworkFailure should have correct message', () {
      const failure = NetworkFailure(message: 'Network error');
      expect(failure.message, 'Network error');
      expect(failure.toString(), contains('NetworkFailure'));
    });

    test('ServerFailure should have status code', () {
      const failure = ServerFailure(message: 'Server error', statusCode: 500);
      expect(failure.message, 'Server error');
      expect(failure.statusCode, 500);
    });

    test('CacheFailure should have correct message', () {
      const failure = CacheFailure(message: 'Cache error');
      expect(failure.message, 'Cache error');
    });

    test('ValidationFailure should have correct message', () {
      const failure = ValidationFailure(message: 'Validation error');
      expect(failure.message, 'Validation error');
    });
  });
}

