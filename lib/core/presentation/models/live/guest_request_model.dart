class GuestRequestModel {
  final String requestId;
  final String userId;
  final String status;
  final bool isMuted;
  final DateTime? joinedAt;
  final DateTime? leftAt;
  final RequestUser user;

  GuestRequestModel({
    required this.requestId,
    required this.userId,
    required this.status,
    required this.isMuted,
    required this.joinedAt,
    required this.leftAt,
    required this.user,
  });

  factory GuestRequestModel.fromJson(Map<String, dynamic> json) {
    return GuestRequestModel(
      requestId: json["_id"] ?? "",
      userId: json["userId"] ?? "",
      status: json["status"] ?? "",
      isMuted: json["isMuted"] ?? false,
      joinedAt: json["joinedAt"] != null
          ? DateTime.tryParse(json["joinedAt"])
          : null,
      leftAt: json["leftAt"] != null
          ? DateTime.tryParse(json["leftAt"])
          : null,
      user: RequestUser.fromJson(json["user"] ?? {}),
    );
  }
}

class RequestUser {
  final String id;
  final int userId;
  final String firstName;
  final String lastName;
  final String? email;

  RequestUser({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    this.email,
  });

  String get fullName => "$firstName $lastName".trim();

  factory RequestUser.fromJson(Map<String, dynamic> json) {
    return RequestUser(
      id: json["_id"] ?? "",
      userId: json["user_id"] ?? 0,
      firstName: json["firstName"] ?? "",
      lastName: json["lastName"] ?? "",
      email: json["Email"],
    );
  }
}