class LiveSummaryResponseModel {
  final bool success;
  final String message;
  final LiveSummaryDataModel? data;

  LiveSummaryResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory LiveSummaryResponseModel.fromJson(Map<String, dynamic> json) {
    return LiveSummaryResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null
          ? LiveSummaryDataModel.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class LiveSummaryDataModel {
  final int socialMediaLiveId;
  final int totalViews;
  final int likes;
  final int comments;
  final int shares;
  final int newFollowers;
  final int peakViewers;
  final int giftsEarned;
  final int downloads;
  final String duration;
  final bool isEnded;
  final String? recordingUrl;
  final bool isSaved;
  final bool isHighlighted;

  LiveSummaryDataModel({
    required this.socialMediaLiveId,
    required this.totalViews,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.downloads,
    required this.duration,
    required this.isEnded,
    this.newFollowers = 0,
    this.peakViewers = 0,
    this.giftsEarned = 0,
    this.recordingUrl,
    this.isSaved = false,
    this.isHighlighted = false,
  });

  factory LiveSummaryDataModel.fromJson(Map<String, dynamic> json) {
    return LiveSummaryDataModel(
      socialMediaLiveId: json['socialMediaLiveId'] as int? ?? 0,
      totalViews: json['totalViews'] as int? ?? 0,
      likes: json['likes'] as int? ?? 0,
      comments: json['comments'] as int? ?? 0,
      shares: json['shares'] as int? ?? 0,
      newFollowers: json['newFollowers'] as int? ?? 0,
      peakViewers: json['peakViewers'] as int? ?? 0,
      giftsEarned: json['giftsEarned'] as int? ?? 0,
      downloads: json['downloads'] as int? ?? 0,
      duration: json['duration'] as String? ?? '00:00:00',
      isEnded: json['isEnded'] as bool? ?? false,
      recordingUrl: json['recordingUrl'] as String?,
      isSaved: (json['savedUser'] as List?)?.isNotEmpty ?? false,
      isHighlighted: json['isHighlighted'] as bool? ?? false,
    );
  }
}
