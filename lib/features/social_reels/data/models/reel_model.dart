import '../../domain/entities/reel.dart';

/// Reel data model
class ReelModel extends Reel {
  const ReelModel({
    required super.id,
    required super.title,
    required super.description,
    required super.image,
    required super.emoji,
    required super.videoUrl,
    required super.coverImage,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.reelType,
    super.songs,
    super.trackId,
    super.songImage,
    super.caption,
    super.hashtag,
    super.createdBy,
    super.qrCode, // ✅ ADD HERE
    super.updatedBy,
    super.realPostId,
    super.totalRemix,
    super.totalLike,
    super.totalComment,
    super.totalGifts,
    super.totalShare,
    super.totalSaves,
    super.savedUser,
    super.senderName,
    super.senderLogo,
    super.senderBio,
    super.isFollowedByMe,
    super.challenName,
    super.isProductToBuy,
    super.postType,
    super.reShare,
    super.roseCount,
    super.diamondCount,
    super.likedByMe,
    super.realPostLikeId,
    super.voteEnabled,
    super.voteOptions,
    super.voteExpiry,
    super.voteCount,
    super.votedByMe,
    super.totalVote,
    super.myVote,
    super.voteSummary,
    super.contentType,
    super.emotionTag,
    super.isEffectApplied,
    super.effectName,
    super.effectImage,
    super.challengeEffectName,
    super.textPostContent,
    super.location,
    super.locationAddress,
    super.isVisibility,
    super.policies,
    super.allowComments,
    super.allowReuseOfContent,
    super.contentDisclosureAds,
    super.alternativeText,
    super.aiGeneratedContent,
    super.identifySimilarProducts,
    super.allowVisualSearch,
    super.saveToDevice,
    super.saveWithWatermark,
    super.pinVideo,
    super.audienceControl,
    super.viewCount,
  });

  /// Parse location address from API - checks location object and top-level fields.
  static String? _parseLocationAddress(Map<String, dynamic> json) {
    final loc = json['location'];
    if (loc is Map<String, dynamic>) {
      final addr = loc['address'] ?? loc['location_address'] ?? loc['location_name'];
      if (addr is String && addr.isNotEmpty) return addr;
    }
    return (json['location_address'] ??
            json['locationAddress'] ??
            json['location_name'] ??
            json['address']) as String?;
  }

  /// Helper to parse voteSummary JSON into a Map<String, int>.
  /// Expected format from API:
  /// {
  ///   "total": 7,
  ///   "Yes": 2,
  ///   "No": 5
  /// }
  /// Parse savedUser array from API: [162, 26] -> List<int>
  static List<int>? _parseSavedUser(dynamic raw) {
    if (raw == null || raw is! List) return null;
    final list = <int>[];
    for (final e in raw) {
      if (e is int) {
        list.add(e);
      } else if (e is num) {
        list.add(e.toInt());
      }
    }
    return list.isEmpty ? null : list;
  }

  /// Parse int from JSON - handles int, num, or numeric string
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Parse totalSaves: prefer savedUser.length, else TotalSave/totalSave/saveCount
  static int _parseTotalSaves(Map<String, dynamic> json) {
    final savedUser = _parseSavedUser(json['savedUser']);
    if (savedUser != null && savedUser.isNotEmpty) {
      return savedUser.length;
    }
    return json['TotalSave'] as int? ??
        json['totalSave'] as int? ??
        json['saveCount'] as int? ??
        0;
  }

