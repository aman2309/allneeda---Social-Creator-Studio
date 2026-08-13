class LiveCommentSettingsRequestModel {
  final bool allowComments;
  final FilterCommentRequest filterComment;
  final String muteDuration;
  final List<String> blockedKeywords;
  final AboutRequest about;
  final bool allowLiveGift;
  final bool ranking;

  /// "everyone" | "followers" | "private". Optional — omitted means "don't
  /// change privacy" server-side, per LIVE_SETTINGS_BACKEND_REQUIREMENTS.md.
  final String? privacy;

  const LiveCommentSettingsRequestModel({
    required this.allowComments,
    required this.filterComment,
    required this.muteDuration,
    required this.blockedKeywords,
    required this.about,
    required this.allowLiveGift,
    required this.ranking,
    this.privacy,
  });

  Map<String, dynamic> toJson() {
    return {
      "allowComments": allowComments,
      "filterComment": filterComment.toJson(),
      "muteDuration": muteDuration,
      "blockedKeywords": blockedKeywords,
      "about": about.toJson(),
      "alowLiveGift": allowLiveGift, // Backend key
      "ranking": ranking,
      if (privacy != null) "privacy": privacy,
    };
  }

  @override
  String toString() {
    return toJson().toString();
  }
}

class FilterCommentRequest {
  final bool filterUnkind;
  final bool filterCommunityFlagged;

  const FilterCommentRequest({
    required this.filterUnkind,
    required this.filterCommunityFlagged,
  });

  Map<String, dynamic> toJson() {
    return {
      "filterUnkind": filterUnkind,
      "filterCommunityFlagged": filterCommunityFlagged,
    };
  }
}

class AboutRequest {
  final String description;
  final bool showIntro;

  const AboutRequest({required this.description, required this.showIntro});

  Map<String, dynamic> toJson() {
    return {"description": description, "showIntro": showIntro};
  }
}
