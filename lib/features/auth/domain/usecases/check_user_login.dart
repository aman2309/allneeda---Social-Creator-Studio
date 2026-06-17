import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_login_response.dart';
import '../repositories/auth_repository.dart';

/// Use case for checking if user exists
class CheckUserLogin {
  CheckUserLogin(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserLoginResponse>> call(Params params) async {
    return _repository.checkUserLogin(params.phoneNo, params.countryCode);
  }
}

/// Parameters for CheckUserLogin use case
class Params extends Equatable {
  const Params({required this.phoneNo, required this.countryCode});

  final String phoneNo;
  final String countryCode;

  @override
  List<Object> get props => [phoneNo, countryCode];
}

class CheckUserEmailLogin {
  CheckUserEmailLogin(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserLoginResponse>> call(EmailParams params) async {
    return _repository.checkUserEmailLogin(params.email);
  }
}
class EmailParams extends Equatable {
  const EmailParams({required this.email, });

  final String email;

  @override
  List<Object> get props => [email];
}

