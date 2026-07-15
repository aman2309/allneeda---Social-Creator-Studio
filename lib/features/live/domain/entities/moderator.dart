class Moderator {
  final String id;
  final int userId;
  final String firstName;
  final String lastName;
  final String? email;
  final String moderatorStatus;

  Moderator({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.email,
    required this.moderatorStatus,
  });

  String get fullName => "$firstName $lastName".trim();

  bool get invited => moderatorStatus == "pending";
}
