import 'package:flutter/cupertino.dart';

import '../../domain/entities/role.dart';
import '../../domain/entities/user_profile.dart';
import 'role_model.dart';
import 'wallet_model.dart';

/// User profile data model
class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.phoneNo,
    required super.dob,
    required super.isAgreeTermsConditions,
    required super.roleId,
    required super.status,
    required super.isLoginPermissions,
    required super.permissionsDeviceLocation,
    required super.registrationType,
    required super.referralCode,
    required super.userId,
    required super.freeTrialPlan,
    super.languageId,
    super.countryId,
    super.stateId,
    super.cityId,
    super.hobby,
    super.invitedBy,
    super.createdBy,
    super.updatedBy,
    super.createdAt,
    super.updatedAt,
    super.addresses,
    super.wallet,
    super.bio,
    super.email,
    super.address,
    super.personType,
    super.userImage,
    super.followersCount,
    super.followingCount,
    super.postCount,
    super.likeCount,
    super.influencer,
    super.virtualCoin,
    super.bioPolicies,
    super.personTypePolicies,
    super.firstNamePolicies,
    super.phoneNoPolicies,
    super.dobPolicies,
    super.emailPolicies,
    super.addressPolicies,
    super.hobbyPolicies,
  });

  static String? _parsePolicy(
    Map<String, dynamic> json,
    String key1,
    String key2,
    String key3,
  ) {
    return json[key1] as String? ??
        json[key2] as String? ??
        json[key3] as String?;
  }

  /// Helper method to extract int from JSON value that can be int, Map (with user_id), or null
  static int? _extractIntFromJson(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is Map<String, dynamic>) {
      final v = value['user_id'] ?? value['userId'];
      if (v is int) return v;
      if (v is String) return int.tryParse(v);
    }
    return null;
  }

  static int? _parseOptionalInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// Parse id from JSON - handles both string and int (some APIs return numeric id)
  static String _parseId(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is int) return value.toString();
    return '';
  }

  /// Parse userId from JSON - handles user_id, userId, and both int/string
  static int _parseUserId(Map<String, dynamic> json) {
    final v = json['user_id'] ?? json['userId'];
    if (v == null) return 0;
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  /// Helper method to parse role_id which can be int or Map
  static Role _parseRoleId(dynamic roleId) {
    if (roleId == null) {
      return const RoleModel(id: '', name: '', status: true, roleId: 0);
    }
    if (roleId is int) {
      return RoleModel(id: '', name: '', status: true, roleId: roleId);
    }
    if (roleId is Map<String, dynamic>) {
      return RoleModel.fromJson(roleId);
    }
    return const RoleModel(id: '', name: '', status: true, roleId: 0);
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: _parseId(json['_id'] ?? json['id']),
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phoneNo: json['phoneNo'] as String? ?? '',
      dob: json['dob'] != null
          ? DateTime.tryParse(json['dob'] as String) ?? DateTime.now()
          : DateTime.now(),
      isAgreeTermsConditions: json['isAgreeTermsConditions'] as bool? ?? false,
      roleId: _parseRoleId(json['role_id']),
      status: json['status'] as bool? ?? true,
      isLoginPermissions: json['Islogin_permissions'] as bool? ?? true,
      permissionsDeviceLocation:
          json['Permissions_DeviceLocation'] as bool? ?? false,
      registrationType: json['RegistrationType'] as String? ?? 'Individual',
      referralCode: json['ReferralCode'] as String? ?? '',
      userId: _parseUserId(json),
      freeTrialPlan: json['freeTrialPlan'] as bool? ?? false,
      languageId: json['language_id'] as int?,
      countryId: json['country_id'] as int?,
      stateId: json['state_id'] as int?,
      cityId: json['city_id'] as int?,
      hobby: json['hobby'] as List<dynamic>?,
      invitedBy: json['invitedBy'] as String?,
      createdBy: _extractIntFromJson(json['created_by']),
      updatedBy: _extractIntFromJson(json['updated_by']),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      addresses: json['addresses'] as List<dynamic>?,
      wallet: json['wallet'] != null
          ? WalletModel.fromJson(json['wallet'] as Map<String, dynamic>)
          : null,
      bio: json['Bio'] as String? ?? json['bio'] as String?,
      email: json['Email'] as String? ?? json['email'] as String?,
      address: json['address'] as String?,
      personType: json['personType'] as String?,
      userImage: json['user_image'] as String? ?? json['userImage'] as String?,
      followersCount: _parseOptionalInt(
        json['followerCount'] ?? json['followersCount'],
      ),
      followingCount: _parseOptionalInt(json['followingCount']),
      postCount: json['postCount'] as int?,
      likeCount: json['likeCount'] as int?,
      influencer: json['influencer'] as Map<String, dynamic>?,
      virtualCoin: json['virtualCoin'] as int?,
      bioPolicies: _parsePolicy(
        json,
        'bioPolicies',
        'BioPolicies',
        'bio_policies',
      ),
      personTypePolicies: _parsePolicy(
        json,
        'personTypePolicies',
        'PersonTypePolicies',
        'person_type_policies',
      ),
      firstNamePolicies: _parsePolicy(
        json,
        'firstNamePolicies',
        'FirstNamePolicies',
        'first_name_policies',
      ),
      phoneNoPolicies: _parsePolicy(
        json,
        'phoneNoPolicies',
        'PhoneNoPolicies',
        'phone_no_policies',
      ),
      dobPolicies: _parsePolicy(
        json,
        'dobPolicies',
        'DobPolicies',
        'dob_policies',
      ),
      emailPolicies: _parsePolicy(
        json,
        'emailPolicies',
        'EmailPolicies',
        'email_policies',
      ),
      addressPolicies: _parsePolicy(
        json,
        'addressPolicies',
        'AddressPolicies',
        'address_policies',
      ),
      hobbyPolicies: _parsePolicy(
        json,
        'hobbyPolicies',
        'HobbyPolicies',
        'hobby_policies',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNo': phoneNo,
      'dob': dob.toIso8601String(),
      'isAgreeTermsConditions': isAgreeTermsConditions,
      'role_id': (roleId as RoleModel).toJson(),
      'status': status,
      'Islogin_permissions': isLoginPermissions,
      'Permissions_DeviceLocation': permissionsDeviceLocation,
      'RegistrationType': registrationType,
      'ReferralCode': referralCode,
      'user_id': userId,
      'freeTrialPlan': freeTrialPlan,
      if (languageId != null) 'language_id': languageId,
      if (countryId != null) 'country_id': countryId,
      if (stateId != null) 'state_id': stateId,
      if (cityId != null) 'city_id': cityId,
      if (hobby != null) 'hobby': hobby,
      if (invitedBy != null) 'invitedBy': invitedBy,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt?.toIso8601String(),
      if (addresses != null) 'addresses': addresses,
      if (wallet != null) 'wallet': (wallet as WalletModel).toJson(),
      if (bio != null) 'Bio': bio,
      if (email != null) 'Email': email,
      if (address != null) 'address': address,
      if (personType != null) 'personType': personType,
      if (userImage != null) 'user_image': userImage,
      if (followersCount != null) 'followerCount': followersCount,
      if (followingCount != null) 'followingCount': followingCount,
      if (postCount != null) 'postCount': postCount,
      if (likeCount != null) 'likeCount': likeCount,
      if (influencer != null) 'influencer': influencer,
    };
  }
}

