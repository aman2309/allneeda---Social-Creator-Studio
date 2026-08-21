/// A single account entry inside the Account Center (personal, creator, or
/// partner account).
class AccountCenterAccount {
  const AccountCenterAccount({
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
}
