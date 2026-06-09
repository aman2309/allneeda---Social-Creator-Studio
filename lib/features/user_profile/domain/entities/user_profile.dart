import 'role.dart';
import 'wallet.dart';

/// User profile entity
class UserProfile {
  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.dob,
    required this.isAgreeTermsConditions,
    required this.roleId,
    required this.status,
    required this.isLoginPermissions,
    required this.permissionsDeviceLocation,
    required this.registrationType,
    required this.referralCode,
    required this.userId,
    required this.freeTrialPlan,
    this.languageId,
    this.countryId,
    this.stateId,
    this.cityId,
    this.hobby,
    this.invitedBy,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.addresses,
    this.wallet,
    this.bio,
    this.email,
    this.address,
    this.personType,
    this.userImage,
    this.followersCount,
    this.followingCount,
    this.postCount,
    this.likeCount,
    this.influencer,
    this.virtualCoin,
    this.bioPolicies,
    this.personTypePolicies,
    this.firstNamePolicies,
    this.phoneNoPolicies,
    this.dobPolicies,
    this.emailPolicies,
    this.addressPolicies,
    this.hobbyPolicies,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phoneNo;
  final DateTime dob;
  final bool isAgreeTermsConditions;
  final Role roleId;
  final bool status;
  final bool isLoginPermissions;
  final bool permissionsDeviceLocation;
  final String registrationType;
  final String referralCode;
  final int userId;
  final bool freeTrialPlan;
  final int? languageId;
  final int? countryId;
  final int? stateId;
  final int? cityId;
  final List<dynamic>? hobby;
  final String? invitedBy;
  final int? createdBy;
  final int? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<dynamic>? addresses;
  final Wallet? wallet;
  final String? bio;
  final String? email;
  final String? address;
  final String? personType;
  final String? userImage;
  final int? followersCount;
  final int? followingCount;
  final int? postCount;
  final int? likeCount;

  /// Influencer data - if not null, user is already an influencer
  final Map<String, dynamic>? influencer;

  /// Virtual coin balance for gifts
  final int? virtualCoin;

  /// Visibility policies: "Everyone", "Friends", "Only Me"
  final String? bioPolicies;
  final String? personTypePolicies;
  final String? firstNamePolicies;
  final String? phoneNoPolicies;
  final String? dobPolicies;
  final String? emailPolicies;
  final String? addressPolicies;
  final String? hobbyPolicies;
}

/// User profile response entity
class UserProfileResponse {
  const UserProfileResponse({required this.success, this.message, this.data});

  final bool success;
  final String? message;
  final UserProfile? data;
}

/// Users response entity (paginated list of users)
class UsersResponse {
  const UsersResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
    required this.timestamp,
  });

  final bool success;
  final String message;
  final List<UserProfile> data;
  final Pagination pagination;
  final DateTime timestamp;
}

/// Pagination entity
class Pagination {
  const Pagination({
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
}
