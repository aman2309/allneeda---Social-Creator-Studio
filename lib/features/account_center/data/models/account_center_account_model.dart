/// A single account entry inside the Account Center (personal, creator, or
/// partner account). Shape matches `GET /user/accountCenter` list items.
class AccountCenterAccountModel {
  const AccountCenterAccountModel({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.displayName,
    required this.userImage,
    required this.phoneNo,
    required this.email,
    required this.isActive,
    required this.isCurrent,
    this.partnerType,
  });

  final int userId;
  final String firstName;
  final String lastName;
  final String displayName;
  final String? userImage;
  final String phoneNo;
  final String email;
  final bool isActive;
  final bool isCurrent;

  /// Only present for partner accounts (e.g. "Community Partner").
  final String? partnerType;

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
