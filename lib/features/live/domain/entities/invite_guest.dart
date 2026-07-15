class InviteGuest {
  final String id;
  final int userId;
  final String firstName;
  final String lastName;
  final String? email;
  final String inviteStatus;

  InviteGuest({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.email,
    required this.inviteStatus,
  });

  String get fullName => "$firstName $lastName".trim();
}
