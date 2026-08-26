import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel_challenge_model.dart';

import 'reel_business_tag.dart';

/// Reel entity
class Reel {
  const Reel({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.emoji,
    required this.videoUrl,
    required this.coverImage,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.reelType,
    this.songs,
    this.trackId,
    this.songImage,
    this.caption,
    this.hashtag,
    this.businessTags = const [],
    this.createdBy,
    this.qrCode,
    this.updatedBy,
    this.realPostId,
    this.totalRemix,
    this.totalLike,
    this.totalComment,
    this.totalGifts,
    this.totalShare,
    this.totalSaves,
    this.savedUser,
    this.senderName,
    this.senderLogo,
    this.senderBio,
    this.isFollowedByMe,
    this.challenName,
    this.isProductToBuy,
    this.postType,
    this.reShare,
    this.roseCount,
    this.diamondCount,
    this.likedByMe,
    this.realPostLikeId,
    this.voteEnabled,
    this.voteOptions,
    this.voteExpiry,
    this.voteCount,
    this.votedByMe,
    this.totalVote,
    this.myVote,
    this.voteSummary,
    this.contentType,
    this.emotionTag,
    this.isEffectApplied,
    this.effectName,
    this.effectImage,
    this.challengeEffectName,
    this.textPostContent,
    this.location,
    this.locationAddress,
    this.isVisibility,
    this.policies,
    this.allowComments,
    this.allowReuseOfContent,
    this.contentDisclosureAds,
    this.alternativeText,
    this.aiGeneratedContent,
    this.identifySimilarProducts,
    this.allowVisualSearch,
    this.saveToDevice,
    this.saveWithWatermark,
    this.pinVideo,
    this.audienceControl,
    this.viewCount, // ✅ ADD HERE (LAST SAFE)
    this.creatorMongoId, // ✅ ADD MONGODB ID
    this.options,
    this.vsItem1,
    this.vsItem2,
    this.challengeType,
    this.question,
    this.duration,
    this.expiresAt,
    this.averageRating,
    this.totalRatings,
    this.myStarRating,

    this.rules,
    this.rewardTitle,
    this.rewardUsage,
    this.participantCount,
    this.maxParticipants,

    this.allowMultipleAnswers,
  });

  /// Whether the post is visible to others (false = private).
  final bool? isVisibility;

  /// policies: "Everyone" | "Friends" | "Only Me". Null for old reels.
  final String? policies;
  final bool? allowComments;
  final bool? allowReuseOfContent;
  final bool? contentDisclosureAds;
  final String? alternativeText;
  final bool? aiGeneratedContent;
  final bool? identifySimilarProducts;
  final bool? allowVisualSearch;
  final bool? saveToDevice;
  final bool? saveWithWatermark;
  final bool? pinVideo;

  /// audienceControl: "public" | "18_plus". Null for old reels.
  final String? audienceControl;
  final int? viewCount;

  /// MongoDB _id of the creator (for follow/unfollow APIs).
  final String? creatorMongoId;

  final String id;

  final String title;
  final String description;
  final List<String> image;
  final String emoji;
  final List<String> videoUrl;
  final String coverImage;
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? reelType;
  final String? songs;
  final String? trackId;
  final String? songImage;
  final String? caption;
  final String? hashtag;
  final List<ReelBusinessTag> businessTags;
  final int? createdBy;
  final String? qrCode; // ✅ ADD
  final int? updatedBy;
  final int? realPostId;
  final int? totalRemix;
  final int? totalLike;
  final int? totalComment;
  final int? totalGifts;
  final int? totalShare;
  final int? totalSaves;

  /// User IDs who have saved this reel (from API savedUser field).
  /// Use length for save count; check contains(currentUserId) for savedByMe.
  final List<int>? savedUser;

  final String? senderName;
  final String? senderLogo;
  final String? senderBio;
  final bool? isFollowedByMe;
  final String? challenName;
  final bool? isProductToBuy;
  final String? postType;
  final int? reShare;
  final int? roseCount;
  final int? diamondCount;
  final bool? likedByMe;
  final int? realPostLikeId;
  final bool? voteEnabled;
  final List<String>? voteOptions;
  final String? voteExpiry;
  final int? voteCount;
  final bool? votedByMe;
  final int? totalVote;

  /// The option text that the current user voted for, e.g. "Yes".
  final String? myVote;

  /// Summary of votes per option, including "total" key.
  /// Example: { "total": 7, "Yes": 2, "No": 5 }.
  final Map<String, int>? voteSummary;
  final String? contentType;
  final String? emotionTag;
  final bool? isEffectApplied;
  final String? effectName;
  final String? effectImage;
  final String? challengeEffectName;

  /// JSON string for text posts: array of { text, textColor, backgroundColor, alignment, fontSize, hasBackground }
  final String? textPostContent;

  /// Location GeoJSON: { "type": "Point", "coordinates": [lng, lat] }
  final Map<String, dynamic>? location;

  /// Display name/address for location (e.g. "Central Park, NYC")
  final String? locationAddress;

  final List<ReelVoteOption>? options;

  final ReelVsItem? vsItem1;
  final ReelVsItem? vsItem2;

  final String? challengeType;
  final String? question;
  final String? duration;
  final String? expiresAt;

  final int? averageRating;
  final int? totalRatings;
  final int? myStarRating;

  final String? rules;

  final String? rewardTitle;

  final String? rewardUsage;

  final int? participantCount;

  final int? maxParticipants;

  final bool? allowMultipleAnswers;
}
