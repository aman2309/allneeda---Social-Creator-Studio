import '../../domain/entities/user_registration_response.dart';

String? _asString(dynamic value) => value?.toString();

int? _asInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '');
}

/// User registration response model
class UserRegistrationResponseModel extends UserRegistrationResponse {
  const UserRegistrationResponseModel({
    required super.success,
    super.message,
    super.data,
  });

  factory UserRegistrationResponseModel.fromJson(Map<String, dynamic> json) {
    // Extract user data from nested structure: data.user
    Map<String, dynamic>? userData;
    if (json['data'] is Map<String, dynamic>) {
      final data = json['data'] as Map<String, dynamic>;
      // Check if user is nested under data.user
      if (data['user'] is Map<String, dynamic>) {
        userData = data['user'] as Map<String, dynamic>;
      } else {
        // Fallback: use data directly if user is not nested
        userData = data;
      }
    }

    return UserRegistrationResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: userData != null
          ? UserRegistrationDataModel.fromJson(userData)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (data != null) 'data': (data as UserRegistrationDataModel).toJson(),
    };
  }
}

/// User registration data model
class UserRegistrationDataModel extends UserRegistrationData {
  const UserRegistrationDataModel({
    required super.firstName,
    required super.lastName,
    super.email,
    super.password,
    required super.phoneNo,
    super.countryCode,
    required super.dob,
    required super.isAgreeTermsConditions,
    required super.roleId,
    super.languageId,
    super.countryId,
    super.stateId,
    super.cityId,
    required super.status,
    required super.isLoginPermissions,
    required super.permissionsDeviceLocation,
    super.hobby,
    required super.registrationType,
    required super.passwordChangeOTPVerified,
    super.invitedBy,
    super.createdBy,
    super.updatedBy,
    super.id,
    super.createdAt,
    super.updatedAt,
    super.referralCode,
    super.userId,
    super.otp,
    super.expiresAt,
    super.userCreated,
    super.pendingRegistrationId,
  });

  factory UserRegistrationDataModel.fromJson(Map<String, dynamic> json) {
    return UserRegistrationDataModel(
      firstName: _asString(json['firstName']) ?? '',
      lastName: _asString(json['lastName']) ?? '',
      email: _asString(json['Email']) ?? _asString(json['email']),
      password: _asString(json['password']),
      phoneNo: _asString(json['phoneNo']) ?? '',
      countryCode: _asString(json['countryCode']),
      dob: _asString(json['dob']) ?? '',
      isAgreeTermsConditions: json['isAgreeTermsConditions'] as bool? ?? false,
      roleId: _asInt(json['role_id']) ?? 2,
      languageId: _asInt(json['language_id']),
      countryId: _asInt(json['country_id']),
      stateId: _asInt(json['state_id']),
      cityId: _asInt(json['city_id']),
      status: json['status'] as bool? ?? true,
      isLoginPermissions: json['Islogin_permissions'] as bool? ?? true,
      permissionsDeviceLocation:
          json['Permissions_DeviceLocation'] as bool? ?? false,
      hobby: json['hobby'] as List<dynamic>?,
      registrationType: json['RegistrationType'] as String? ?? 'Individual',
      passwordChangeOTPVerified:
          json['passwordChangeOTPVerified'] as bool? ?? false,
      invitedBy: _asString(json['invitedBy']),
      createdBy: _asString(json['created_by']),
      updatedBy: _asString(json['updated_by']),
      id: _asString(json['_id']),
      createdAt: _asString(json['created_at']),
      updatedAt: _asString(json['updated_at']),
      referralCode: _asString(json['ReferralCode']),
      userId: _asInt(json['user_id']),
      otp: _asString(json['otp']),
      expiresAt: _asString(json['expiresAt']),
      userCreated: json['userCreated'] as bool?,
      pendingRegistrationId: _asString(json['pendingRegistrationId']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      if (email != null) 'email': email,
      if (password != null) 'password': password,
      'phoneNo': phoneNo,
      if (countryCode != null) 'countryCode': countryCode,
      'dob': dob,
      'isAgreeTermsConditions': isAgreeTermsConditions,
      'role_id': roleId,
      if (languageId != null) 'language_id': languageId,
      if (countryId != null) 'country_id': countryId,
      if (stateId != null) 'state_id': stateId,
      if (cityId != null) 'city_id': cityId,
      'status': status,
      'Islogin_permissions': isLoginPermissions,
      'Permissions_DeviceLocation': permissionsDeviceLocation,
      if (hobby != null) 'hobby': hobby,
      'RegistrationType': registrationType,
      'passwordChangeOTPVerified': passwordChangeOTPVerified,
      if (invitedBy != null) 'invitedBy': invitedBy,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) '_id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (referralCode != null) 'ReferralCode': referralCode,
      if (userId != null) 'user_id': userId,
      if (otp != null) 'otp': otp,
      if (expiresAt != null) 'expiresAt': expiresAt,
      if (userCreated != null) 'userCreated': userCreated,
      if (pendingRegistrationId != null)
        'pendingRegistrationId': pendingRegistrationId,
    };
  }
}
