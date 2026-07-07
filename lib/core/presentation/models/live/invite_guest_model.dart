class InviteGuestModel {
  final String id;
  final int userId;
  final String firstName;
  final String lastName;
  final String? email;
  final String inviteStatus;

  InviteGuestModel({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.email,
    required this.inviteStatus,
  });

  String get fullName => "$firstName $lastName".trim();

  factory InviteGuestModel.fromJson(Map<String, dynamic> json) {
    return InviteGuestModel(
      id: json["_id"] ?? "",
      userId: json["user_id"] ?? 0,
      firstName: json["firstName"] ?? "",
      lastName: json["lastName"] ?? "",
      email: json["Email"],
      inviteStatus: json["inviteStatus"] ?? "not_invited",
    );
  }
}
