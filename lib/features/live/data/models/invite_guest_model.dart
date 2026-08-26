import '../../domain/entities/invite_guest.dart';

class InviteGuestModel extends InviteGuest {
  InviteGuestModel({
    required super.id,
    required super.userId,
    required super.firstName,
    required super.lastName,
    super.email,
    required super.inviteStatus,
  });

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
