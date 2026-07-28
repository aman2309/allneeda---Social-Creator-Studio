import 'package:equatable/equatable.dart';

/// Domain entity representing a reel draft
class ReelDraft extends Equatable {
  const ReelDraft({
    this.id,
    this.challengeId,
    this.challengeType,
    this.reelDraftPostId,
    required this.title,
    required this.description,
    required this.image,
    required this.emoji,
    required this.videoUrl,
    required this.coverImage,
    required this.status,
    required this.reelType,
    this.trackId,
    this.tagged,
    this.songs,
    this.hashtag,
    this.caption,
    this.effectImage,
    this.effectName,
    this.isEffectApplied = false,
    this.challengeDetails,

  });

  final String? id;
  final String? challengeId;
  final String? challengeType;
  final int? reelDraftPostId;
  final String title;
  final String description;
  final List<String> image;
  final String emoji;
  final List<String> videoUrl;
  final String coverImage;
  final bool status;
  final String reelType;
  final String? trackId;
  final List<String>? tagged;
  final String? songs;
  final String? hashtag;
  final String? caption;
  final String? effectImage;
  final String? effectName;
  final bool isEffectApplied;
  final ChallengeDetailsModel? challengeDetails;


  @override
  List<Object?> get props => [
    id,
    challengeId,
    challengeType,
    reelDraftPostId,
    title,
    description,
    image,
    emoji,
    videoUrl,
    coverImage,
    status,
    reelType,
    trackId,
    tagged,
    songs,
    hashtag,
    caption,
    effectImage,
    effectName,
    isEffectApplied,
    challengeDetails,
  ];
}
class ChallengeOptionModel {
  final String text;

  const ChallengeOptionModel({
    required this.text,
  });

  factory ChallengeOptionModel.fromJson(Map<String, dynamic> json) {
    return ChallengeOptionModel(
      text: json["text"] ?? "",
    );
  }
}

class VsItemModel {
  final String image;
  final String title;

  const VsItemModel({
    required this.image,
    required this.title,
  });

  factory VsItemModel.fromJson(Map<String, dynamic> json) {
    return VsItemModel(
      image: json["image"] ?? "",
      title: json["title"] ?? "",
    );
  }
}

class TaggedBusinessModel {
  final String? businessId;
  final String? name;

  const TaggedBusinessModel({
    this.businessId,
    this.name,
  });

  factory TaggedBusinessModel.fromJson(Map<String, dynamic> json) {
    return TaggedBusinessModel(
      businessId: json["business_id"]?.toString(),
      name: json["name"],
    );
  }
}
class ChallengeDetailsModel {
  final String? title;

  final String? description;

  final String? rules;

  final String? coverImage;

  final String? rewardTitle;

  final String? rewardUsage;

  final String? question;

  final String? caption;

  final String? hashtag;

  final String? location;

  final String? duration;

  final String? expiresAt;

  final String? privacy;

  final bool allowComments;

  final bool allowReuse;

  final bool aiGeneratedContent;

  final String? challengeCategory;

  final TaggedBusinessModel? taggedBusiness;

  final VsItemModel? vsItem1;

  final VsItemModel? vsItem2;

  final List<ChallengeOptionModel> options;

  const ChallengeDetailsModel({
    this.title,
    this.description,
    this.rules,
    this.coverImage,
    this.rewardTitle,
    this.rewardUsage,
    this.question,
    this.caption,
    this.hashtag,
    this.location,
    this.duration,
    this.expiresAt,
    this.privacy,
    this.allowComments = true,
    this.allowReuse = true,
    this.aiGeneratedContent = false,
    this.challengeCategory,
    this.taggedBusiness,
    this.vsItem1,
    this.vsItem2,
    this.options = const [],
  });

  factory ChallengeDetailsModel.fromJson(Map<String, dynamic> json) {
    return ChallengeDetailsModel(
      title: json["title"],

      description: json["description"],

      rules: json["rules"],

      coverImage: json["coverImage"],

      rewardTitle: json["rewardTitle"],

      rewardUsage: json["rewardUsage"],
      question: json["question"],
      caption: json["caption"],
      hashtag: json["hashtag"],
      location: json["location"],
      duration: json["duration"],
      expiresAt: json["expiresAt"],
      privacy: json["privacy"],

      allowComments: json["allowComments"] ?? true,
      allowReuse: json["allowReuse"] ?? true,
      aiGeneratedContent: json["aiGeneratedContent"] ?? false,

      challengeCategory: json["challengeCategory"],

      taggedBusiness: json["taggedBusiness"] == null
          ? null
          : TaggedBusinessModel.fromJson(
        json["taggedBusiness"],
      ),

      vsItem1: json["vsItem1"] == null
          ? null
          : VsItemModel.fromJson(
        json["vsItem1"],
      ),

      vsItem2: json["vsItem2"] == null
          ? null
          : VsItemModel.fromJson(
        json["vsItem2"],
      ),

      options: (json["options"] as List?)
          ?.map(
            (e) => ChallengeOptionModel.fromJson(e),
      )
          .toList() ??
          [],
    );
  }
}