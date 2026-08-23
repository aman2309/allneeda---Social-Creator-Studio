class Moderator {
  final String id;
  final String userId;
  final String firstName;
  final String lastName;
  final String? email;
  final String? userImage;
  final String moderatorStatus;

  Moderator({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.email,
    this.userImage,
    required this.moderatorStatus,
  });

  String get fullName => "$firstName $lastName".trim();

  bool get invited => moderatorStatus == "pending";
}