/// User profile response data model
class UserProfileResponseModel extends UserProfileResponse {
  const UserProfileResponseModel({
    required super.success,
    super.message,
    super.data,
  });

  factory UserProfileResponseModel.fromJson(Map<String, dynamic> json) {
    return UserProfileResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] != null
          ? UserProfileModel.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (data != null) 'data': (data as UserProfileModel).toJson(),
    };
  }
}

/// Paginated users response model
// class UsersResponseModel {
//   const UsersResponseModel({
//     required this.success,
//     required this.message,
//     required this.data,
//     required this.pagination,
//     required this.timestamp,
//   });
//
//   final bool success;
//   final String message;
//   final List<UserProfileModel> data;
//   final PaginationModel pagination;
//   final DateTime timestamp;
//
//   factory UsersResponseModel.fromJson(Map<String, dynamic> json) {
//     // Support both 'data' and 'Data' (Pascal case) for API response
//     final dataList =
//         json['data'] as List<dynamic>? ?? json['Data'] as List<dynamic>? ?? [];
//     final parsedData = <UserProfileModel>[];
//     for (final e in dataList) {
//       if (e is! Map<String, dynamic>) continue;
//       try {
//         parsedData.add(UserProfileModel.fromJson(e));
//       // } catch (_) {
//       //   // Skip items that fail to parse - avoids losing entire list for one bad item
//       // }
//       } catch (e, s) {
//         debugPrint("================================");
//         debugPrint("USER PARSE FAILED");
//         debugPrint("Error : $e");
//         debugPrint("Stack : $s");
//         debugPrint("User Json : $e");
//         debugPrint("================================");
//
//         rethrow;
//       }
//     }
//     return UsersResponseModel(
//       success: json['success'] as bool? ?? false,
//       message: json['message'] as String? ?? '',
//       data: parsedData,
//       pagination: json['pagination'] != null
//           ? PaginationModel.fromJson(json['pagination'] as Map<String, dynamic>)
//           : const PaginationModel(),
//       timestamp: json['timestamp'] != null
//           ? DateTime.parse(json['timestamp'] as String)
//           : DateTime.now(),
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'success': success,
//       'message': message,
//       'data': data.map((e) => e.toJson()).toList(),
//       'pagination': pagination.toJson(),
//       'timestamp': timestamp.toIso8601String(),
//     };
//   }
// }

