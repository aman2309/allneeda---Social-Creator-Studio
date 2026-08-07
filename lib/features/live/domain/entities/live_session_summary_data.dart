class LiveSessionSummaryData {
  final String liveId;
  final int socialMediaLiveId;
  final int totalViews;
  final int likes;
  final int comments;
  final int shares;
  final int downloads;
  final String duration;
  final bool isEnded;
  final String? recordingUrl;

  LiveSessionSummaryData({
    required this.liveId,
    required this.socialMediaLiveId,
    required this.totalViews,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.downloads,
    required this.duration,
    required this.isEnded,
    this.recordingUrl,
  });
}
