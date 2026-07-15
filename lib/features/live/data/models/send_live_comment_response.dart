class SendLiveCommentResponse {
  final bool success;
  final String message;
  final LiveCommentData? data;
  final String timestamp;

  SendLiveCommentResponse({
    required this.success,
    required this.message,
    this.data,
    required this.timestamp,
  });

  factory SendLiveCommentResponse.fromJson(Map<String, dynamic> json) {
    return SendLiveCommentResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? LiveCommentData.fromJson(json['data'])
          : null,
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class LiveCommentData {
  final int commentId;
  final int socialMediaLiveId;
  final String commentBy;
  final String commentText;
  final bool status;
  final String createdBy;
  final String? updatedBy;
  final List<dynamic> likeUser;
  final int likeCount;
  final List<dynamic> disLikeUser;
  final int disLikeCount;
  final int commentCount;
  final List<dynamic> socialMediaLiveComments;
  final String id;
  final String createdAt;
  final String updatedAt;
  final int socialMediaLiveCommentId;

  LiveCommentData({
    required this.commentId,
    required this.socialMediaLiveId,
    required this.commentBy,
    required this.commentText,
    required this.status,
    required this.createdBy,
    this.updatedBy,
    required this.likeUser,
    required this.likeCount,
    required this.disLikeUser,
    required this.disLikeCount,
    required this.commentCount,
    required this.socialMediaLiveComments,
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.socialMediaLiveCommentId,
  });

  factory LiveCommentData.fromJson(Map<String, dynamic> json) {
    return LiveCommentData(
      commentId: json['Comment_id'] ?? 0,
      socialMediaLiveId: json['SocialMedia_Live_id'] ?? 0,
      commentBy: json['Comment_by']?.toString() ?? '',
      commentText: json['commentText'] ?? '',
      status: json['Status'] ?? false,
      createdBy: json['created_by']?.toString() ?? '',
      updatedBy: json['updated_by']?.toString(),
      likeUser: json['likeUser'] ?? [],
      likeCount: json['likeCount'] ?? 0,
      disLikeUser: json['disLikeUser'] ?? [],
      disLikeCount: json['disLikeCount'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      socialMediaLiveComments: json['SocialMedia_Live_Comments'] ?? [],
      id: json['_id'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      socialMediaLiveCommentId: json['SocialMedia_Live_Comment_id'] ?? 0,
    );
  }
}
