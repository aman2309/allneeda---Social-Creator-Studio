class InviteLiveGuestRequestModel {
  final List<String> userIds;

  /// Host's chosen cap on extra guest/co-host seats (0-9). Persisted on the
  /// live session server-side and synced to all clients; null means the host
  /// hasn't configured it (leaves any existing server-side value untouched).
  final int? maxGuestSlots;

  const InviteLiveGuestRequestModel({
    required this.userIds,
    this.maxGuestSlots,
  });

  Map<String, dynamic> toJson() {
    return {
      "userIds": userIds,
      if (maxGuestSlots != null) "maxGuestSlots": maxGuestSlots,
    };
  }
}
