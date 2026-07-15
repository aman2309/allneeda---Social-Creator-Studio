class SendLiveLikeResponse {
  final bool success;
  final String message;
  final LiveLikeData? data;
  final String timestamp;

  SendLiveLikeResponse({
    required this.success,
    required this.message,
    this.data,
    required this.timestamp,
  });

  factory SendLiveLikeResponse.fromJson(Map<String, dynamic> json) {
    return SendLiveLikeResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? LiveLikeData.fromJson(json['data']) : null,
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class LiveLikeData {
  final int socialMediaLiveId;
  final int likeBy;
  final bool status;
  final int createdBy;
  final int? updatedBy;
  final String id;
  final String createdAt;
  final String updatedAt;
  final int socialMediaLiveLikeId;

  LiveLikeData({
    required this.socialMediaLiveId,
    required this.likeBy,
    required this.status,
    required this.createdBy,
    this.updatedBy,
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.socialMediaLiveLikeId,
  });

  factory LiveLikeData.fromJson(Map<String, dynamic> json) {
    return LiveLikeData(
      socialMediaLiveId: json['SocialMedia_Live_id'] ?? 0,
      likeBy: json['Like_by'] ?? 0,
      status: json['Status'] ?? false,
      createdBy: json['created_by'] ?? 0,
      updatedBy: json['updated_by'],
      id: json['_id'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      socialMediaLiveLikeId: json['SocialMedia_Live_Like_id'] ?? 0,
    );
  }
}
