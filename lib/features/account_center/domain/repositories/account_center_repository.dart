import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/account_auth_session.dart';
import '../entities/account_center_data.dart';
import '../entities/create_account_result.dart';

/// Account Center repository interface.
abstract class AccountCenterRepository {
  Future<Either<Failure, AccountCenterData>> getAccountCenter();

  Future<Either<Failure, AccountAuthSession>> switchAccount(int userId);

  Future<Either<Failure, CreateAccountResult>> createAccount({
    required String accountType,
    required String firstName,
    required String lastName,
    required String phoneNo,
    required String email,
    required String dob,
    String? referralCode,
    required bool isAgreeTermsConditions,
  });

  Future<Either<Failure, AccountAuthSession>> verifySignupOtp({
    required String phoneNo,
    required String email,
    required String phoneOtp,
    required String emailOtp,
  });

  Future<Either<Failure, Unit>> updateInterests(List<String> interests);

  Future<Either<Failure, Unit>> skipInterests();
}
