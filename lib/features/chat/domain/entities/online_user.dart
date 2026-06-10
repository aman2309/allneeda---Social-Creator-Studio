/// Online user entity
class OnlineUser {
  const OnlineUser({
    required this.userId,
    this.firstName,
    this.lastName,
    this.businessName,
  });

  final int userId;
  final String? firstName;
  final String? lastName;
  final String? businessName;
}

