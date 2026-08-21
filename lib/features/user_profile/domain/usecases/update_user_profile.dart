import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';

/// Policy values for profile field visibility (API: Everyone, Friends, Only Me)
class ProfileFieldPolicy {
  static const String everyone = 'Everyone';
  static const String friends = 'Friends';
  static const String onlyMe = 'Only Me';
}

class UpdateUserProfileParams {
  const UpdateUserProfileParams({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.dob,
    required this.isAgreeTermsConditions,
    required this.roleId,
    required this.status,
    required this.isLoginPermissions,
    required this.permissionsDeviceLocation,
    required this.freeTrialPlan,
    required this.registrationType,
    this.businessName,
    this.businessRegistrationNo,
    this.bio,
    this.email,
    this.address,
    this.hobby,
    this.personType,
    this.userImage,
    this.country,
    this.firstNamePolicies,
    this.lastNamePolicies,
    this.phoneNoPolicies,
    this.dobPolicies,
    this.emailPolicies,
    this.addressPolicies,
    this.hobbyPolicies,
    this.bioPolicies,
    this.personTypePolicies,
  });

  final int userId;
  final String firstName;
  final String lastName;
  final String phoneNo;
  final DateTime dob;
  final bool isAgreeTermsConditions;
  final int roleId;
  final bool status;
  final bool isLoginPermissions;
  final bool permissionsDeviceLocation;
  final bool freeTrialPlan;
  final String registrationType;

  final String? businessName;
  final String? businessRegistrationNo;
  final String? bio;
  final String? email;
  final String? address;
  final List<String>? hobby;
  final String? personType;
  final String? userImage;
  final String? country;

  /// Visibility policies: Everyone, Friends, Only Me
  final String? firstNamePolicies;
  final String? lastNamePolicies;
  final String? phoneNoPolicies;
  final String? dobPolicies;
  final String? emailPolicies;
  final String? addressPolicies;
  final String? hobbyPolicies;
  final String? bioPolicies;
  final String? personTypePolicies;
}

/// Use case for updating user profile
class UpdateUserProfile {
  UpdateUserProfile(this.repository);

  final UserProfileRepository repository;

  Future<Either<Failure, UserProfileResponse>> call(
    UpdateUserProfileParams params,
  ) async {
    return repository.updateUserProfile(params);
  }
}
