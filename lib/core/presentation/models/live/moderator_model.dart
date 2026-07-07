class ModeratorModel {
  final String id;
  final int userId;
  final String firstName;
  final String lastName;
  final String? email;
  final String moderatorStatus;

  ModeratorModel({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.email,
    required this.moderatorStatus,
  });

  String get fullName => "$firstName $lastName".trim();

  bool get invited => moderatorStatus == "pending";

  factory ModeratorModel.fromJson(Map<String, dynamic> json) {
    return ModeratorModel(
      id: json["_id"] ?? "",
      userId: json["user_id"] ?? 0,
      firstName: json["firstName"] ?? "",
      lastName: json["lastName"] ?? "",
      email: json["Email"],
      moderatorStatus: json["moderatorStatus"] ?? "not_invited",
    );
  }
}