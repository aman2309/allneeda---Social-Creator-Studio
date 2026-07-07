
class ModeratorControlModel {
  final bool canRemoveViewers;
  final bool canAddModerator;
  final bool canInviteGuests;
  final bool canAcceptGuestRequests;
  final bool canAddEffects;
  final bool canShareLive;

  const ModeratorControlModel({
    required this.canRemoveViewers,
    required this.canAddModerator,
    required this.canInviteGuests,
    required this.canAcceptGuestRequests,
    required this.canAddEffects,
    required this.canShareLive,
  });

  factory ModeratorControlModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ModeratorControlModel(
      canRemoveViewers:
      json["canRemoveViewers"] == true,
      canAddModerator:
      json["canAddModerator"] == true,
      canInviteGuests:
      json["canInviteGuests"] == true,
      canAcceptGuestRequests:
      json["canAcceptGuestRequests"] == true,
      canAddEffects:
      json["canAddEffects"] == true,
      canShareLive:
      json["canShareLive"] == true,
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

  ModeratorControlModel copyWith({
    bool? canRemoveViewers,
    bool? canAddModerator,
    bool? canInviteGuests,
    bool? canAcceptGuestRequests,
    bool? canAddEffects,
    bool? canShareLive,
  }) {
    return ModeratorControlModel(
      canRemoveViewers:
      canRemoveViewers ?? this.canRemoveViewers,
      canAddModerator:
      canAddModerator ?? this.canAddModerator,
      canInviteGuests:
      canInviteGuests ?? this.canInviteGuests,
      canAcceptGuestRequests:
      canAcceptGuestRequests ??
          this.canAcceptGuestRequests,
      canAddEffects:
      canAddEffects ?? this.canAddEffects,
      canShareLive:
      canShareLive ?? this.canShareLive,
    );
  }
}