class ChallengeResponse {
  final bool success;
  final String? message;
  final ChallengeData? data;
  final String? timestamp;

  ChallengeResponse({
    required this.success,
    this.message,
    this.data,
    this.timestamp,
  });

  factory ChallengeResponse.fromJson(Map<String, dynamic> json) {
    return ChallengeResponse(
      success: json["success"] ?? false,
      message: json["message"],
      timestamp: json["timestamp"],
      data: json["data"] != null
          ? ChallengeData.fromJson(json["data"])
          : null,
    );
  }
}

class ChallengeData {
  final int? challengeId;
  final String? mongoId;
  final String? challengeType;

  final String? question;
  final String? coverImage;

  final List<ChallengeOption> options;

  final bool? allowMultipleAnswers;

  final ChallengeVsItem? vsItem1;
  final ChallengeVsItem? vsItem2;

  final String? caption;
  final String? hashtag;
  final String? location;
  final String? duration;

  final String? privacy;

  final bool? allowComments;
  final bool? allowReuse;
  final bool? aiGeneratedContent;

  final bool? saveToDevice;
  final bool? saveWithWatermark;
  final bool? crossPost;

  final String? challengeCategory;

  final TaggedBusiness? taggedBusiness;

  final int? participantCount;
  final int? totalVotes;
  final int? likeCount;
  final int? commentCount;

  final double? averageRating;

  final bool? isDraft;
  final bool? status;

  final String? createdAt;
  final String? updatedAt;

  ChallengeData({
    this.challengeId,
    this.mongoId,
    this.challengeType,
    this.question,
    this.coverImage,
    this.options = const [],
    this.allowMultipleAnswers,
    this.vsItem1,
    this.vsItem2,
    this.caption,
    this.hashtag,
    this.location,
    this.duration,
    this.privacy,
    this.allowComments,
    this.allowReuse,
    this.aiGeneratedContent,
    this.saveToDevice,
    this.saveWithWatermark,
    this.crossPost,
    this.challengeCategory,
    this.taggedBusiness,
    this.participantCount,
    this.totalVotes,
    this.likeCount,
    this.commentCount,
    this.averageRating,
    this.isDraft,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory ChallengeData.fromJson(Map<String, dynamic> json) {
    return ChallengeData(
      challengeId: json["challenge_id"],
      mongoId: json["_id"],
      challengeType: json["challengeType"],

      question: json["question"],
      coverImage: json["coverImage"],

      options: (json["options"] as List? ?? [])
          .map((e) => ChallengeOption.fromJson(e))
          .toList(),

      allowMultipleAnswers: json["allowMultipleAnswers"],

      vsItem1: json["vsItem1"] != null
          ? ChallengeVsItem.fromJson(json["vsItem1"])
          : null,

      vsItem2: json["vsItem2"] != null
          ? ChallengeVsItem.fromJson(json["vsItem2"])
          : null,

      caption: json["caption"],
      hashtag: json["hashtag"],
      location: json["location"],
      duration: json["duration"],

      privacy: json["privacy"],

      allowComments: json["allowComments"],
      allowReuse: json["allowReuse"],
      aiGeneratedContent: json["aiGeneratedContent"],

      saveToDevice: json["saveToDevice"],
      saveWithWatermark: json["saveWithWatermark"],
      crossPost: json["crossPost"],

      challengeCategory: json["challengeCategory"],

      taggedBusiness: json["taggedBusiness"] != null
          ? TaggedBusiness.fromJson(json["taggedBusiness"])
          : null,

      participantCount: json["participantCount"],
      totalVotes: json["totalVotes"],
      likeCount: json["likeCount"],
      commentCount: json["commentCount"],

      averageRating:
      (json["averageRating"] ?? 0).toDouble(),

      isDraft: json["isDraft"],
      status: json["Status"],

      createdAt: json["created_at"],
      updatedAt: json["updated_at"],
    );
  }
}

class ChallengeOption {
  final String? id;
  final String? text;
  final int voteCount;

  ChallengeOption({
    this.id,
    this.text,
    this.voteCount = 0,
  });

  factory ChallengeOption.fromJson(Map<String, dynamic> json) {
    return ChallengeOption(
      id: json["_id"],
      text: json["text"],
      voteCount: json["voteCount"] ?? 0,
    );
  }
}

class ChallengeVsItem {
  final String? image;
  final String? title;
  final int voteCount;

  ChallengeVsItem({
    this.image,
    this.title,
    this.voteCount = 0,
  });

  factory ChallengeVsItem.fromJson(Map<String, dynamic> json) {
    return ChallengeVsItem(
      image: json["image"],
      title: json["title"],
      voteCount: json["voteCount"] ?? 0,
    );
  }
}

class TaggedBusiness {
  final String? businessId;
  final String? name;

  TaggedBusiness({
    this.businessId,
    this.name,
  });

  factory TaggedBusiness.fromJson(Map<String, dynamic> json) {
    return TaggedBusiness(
      businessId: json["business_id"],
      name: json["name"],
    );
  }
}