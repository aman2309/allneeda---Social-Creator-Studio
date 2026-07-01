class InviteLiveGuestResponseModel {
  final bool success;
  final String message;
  final int invited;
  final int newlyInvited;

  const InviteLiveGuestResponseModel({
    required this.success,
    required this.message,
    required this.invited,
    required this.newlyInvited,
  });

  factory InviteLiveGuestResponseModel.fromJson(
      Map<String, dynamic> json) {
    return InviteLiveGuestResponseModel(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      invited: json["data"]?["invited"] ?? 0,
      newlyInvited: json["data"]?["new"] ?? 0,
    );
  }
}