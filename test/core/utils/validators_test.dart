import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('isValidEmail should return true for valid emails', () {
      expect(Validators.isValidEmail('test@example.com'), true);
      expect(Validators.isValidEmail('user.name@domain.co.uk'), true);
    });

    test('isValidEmail should return false for invalid emails', () {
      expect(Validators.isValidEmail('invalid'), false);
      expect(Validators.isValidEmail('test@'), false);
      expect(Validators.isValidEmail('@example.com'), false);
    });

    test('isValidPhone should return true for valid phones', () {
      expect(Validators.isValidPhone('1234567890'), true);
      expect(Validators.isValidPhone('(123) 456-7890'), true);
    });

    test('isValidPasswordMin6 should return true for 6+ characters', () {
      expect(Validators.isValidPasswordMin6('abcdef'), true);
      expect(Validators.isValidPasswordMin6('Test12'), true);
    });

    test('isValidPasswordStrict should return true for valid passwords', () {
      expect(Validators.isValidPasswordStrict('Password123'), true);
      expect(Validators.isValidPasswordStrict('Test1234'), true);
    });

    test('isValidPasswordStrict should return false for invalid passwords', () {
      expect(Validators.isValidPasswordStrict('short'), false);
      expect(Validators.isValidPasswordStrict('nouppercase123'), false);
      expect(Validators.isValidPasswordStrict('NOLOWERCASE123'), false);
      expect(Validators.isValidPasswordStrict('NoNumbers'), false);
    });

    test('isNotEmpty should return true for non-empty strings', () {
      expect(Validators.isNotEmpty('test'), true);
      expect(Validators.isNotEmpty('  test  '), true);
    });

    test('isNotEmpty should return false for empty strings', () {
      expect(Validators.isNotEmpty(null), false);
      expect(Validators.isNotEmpty(''), false);
      expect(Validators.isNotEmpty('   '), false);
    });
  });
}
