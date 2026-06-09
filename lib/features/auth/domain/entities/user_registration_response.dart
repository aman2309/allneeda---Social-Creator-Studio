/// User registration response entity
class UserRegistrationResponse {
  const UserRegistrationResponse({
    required this.success,
    this.message,
    this.data,
  });

  final bool success;
  final String? message;
  final UserRegistrationData? data;
}

/// User registration data entity
class UserRegistrationData {
  const UserRegistrationData({
    required this.firstName,
    required this.lastName,
    this.email,
    this.password,
    required this.phoneNo,
    this.countryCode,
    required this.dob,
    required this.isAgreeTermsConditions,
    required this.roleId,
    this.languageId,
    this.countryId,
    this.stateId,
    this.cityId,
    required this.status,
    required this.isLoginPermissions,
    required this.permissionsDeviceLocation,
    this.hobby,
    required this.registrationType,
    required this.passwordChangeOTPVerified,
    this.invitedBy,
    this.createdBy,
    this.updatedBy,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.referralCode,
    this.userId,
    this.otp,
    this.expiresAt,
    this.userCreated,
    this.pendingRegistrationId,
  });

  final String firstName;
  final String lastName;
  final String? email;
  final String? password;
  final String phoneNo;
  final String? countryCode;
  final String dob;
  final bool isAgreeTermsConditions;
  final int roleId;
  final int? languageId;
  final int? countryId;
  final int? stateId;
  final int? cityId;
  final bool status;
  final bool isLoginPermissions;
  final bool permissionsDeviceLocation;
  final List<dynamic>? hobby;
  final String registrationType;
  final bool passwordChangeOTPVerified;
  final String? invitedBy;
  final String? createdBy;
  final String? updatedBy;
  final String? id;
  final String? createdAt;
  final String? updatedAt;
  final String? referralCode;
  final int? userId;
  final String? otp;
  final String? expiresAt;
  final bool? userCreated;
  final String? pendingRegistrationId;
}
