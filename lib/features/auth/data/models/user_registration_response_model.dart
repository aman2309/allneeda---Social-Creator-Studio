import '../../domain/entities/user_registration_response.dart';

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
    if (json['data'] != null) {
      final data = json['data'] as Map<String, dynamic>;
      // Check if user is nested under data.user
      if (data['user'] != null) {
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
    super.password,
    required super.phoneNo,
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
  });

  factory UserRegistrationDataModel.fromJson(Map<String, dynamic> json) {
    return UserRegistrationDataModel(
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      password: json['password'] as String?,
      phoneNo: json['phoneNo'] as String,
      dob: json['dob'] as String,
      isAgreeTermsConditions: json['isAgreeTermsConditions'] as bool? ?? false,
      roleId: json['role_id'] as int? ?? 2,
      languageId: json['language_id'] as int?,
      countryId: json['country_id'] as int?,
      stateId: json['state_id'] as int?,
      cityId: json['city_id'] as int?,
      status: json['status'] as bool? ?? true,
      isLoginPermissions: json['Islogin_permissions'] as bool? ?? true,
      permissionsDeviceLocation:
          json['Permissions_DeviceLocation'] as bool? ?? false,
      hobby: json['hobby'] as List<dynamic>?,
      registrationType: json['RegistrationType'] as String? ?? 'Individual',
      passwordChangeOTPVerified:
          json['passwordChangeOTPVerified'] as bool? ?? false,
      invitedBy: json['invitedBy'] as String?,
      createdBy: json['created_by'] as String?,
      updatedBy: json['updated_by'] as String?,
      id: json['_id'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      referralCode: json['ReferralCode'] as String?,
      userId: json['user_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      if (password != null) 'password': password,
      'phoneNo': phoneNo,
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
    };
  }
}