class UsersResponseModel {
  const UsersResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
    required this.timestamp,
  });

  final bool success;
  final String message;
  final List<UserProfileModel> data;
  final PaginationModel pagination;
  final DateTime timestamp;

  factory UsersResponseModel.fromJson(Map<String, dynamic> json) {
    final dataList =
        (json['data'] as List<dynamic>?) ??
            (json['Data'] as List<dynamic>?) ??
            const [];

    final parsedData = <UserProfileModel>[];

    debugPrint("========================================");
    debugPrint("UsersResponseModel.fromJson()");
    debugPrint("Total API Users : ${dataList.length}");
    debugPrint("========================================");

    for (int i = 0; i < dataList.length; i++) {
      final item = dataList[i];

      if (item is! Map<String, dynamic>) {
        debugPrint("Skip Index $i -> Invalid Item");
        continue;
      }

      try {
        final user = UserProfileModel.fromJson(item);

        parsedData.add(user);

        debugPrint(
          "✅ Parsed : ${user.firstName} ${user.lastName} | userId=${user.userId} | mongoId=${user.id}",
        );
      } catch (error, stack) {
        debugPrint("========================================");
        debugPrint("❌ USER PARSE FAILED");
        debugPrint("Index : $i");
        debugPrint("Error : $error");
        debugPrint("JSON : $item");
        debugPrint(stack.toString());
        debugPrint("========================================");

        /// Skip only this invalid user.
        continue;
      }
    }

    debugPrint("========================================");
    debugPrint("Successfully Parsed : ${parsedData.length}");
    debugPrint("========================================");

    return UsersResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: parsedData,
      pagination: json['pagination'] != null
          ? PaginationModel.fromJson(
        json['pagination'] as Map<String, dynamic>,
      )
          : const PaginationModel(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
/// Pagination model
class PaginationModel {
  const PaginationModel({
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.itemsPerPage = 10,
    this.hasNextPage = false,
    this.hasPrevPage = false,
  });

  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      currentPage: json['currentPage'] as int? ?? 1,
      totalPages: json['totalPages'] as int? ?? 1,
      totalItems: json['totalItems'] as int? ?? 0,
      itemsPerPage: json['itemsPerPage'] as int? ?? 10,
      hasNextPage: json['hasNextPage'] as bool? ?? false,
      hasPrevPage: json['hasPrevPage'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentPage': currentPage,
      'totalPages': totalPages,
      'totalItems': totalItems,
      'itemsPerPage': itemsPerPage,
      'hasNextPage': hasNextPage,
      'hasPrevPage': hasPrevPage,
    };
  }
}
