import '../../domain/entities/guest_request.dart';

class GuestRequestModel extends GuestRequest {
  GuestRequestModel({
    required super.requestId,
    required super.userId,
    required super.status,
    required super.isMuted,
    super.joinedAt,
    super.leftAt,
    required super.user,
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
      leftAt: json["leftAt"] != null ? DateTime.tryParse(json["leftAt"]) : null,
      user: RequestUserModel.fromJson(json["user"] ?? {}),
    );
  }
}

class RequestUserModel extends RequestUser {
  RequestUserModel({
    required super.id,
    required super.userId,
    required super.firstName,
    required super.lastName,
    super.email,
  });

  factory RequestUserModel.fromJson(Map<String, dynamic> json) {
    return RequestUserModel(
      id: json["_id"] ?? "",
      userId: json["user_id"] ?? 0,
      firstName: json["firstName"] ?? "",
      lastName: json["lastName"] ?? "",
      email: json["Email"],
    );
  }
}
