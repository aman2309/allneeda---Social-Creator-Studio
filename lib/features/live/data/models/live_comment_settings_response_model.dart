class LiveCommentSettingsResponseModel {
  final bool success;
  final String message;
  final LiveCommentSettingsData data;

  const LiveCommentSettingsResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LiveCommentSettingsResponseModel.fromJson(Map<String, dynamic> json) {
    return LiveCommentSettingsResponseModel(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: LiveCommentSettingsData.fromJson(json["data"] ?? {}),
    );
  }
}

class LiveCommentSettingsData {
  final CommentSettings commentSettings;
  final AboutResponse about;
  final bool allowGifts;
  final bool ranking;
  final String? privacy;

  const LiveCommentSettingsData({
    required this.commentSettings,
    required this.about,
    required this.allowGifts,
    required this.ranking,
    this.privacy,
  });

  factory LiveCommentSettingsData.fromJson(Map<String, dynamic> json) {
    return LiveCommentSettingsData(
      commentSettings: CommentSettings.fromJson(json["commentSettings"] ?? {}),
      about: AboutResponse.fromJson(json["about"] ?? {}),
      allowGifts: json["allowGifts"] ?? false,
      ranking: json["ranking"] ?? false,
      privacy: json["privacy"]?.toString(),
    );
  }
}

class CommentSettings {
  final bool allowComments;
  final FilterComments filterComments;
  final String muteDuration;
  final List<String> blockedKeywords;

  const CommentSettings({
    required this.allowComments,
    required this.filterComments,
    required this.muteDuration,
    required this.blockedKeywords,
  });

  factory CommentSettings.fromJson(Map<String, dynamic> json) {
    return CommentSettings(
      allowComments: json["allowComments"] ?? false,
      filterComments: FilterComments.fromJson(json["filterComments"] ?? {}),
      muteDuration: json["muteDuration"] ?? "",
      blockedKeywords: List<String>.from(json["blockedKeywords"] ?? []),
    );
  }
}

class FilterComments {
  final bool filterUnkind;
  final bool filterCommunityFlagged;

  const FilterComments({
    required this.filterUnkind,
    required this.filterCommunityFlagged,
  });

  factory FilterComments.fromJson(Map<String, dynamic> json) {
    return FilterComments(
      filterUnkind: json["filterUnkind"] ?? false,
      filterCommunityFlagged: json["filterCommunityFlagged"] ?? false,
    );
  }
}

class AboutResponse {
  final String description;
  final bool showIntro;

  const AboutResponse({required this.description, required this.showIntro});

  factory AboutResponse.fromJson(Map<String, dynamic> json) {
    return AboutResponse(
      description: json["description"] ?? "",
      showIntro: json["showIntro"] ?? false,
    );
  }
}
