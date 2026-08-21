import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/create_account_result.dart';
import '../repositories/account_center_repository.dart';

class CreateAccountParams {
  const CreateAccountParams({
    required this.accountType,
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.email,
    required this.dob,
    this.referralCode,
    required this.isAgreeTermsConditions,
  });

  final String accountType;
  final String firstName;
  final String lastName;
  final String phoneNo;
  final String email;
  final String dob;
  final String? referralCode;
  final bool isAgreeTermsConditions;
}

/// Use case for creating a new account linked into the current account group
/// (`POST /auth/createAccount`).
class CreateAccount {
  CreateAccount(this.repository);

  final AccountCenterRepository repository;

  Future<Either<Failure, CreateAccountResult>> call(
    CreateAccountParams params,
  ) {
    return repository.createAccount(
      accountType: params.accountType,
      firstName: params.firstName,
      lastName: params.lastName,
      phoneNo: params.phoneNo,
      email: params.email,
      dob: params.dob,
      referralCode: params.referralCode,
      isAgreeTermsConditions: params.isAgreeTermsConditions,
    );
  }
}
