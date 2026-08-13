class LiveSettings {
  final bool allowComments;
  final bool filterUnkind;
  final bool filterCommunityFlagged;
  final String muteDuration;
  final List<String> blockedKeywords;
  final String aboutDescription;
  final bool showIntro;
  final bool allowLiveGift;
  final bool ranking;

  /// "everyone" | "followers" | "private"; null = not being changed by
  /// this update.
  final String? privacy;

  const LiveSettings({
    required this.allowComments,
    required this.filterUnkind,
    required this.filterCommunityFlagged,
    required this.muteDuration,
    required this.blockedKeywords,
    required this.aboutDescription,
    required this.showIntro,
    required this.allowLiveGift,
    required this.ranking,
    this.privacy,
  });
}
