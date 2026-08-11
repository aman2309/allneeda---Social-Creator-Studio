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
  final bool isSaved;
  final bool isHighlighted;
  // Populated from the getSocialMediaLiveSummary response; default to 0 when
  // building this locally right after ending a live (before that API call
  // returns), e.g. in SocialCreatePage.
  final int newFollowers;
  final int peakViewers;
  final int giftsEarned;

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
    this.isSaved = false,
    this.isHighlighted = false,
    this.newFollowers = 0,
    this.peakViewers = 0,
    this.giftsEarned = 0,
  });

  LiveSessionSummaryData copyWith({
    String? liveId,
    int? socialMediaLiveId,
    int? totalViews,
    int? likes,
    int? comments,
    int? shares,
    int? downloads,
    String? duration,
    bool? isEnded,
    String? recordingUrl,
    bool? isSaved,
    bool? isHighlighted,
    int? newFollowers,
    int? peakViewers,
    int? giftsEarned,
  }) {
    return LiveSessionSummaryData(
      liveId: liveId ?? this.liveId,
      socialMediaLiveId: socialMediaLiveId ?? this.socialMediaLiveId,
      totalViews: totalViews ?? this.totalViews,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      downloads: downloads ?? this.downloads,
      duration: duration ?? this.duration,
      isEnded: isEnded ?? this.isEnded,
      recordingUrl: recordingUrl ?? this.recordingUrl,
      isSaved: isSaved ?? this.isSaved,
      isHighlighted: isHighlighted ?? this.isHighlighted,
      newFollowers: newFollowers ?? this.newFollowers,
      peakViewers: peakViewers ?? this.peakViewers,
      giftsEarned: giftsEarned ?? this.giftsEarned,
    );
  }
}
