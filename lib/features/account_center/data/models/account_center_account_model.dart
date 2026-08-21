import '../../domain/entities/account_center_account.dart';

/// A single account entry inside the Account Center (personal, creator, or
/// partner account). Shape matches `GET /user/accountCenter` list items.
class AccountCenterAccountModel extends AccountCenterAccount {
  const AccountCenterAccountModel({
    required super.userId,
    required super.firstName,
    required super.lastName,
    required super.displayName,
    required super.userImage,
    required super.phoneNo,
    required super.email,
    required super.isActive,
    required super.isCurrent,
    super.partnerType,
  });

  factory AccountCenterAccountModel.fromJson(Map<String, dynamic> json) {
    return AccountCenterAccountModel(
      userId: json['user_id'] as int? ?? 0,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      userImage: json['user_image'] as String?,
      phoneNo: json['phoneNo'] as String? ?? '',
      email: json['Email'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
      isCurrent: json['isCurrent'] as bool? ?? false,
      partnerType: json['partnerType'] as String?,
    );
  }
}
