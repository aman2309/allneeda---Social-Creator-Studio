import '../../domain/entities/reel_draft.dart';

/// Data model for ReelDraft that handles JSON serialization
class ReelDraftModel extends ReelDraft {
  const ReelDraftModel({
    super.id,
    super.challengeId,
    super.challengeType,
    super.reelDraftPostId,
    required super.title,
    required super.description,
    required super.image,
    required super.emoji,
    required super.videoUrl,
    required super.coverImage,
    required super.status,
    required super.reelType,
    super.trackId,
    super.tagged,
    super.songs,
    super.hashtag,
    super.caption,
    super.effectImage,
    super.effectName,
    super.isEffectApplied,
    super.challengeDetails,
  });

  factory ReelDraftModel.fromJson(Map<String, dynamic> json) {
    return ReelDraftModel(
      id: json['_id'] as String? ?? json['id'] as String?,

      challengeId: json['challenge_id'] as String?,
      challengeType: json['challengeType'] as String?,
      reelDraftPostId:
          json['ReelDraft_Post_id'] as int? ?? json['reelDraftPostId'] as int?,
      title: json['title'] as String? ?? '',
      description:
          json['Discription'] as String? ??
          json['description'] as String? ??
          '',
      image:
          (json['image'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          [],
      emoji: json['emozi'] as String? ?? json['emoji'] as String? ?? '',
      videoUrl:
          (json['VideoUrl'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      coverImage:
          json['Coverimage'] as String? ?? json['coverImage'] as String? ?? '',
      status: json['Status'] as bool? ?? json['status'] as bool? ?? true,
      reelType:
          json['ReelType'] as String? ?? json['reelType'] as String? ?? 'Post',
      trackId: json['trackId'] as String?,
      tagged: (json['tagged'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      songs: json['Songs'] as String? ?? json['songs'] as String?,
      hashtag: json['hashtag'] as String?,
      caption: json['capiton'] as String? ?? json['caption'] as String?,
      effectImage:
          json['EffectImage'] as String? ?? json['effectImage'] as String?,
      effectName:
          json['EffectName'] as String? ?? json['effectName'] as String?,
      isEffectApplied:
          json['IsEffectApplied'] as bool? ??
          json['isEffectApplied'] as bool? ??
          false,
      challengeDetails:
      json["challengeDetails"] == null
          ? null
          : ChallengeDetailsModel.fromJson(
        json["challengeDetails"],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'challenge_id': challengeId,
      'challengeType': challengeType,
      'ReelDraft_Post_id': reelDraftPostId,
      'title': title,
      'Discription': description,
      'image': image,
      'emozi': emoji,
      'VideoUrl': videoUrl,
      'Coverimage': coverImage,
      'Status': status,
      'ReelType': reelType,
      'trackId': trackId ?? '',
      'tagged': tagged ?? [],
      'Songs': songs ?? '',
      'hashtag': hashtag ?? '',
      'capiton': caption ?? '',
      'EffectImage': effectImage ?? '',
      'EffectName': effectName ?? '',
      'IsEffectApplied': isEffectApplied,
    };
  }
}

/// Parameters for creating a reel draft
class CreateReelDraftParams {
  const CreateReelDraftParams({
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
  });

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

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'Discription': description,
      'image': image,
      'emozi': emoji,
      'VideoUrl': videoUrl,
      'Coverimage': coverImage,
      'Status': status,
      'ReelType': reelType,
      'trackId': trackId ?? '',
      'tagged': tagged ?? [],
      'Songs': songs ?? '',
      'hashtag': hashtag ?? '',
      'capiton': caption ?? '',
      'EffectImage': effectImage ?? '',
      'EffectName': effectName ?? '',
      'IsEffectApplied': isEffectApplied,
    };
  }
}

