class ModeratorControl {
  final bool canRemoveViewers;
  final bool canAddModerator;
  final bool canInviteGuests;
  final bool canAcceptGuestRequests;
  final bool canAddEffects;
  final bool canShareLive;

  const ModeratorControl({
    required this.canRemoveViewers,
    required this.canAddModerator,
    required this.canInviteGuests,
    required this.canAcceptGuestRequests,
    required this.canAddEffects,
    required this.canShareLive,
  });

  ModeratorControl copyWith({
    bool? canRemoveViewers,
    bool? canAddModerator,
    bool? canInviteGuests,
    bool? canAcceptGuestRequests,
    bool? canAddEffects,
    bool? canShareLive,
  }) {
    return ModeratorControl(
      canRemoveViewers: canRemoveViewers ?? this.canRemoveViewers,
      canAddModerator: canAddModerator ?? this.canAddModerator,
      canInviteGuests: canInviteGuests ?? this.canInviteGuests,
      canAcceptGuestRequests:
          canAcceptGuestRequests ?? this.canAcceptGuestRequests,
      canAddEffects: canAddEffects ?? this.canAddEffects,
      canShareLive: canShareLive ?? this.canShareLive,
    );
  }
}
