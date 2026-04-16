// import 'package:flutter_test/flutter_test.dart';
// import 'package:mr_amani_customer_app/core/utils/validators.dart';
//
// void main() {
//   group('Validators', () {
//     test('isValidEmail should return true for valid emails', () {
//       expect(Validators.isValidEmail('test@example.com'), true);
//       expect(Validators.isValidEmail('user.name@domain.co.uk'), true);
//     });
//
//     test('isValidEmail should return false for invalid emails', () {
//       expect(Validators.isValidEmail('invalid'), false);
//       expect(Validators.isValidEmail('test@'), false);
//       expect(Validators.isValidEmail('@example.com'), false);
//     });
//
//     test('isValidPhone should return true for valid phones', () {
//       expect(Validators.isValidPhone('1234567890'), true);
//       expect(Validators.isValidPhone('+1234567890'), true);
//     });
//
//     test('isValidPassword should return true for valid passwords', () {
//       expect(Validators.isValidPassword('Password123'), true);
//       expect(Validators.isValidPassword('Test1234'), true);
//     });
//
//     test('isValidPassword should return false for invalid passwords', () {
//       expect(Validators.isValidPassword('short'), false);
//       expect(Validators.isValidPassword('nouppercase123'), false);
//       expect(Validators.isValidPassword('NOLOWERCASE123'), false);
//       expect(Validators.isValidPassword('NoNumbers'), false);
//     });
//
//     test('isNotEmpty should return true for non-empty strings', () {
//       expect(Validators.isNotEmpty('test'), true);
//       expect(Validators.isNotEmpty('  test  '), true);
//     });
//
//     test('isNotEmpty should return false for empty strings', () {
//       expect(Validators.isNotEmpty(null), false);
//       expect(Validators.isNotEmpty(''), false);
//       expect(Validators.isNotEmpty('   '), false);
//     });
//   });
// }
//
