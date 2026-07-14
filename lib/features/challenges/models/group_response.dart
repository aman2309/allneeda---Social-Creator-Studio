class GroupResponse {
  final bool success;
  final String message;
  final GroupData? data;
  final String? timestamp;

  GroupResponse({
    required this.success,
    required this.message,
    this.data,
    this.timestamp,
  });

  factory GroupResponse.fromJson(Map<String, dynamic> json) {
    return GroupResponse(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: json["data"] != null
          ? GroupData.fromJson(json["data"])
          : null,
      timestamp: json["timestamp"],
    );
  }
}

class GroupData {
  final String id;
  final int groupId;
  final String name;
  final String coverImage;
  final int memberCount;
  final bool isOwner;
  final int createdBy;
  final String createdAt;

  GroupData({
    required this.id,
    required this.groupId,
    required this.name,
    required this.coverImage,
    required this.memberCount,
    required this.isOwner,
    required this.createdBy,
    required this.createdAt,
  });

  factory GroupData.fromJson(Map<String, dynamic> json) {
    return GroupData(
      id: json["_id"] ?? "",
      groupId: json["group_id"] ?? 0,
      name: json["name"] ?? "",
      coverImage: json["coverImage"] ?? "",
      memberCount: json["memberCount"] ?? 0,
      isOwner: json["isOwner"] ?? false,
      createdBy: json["created_by"] ?? 0,
      createdAt: json["created_at"] ?? "",
    );
  }
}