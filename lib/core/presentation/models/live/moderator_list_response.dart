import 'moderator_model.dart';

class ModeratorListResponse {
  final List<ModeratorModel> moderators;
  final List<ModeratorModel> addMore;

  ModeratorListResponse({
    required this.moderators,
    required this.addMore,
  });

  factory ModeratorListResponse.fromJson(Map<String, dynamic> json) {
    return ModeratorListResponse(
      moderators: (json["moderators"] as List? ?? [])
          .map((e) => ModeratorModel.fromJson(e))
          .toList(),
      addMore: (json["addMore"] as List? ?? [])
          .map((e) => ModeratorModel.fromJson(e))
          .toList(),
    );
  }
}