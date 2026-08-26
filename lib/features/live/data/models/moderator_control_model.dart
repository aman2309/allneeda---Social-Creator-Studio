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
    final permissions = json["permissions"];
    final controls = permissions is Map<String, dynamic> ? permissions : json;

    return ModeratorControlModel(
      canRemoveViewers: controls["canRemoveViewers"] == true,
      canAddModerator: controls["canAddModerator"] == true,
      canInviteGuests: controls["canInviteGuests"] == true,
      canAcceptGuestRequests: controls["canAcceptGuestRequests"] == true,
      canAddEffects: controls["canAddEffects"] == true,
      canShareLive: controls["canShareLive"] == true,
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