  /// Parse hashtag from API - supports "hashtag": "tag tag" string or ["tag","tag"] list.
  static String? _parseHashtag(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) return raw.trim().isEmpty ? null : raw.trim();
    if (raw is List) {
      final parts = raw
          .map((e) => e?.toString().trim())
          .where((s) => s != null && s.isNotEmpty)
          .toList();
      return parts.isEmpty ? null : parts.join(' ');
    }
    return raw.toString().trim().isEmpty ? null : raw.toString().trim();
  }

  static Map<String, int>? _parseVoteSummary(dynamic raw) {
    if (raw == null || raw is! Map<String, dynamic>) return null;
    final result = <String, int>{};
    raw.forEach((key, value) {
      if (value is num) {
        result[key] = value.toInt();
      }
    });
    if (result.isEmpty) return null;
    return result;
  }

  factory ReelModel.fromJson(Map<String, dynamic> json) {
    // Handle created_by which can be an object or int
    int? createdByValue;
    if (json['created_by'] != null) {
      if (json['created_by'] is Map<String, dynamic>) {
        // If it's an object, extract user_id
        createdByValue = json['created_by']['user_id'] as int?;
      } else if (json['created_by'] is int) {
        createdByValue = json['created_by'] as int;
      }
    }

    return ReelModel(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['Discription'] as String? ?? '',
      image:
          (json['image'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          [],
      emoji: json['emozi'] as String? ?? '',
      videoUrl:
          (json['VideoUrl'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      coverImage: json['Coverimage'] as String? ?? '',
      status: json['Status'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      reelType: json['ReelType'] as String?,
      songs: json['Songs'] as String?,
      trackId: json['trackId'] as String?,
      songImage: (json['SongImage'] ?? json['songImage']) as String?,
      caption: json['capiton'] as String?,
      hashtag: _parseHashtag(json['hashtag'] ?? json['Hashtag']),
      createdBy: createdByValue,
      qrCode: json['qrCode'] as String?
          ?? json['QrCode']
          ?? json['qr_code'],
      updatedBy: json['updated_by'] != null
          ? (json['updated_by'] is Map<String, dynamic>
                ? json['updated_by']['user_id'] as int?
                : json['updated_by'] as int?)
          : null,
      realPostId: json['Real_Post_id'] as int?,
      totalRemix: _parseInt(json['TotalRemix'] ?? json['totalRemix'] ?? json['total_remix']),
      totalLike: _parseInt(json['TotalLike'] ?? json['totalLike'] ?? json['likeCount'] ?? json['total_like']),
      totalComment: _parseInt(json['TotalComment'] ?? json['totalComment'] ?? json['commentCount'] ?? json['total_comment']),
      totalGifts: _parseInt(json['TotalGifts'] ?? json['totalGifts'] ?? json['total_gifts']),
      totalShare: _parseInt(json['TotalShare'] ?? json['totalShare'] ?? json['reShare'] ?? json['total_share']),
      totalSaves: _parseTotalSaves(json),
      savedUser: _parseSavedUser(json['savedUser']),
      senderName: json['SenderName'] as String?,
      senderLogo: json['SenderLogo'] as String?,
      senderBio: json['SenderBio'] as String?,
      isFollowedByMe: json['isFollowedByMe'] as bool? ??
          json['SenderIsFollowed'] as bool? ??
          json['is_followed_by_me'] as bool?,
      challenName: (json['ChallenName'] ?? json['challenName']) as String?,
      isProductToBuy: json['isProductToBuy'] as bool? ?? false,
      postType: (json['PostType'] ?? json['post_type']) as String?,
      reShare: _parseInt(json['reShare'] ?? json['ReShare']),
      roseCount: json['roseCount'] as int? ?? 0,
      diamondCount: json['diamondCount'] as int? ?? 0,
      likedByMe: json['likedByMe'] as bool?,
      realPostLikeId: json['Real_Post_Like_id'] as int?,
      voteEnabled: json['vote_enabled'] as bool?,
      voteOptions: (json['vote_options'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      voteExpiry: json['vote_expiry'] as String?,
      voteCount: json['voteCount'] as int?,
      votedByMe: json['votedByMe'] as bool?,
      totalVote: json['totalVote'] as int?,
      myVote: json['myVote'] as String?,
      voteSummary: _parseVoteSummary(json['voteSummary']),
      contentType: (json['contentType'] ??
              json['content_type'] ??
              json['ContentType']) as String?,
      emotionTag: (json['emotionTag'] ?? json['emotion_tag']) as String?,
      isEffectApplied: json['IsEffectApplied'] as bool?,
      effectName: (json['EffectName'] ?? json['effectName']) as String?,
      effectImage: json['EffectImage'] as String?,
      challengeEffectName:
          (json['challenge_effect_name'] ??
                  json['challengeEffectName'] ??
                  json['ChallengeEffectName']) as String?,
      textPostContent: (json['textPostContent'] ??
              json['text_post_content']) as String?,
      location: json['location'] as Map<String, dynamic>?,
      locationAddress: _parseLocationAddress(json),
      isVisibility: json['isVisibility'] as bool? ??
          json['is_visibility'] as bool? ??
          (json['visibility'] != null ? json['visibility'] as bool : null),
      policies: json['policies'] as String?,
      allowComments: json['allowComments'] as bool?,
      allowReuseOfContent: json['allowReuseOfContent'] as bool?,
      contentDisclosureAds: json['contentDisclosureAds'] as bool?,
      alternativeText: json['alternativeText'] as String?,
      aiGeneratedContent: json['aiGeneratedContent'] as bool?,
      identifySimilarProducts: json['identifySimilarProducts'] as bool?,
      allowVisualSearch: json['allowVisualSearch'] as bool?,
      saveToDevice: json['saveToDevice'] as bool?,
      saveWithWatermark: json['saveWithWatermark'] as bool?,
      pinVideo: json['pinVideo'] as bool?,
      audienceControl: json['audienceControl'] as String?,
      viewCount: json['viewCount'] as int?,

    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'Discription': description,
      'image': image,
      'emozi': emoji,
      'VideoUrl': videoUrl,
      'Coverimage': coverImage,
      'Status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (reelType != null) 'ReelType': reelType,
      if (songs != null) 'Songs': songs,
      if (trackId != null) 'trackId': trackId,
      if (songImage != null) 'songImage': songImage,
      if (caption != null) 'capiton': caption,
      if (hashtag != null) 'hashtag': hashtag,
      if (createdBy != null) 'created_by': createdBy,
      if (qrCode != null) 'qrCode': qrCode,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (realPostId != null) 'Real_Post_id': realPostId,
      if (totalRemix != null) 'TotalRemix': totalRemix,
      if (totalLike != null) 'TotalLike': totalLike,
      if (totalComment != null) 'TotalComment': totalComment,
      if (totalGifts != null) 'TotalGifts': totalGifts,
      if (totalShare != null) 'TotalShare': totalShare,
      if (totalSaves != null) 'TotalSave': totalSaves,
      if (savedUser != null) 'savedUser': savedUser,
      if (senderName != null) 'SenderName': senderName,
      if (senderLogo != null) 'SenderLogo': senderLogo,
      if (senderBio != null) 'SenderBio': senderBio,
      if (isFollowedByMe != null) 'isFollowedByMe': isFollowedByMe,
      if (challenName != null) 'ChallenName': challenName,
      if (isProductToBuy != null) 'isProductToBuy': isProductToBuy,
      if (postType != null) 'PostType': postType,
      if (reShare != null) 'reShare': reShare,
      if (roseCount != null) 'roseCount': roseCount,
      if (diamondCount != null) 'diamondCount': diamondCount,
      if (voteEnabled != null) 'vote_enabled': voteEnabled,
      if (voteOptions != null) 'vote_options': voteOptions,
      if (voteExpiry != null) 'vote_expiry': voteExpiry,
      if (voteCount != null) 'voteCount': voteCount,
      if (votedByMe != null) 'votedByMe': votedByMe,
      if (totalVote != null) 'totalVote': totalVote,
      if (myVote != null) 'myVote': myVote,
      if (voteSummary != null) 'voteSummary': voteSummary,
      if (contentType != null) 'contentType': contentType,
      if (emotionTag != null) 'emotionTag': emotionTag,
      if (isEffectApplied != null) 'IsEffectApplied': isEffectApplied,
      if (effectName != null) 'EffectName': effectName,
      if (effectImage != null) 'EffectImage': effectImage,
      if (challengeEffectName != null)
        'challenge_effect_name': challengeEffectName,
      if (textPostContent != null) 'textPostContent': textPostContent,
    };
  }
}
