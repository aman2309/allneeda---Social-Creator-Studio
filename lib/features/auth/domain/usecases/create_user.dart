import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_registration_response.dart';
import '../repositories/auth_repository.dart';

/// Use case for creating a new user
class CreateUser {
  CreateUser(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserRegistrationResponse>> call(
    CreateUserParams params,
  ) async {
    return _repository.createUser(
      firstName: params.firstName,
      lastName: params.lastName,
      phoneNo: params.phoneNo,
      dob: params.dob,
      isAgreeTermsConditions: params.isAgreeTermsConditions,
      roleId: params.roleId,
      status: params.status,
      userImage: params.userImage,
      hobby: params.hobby,
    );
  }
}

/// Parameters for CreateUser use case
class CreateUserParams extends Equatable {
  const CreateUserParams({
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.dob,
    required this.isAgreeTermsConditions,
    this.roleId = 2,
    this.status = true,
    this.userImage,
    this.hobby = const [],
  });

  final String firstName;
  final String lastName;
  final String phoneNo;
  final String dob;
  final bool isAgreeTermsConditions;
  final int roleId;
  final bool status;
  final String? userImage;
  final List<String> hobby;

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    phoneNo,
    dob,
    isAgreeTermsConditions,
    roleId,
    status,
    userImage,
    hobby,
  ];
}
