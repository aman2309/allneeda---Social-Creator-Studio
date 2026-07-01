
class InviteLiveGuestRequestModel {
  final List<String> userIds;

  const InviteLiveGuestRequestModel({
    required this.userIds,
  });

  Map<String, dynamic> toJson() {
    return {
      "userIds": userIds,
    };
  }
}