import '../../domain/entities/moderator.dart';

class ModeratorModel extends Moderator {
  ModeratorModel({
    required super.id,
    required super.userId,
    required super.firstName,
    required super.lastName,
    super.email,
    required super.moderatorStatus,
  });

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
