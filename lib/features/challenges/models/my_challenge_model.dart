class MyChallengeResponse {
  final bool success;
  final String? message;
  final List<MyChallengeModel> data;

  MyChallengeResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory MyChallengeResponse.fromJson(Map<String, dynamic> json) {
    return MyChallengeResponse(
      success: json["success"] ?? false,
      message: json["message"],
      data: (json["data"] as List? ?? [])
          .map((e) => MyChallengeModel.fromJson(e))
          .toList(),
    );
  }
}

class MyChallengeModel {
  final String id;
  final int challengeId;

  final String? challengeType;
  final String? reelType;

  final String? title;
  final String? caption;
  final String? question;

  final String? coverImage;

  final String? createdAt;
  final String? expiresAt;

  final int totalVotes;
  final int participantCount;

  final double averageRating;
  final int totalRatings;

  final List<String> images;

  final List<ChallengeOption> options;

  final VsItem? vsItem1;
  final VsItem? vsItem2;

  MyChallengeModel({
    required this.id,
    required this.challengeId,
    required this.challengeType,
    required this.reelType,
    required this.title,
    required this.caption,
    required this.question,
    required this.coverImage,
    required this.createdAt,
    required this.expiresAt,
    required this.totalVotes,
    required this.participantCount,
    required this.averageRating,
    required this.totalRatings,
    required this.images,
    required this.options,
    required this.vsItem1,
    required this.vsItem2,
  });

  factory MyChallengeModel.fromJson(Map<String, dynamic> json) {
    return MyChallengeModel(
      id: json["_id"] ?? "",
      challengeId: json["challenge_id"] ?? 0,

      challengeType: json["challengeType"],
      reelType: json["ReelType"],

      title: json["title"],
      caption: json["caption"],
      question: json["question"],

      coverImage: json["Coverimage"] ??
          json["coverImage"],

      createdAt: json["created_at"],
      expiresAt: json["expiresAt"],

      totalVotes: json["TotalVotes"] ??
          json["totalVotes"] ??
          0,

      participantCount: json["ParticipantCount"] ??
          json["participantCount"] ??
          0,

      averageRating: (json["AverageRating"] ??
          json["averageRating"] ??
          0)
          .toDouble(),

      totalRatings: json["TotalRatings"] ??
          json["totalRatings"] ??
          0,

      images: (json["image"] as List? ?? [])
          .map((e) => e.toString())
          .toList(),

      options: (json["options"] as List? ?? [])
          .map((e) => ChallengeOption.fromJson(e))
          .toList(),

      vsItem1: json["vsItem1"] == null
          ? null
          : VsItem.fromJson(json["vsItem1"]),

      vsItem2: json["vsItem2"] == null
          ? null
          : VsItem.fromJson(json["vsItem2"]),
    );
  }
}

class ChallengeOption {
  final String id;
  final String text;
  final int voteCount;

  ChallengeOption({
    required this.id,
    required this.text,
    required this.voteCount,
  });

  factory ChallengeOption.fromJson(
      Map<String, dynamic> json) {
    return ChallengeOption(
      id: json["_id"] ?? "",
      text: json["text"] ?? "",
      voteCount: json["voteCount"] ?? 0,
    );
  }
}

class VsItem {
  final String? image;
  final String? title;
  final int voteCount;

  VsItem({
    required this.image,
    required this.title,
    required this.voteCount,
  });

  factory VsItem.fromJson(
      Map<String, dynamic> json) {
    return VsItem(
      image: json["image"],
      title: json["title"],
      voteCount: json["voteCount"] ?? 0,
    );
  }
}