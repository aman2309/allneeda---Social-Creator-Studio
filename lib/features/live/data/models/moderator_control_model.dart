import '../../domain/entities/moderator_control.dart';

class ModeratorControlModel extends ModeratorControl {
  const ModeratorControlModel({
    required super.canRemoveViewers,
    required super.canAddModerator,
    required super.canInviteGuests,
    required super.canAcceptGuestRequests,
    required super.canAddEffects,
    required super.canShareLive,
  });

  factory ModeratorControlModel.fromJson(Map<String, dynamic> json) {
    return ModeratorControlModel(
      canRemoveViewers: json["canRemoveViewers"] == true,
      canAddModerator: json["canAddModerator"] == true,
      canInviteGuests: json["canInviteGuests"] == true,
      canAcceptGuestRequests: json["canAcceptGuestRequests"] == true,
      canAddEffects: json["canAddEffects"] == true,
      canShareLive: json["canShareLive"] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "canRemoveViewers": canRemoveViewers,
      "canAddModerator": canAddModerator,
      "canInviteGuests": canInviteGuests,
      "canAcceptGuestRequests": canAcceptGuestRequests,
      "canAddEffects": canAddEffects,
      "canShareLive": canShareLive,
    };
  }
}
