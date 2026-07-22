import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:mr_amani_customer_app/core/utils/location_address_formatter.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel_challenge_model.dart';

import '../../domain/entities/reel.dart';
import '../../domain/entities/reel_business_tag.dart';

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
    super.businessTags = const [],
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
    super.creatorMongoId,
    super.options,
    super.vsItem1,
    super.vsItem2,
    super.challengeType,
    super.question,
    super.duration,
    super.expiresAt,

    super.averageRating,
    super.totalRatings,
    super.myStarRating,

    super.rules,
    super.rewardTitle,
    super.rewardUsage,
    super.participantCount,
    super.maxParticipants,

    super.allowMultipleAnswers,

  });

  static const Object _copyWithUnset = Object();

  ReelModel copyWith({
    int? totalLike,
    int? totalComment,
    int? totalSaves,
    bool? likedByMe,
    Object? realPostLikeId = _copyWithUnset,
    int? viewCount,

    // ADD THESE
    int? averageRating,
    int? totalRatings,
    int? myStarRating,

    String? rules,
    String? rewardTitle,
    String? rewardUsage,
    int? participantCount,
    int? maxParticipants,
  }) {
    return ReelModel(
      id: id,
      title: title,
      description: description,
      image: image,
      emoji: emoji,
      videoUrl: videoUrl,
      coverImage: coverImage,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      reelType: reelType,
      songs: songs,
      trackId: trackId,
      songImage: songImage,
      caption: caption,
      hashtag: hashtag,
      businessTags: businessTags,
      createdBy: createdBy,
      qrCode: qrCode,
      updatedBy: updatedBy,
      realPostId: realPostId,
      totalRemix: totalRemix,
      totalLike: totalLike ?? this.totalLike,
      totalComment: totalComment ?? this.totalComment,
      totalGifts: totalGifts,
      totalShare: totalShare,
      totalSaves: totalSaves ?? this.totalSaves,
      savedUser: savedUser,
      senderName: senderName,
      senderLogo: senderLogo,
      senderBio: senderBio,
      isFollowedByMe: isFollowedByMe,
      challenName: challenName,
      isProductToBuy: isProductToBuy,
      postType: postType,
      reShare: reShare,
      roseCount: roseCount,
      diamondCount: diamondCount,
      likedByMe: likedByMe ?? this.likedByMe,
      realPostLikeId: identical(realPostLikeId, _copyWithUnset)
          ? this.realPostLikeId
          : realPostLikeId as int?,
      voteEnabled: voteEnabled,
      voteOptions: voteOptions,
      voteExpiry: voteExpiry,
      voteCount: voteCount,
      votedByMe: votedByMe,
      totalVote: totalVote,
      myVote: myVote,
      voteSummary: voteSummary,
      contentType: contentType,
      emotionTag: emotionTag,
      isEffectApplied: isEffectApplied,
      effectName: effectName,
      effectImage: effectImage,
      challengeEffectName: challengeEffectName,
      textPostContent: textPostContent,
      location: location,
      locationAddress: locationAddress,
      isVisibility: isVisibility,
      policies: policies,
      allowComments: allowComments,
      allowReuseOfContent: allowReuseOfContent,
      contentDisclosureAds: contentDisclosureAds,
      alternativeText: alternativeText,
      aiGeneratedContent: aiGeneratedContent,
      identifySimilarProducts: identifySimilarProducts,
      allowVisualSearch: allowVisualSearch,
      saveToDevice: saveToDevice,
      saveWithWatermark: saveWithWatermark,
      pinVideo: pinVideo,
      audienceControl: audienceControl,
      viewCount: viewCount ?? this.viewCount,
      options: options,
      vsItem1: vsItem1,
      vsItem2: vsItem2,
      challengeType: challengeType,
      question: question,
      duration: duration,
      expiresAt: expiresAt,

      averageRating: averageRating ?? this.averageRating,
      totalRatings: totalRatings ?? this.totalRatings,
      myStarRating: myStarRating ?? this.myStarRating,

      rules: rules ?? this.rules,

      rewardTitle: rewardTitle ?? this.rewardTitle,

      rewardUsage: rewardUsage ?? this.rewardUsage,

      participantCount:
      participantCount ?? this.participantCount,

      maxParticipants:
      maxParticipants ?? this.maxParticipants,

      allowMultipleAnswers: allowMultipleAnswers,

    );
  }

  /// Parse location address from API - checks location object and top-level fields.
  static String? _parseLocationAddress(Map<String, dynamic> json) {
    String? raw;
    final loc = json['location'];
    if (loc is Map<String, dynamic>) {
      final addr =
          loc['address'] ?? loc['location_address'] ?? loc['location_name'];
      if (addr is String && addr.isNotEmpty) raw = addr;
    }
    raw ??=
        (json['location_address'] ??
                json['locationAddress'] ??
                json['location_name'] ??
                json['address'])
            as String?;
    if (raw == null || raw.trim().isEmpty) return null;
    return LocationAddressFormatter.formatForDisplay(raw);
  }

  /// Helper to parse voteSummary JSON into a `Map<String, int>`.
  /// Expected format from API:
  /// {
  ///   "total": 7,
  ///   "Yes": 2,
  ///   "No": 5
  /// }
  /// Parse savedUser array from API: [162, 26] -> `List<int>`.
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

  static int _parseViewCount(Map<String, dynamic> json) {
    final candidates = <dynamic>[
      json['TotalView'],
      json['totalView'],
      json['TotalViews'],
      json['totalViews'],
      json['total_view'],
      json['viewCount'],
      json['ViewCount'],
      json['view_count'],
      json['views'],
    ];

    return candidates
        .map(_parseInt)
        .fold<int>(0, (max, count) => count > max ? count : max);
  }

  static List<String> _parseMediaList(dynamic raw) {
    if (raw == null) return const [];

    if (raw is List) {
      return AudioPostUtils.filterNonEmptyMediaUrls(
        raw
            .map(_parseMediaString)
            .where((e) => e != null)
            .cast<String>()
            .toList(),
      );
    }

    if (raw is Map<String, dynamic>) {
      final value = _parseMediaString(raw);
      return value == null
          ? const []
          : AudioPostUtils.filterNonEmptyMediaUrls([value]);
    }

    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return const [];

      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) return _parseMediaList(decoded);
        } catch (_) {
          final inner = trimmed.substring(1, trimmed.length - 1);
          return AudioPostUtils.filterNonEmptyMediaUrls(
            inner
                .split(',')
                .map((e) => e.trim().replaceAll(RegExp(r'''^['"]|['"]$'''), ''))
                .toList(),
          );
        }
      }

      return AudioPostUtils.filterNonEmptyMediaUrls([trimmed]);
    }

    return AudioPostUtils.filterNonEmptyMediaUrls([raw.toString()]);
  }

  static String? _parseMediaString(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map<String, dynamic>) {
      const urlKeys = [
        'url',
        'path',
        'mediaUrl',
        'media_url',
        'secure_url',
        'Location',
        'location',
      ];
      for (final key in urlKeys) {
        final value = _parseMediaString(raw[key]);
        if (value != null && value.trim().isNotEmpty) return value.trim();
      }
      return null;
    }
    final value = raw.toString().trim();
    return value.isEmpty ? null : value;
  }

  static String _parseFirstMediaString(List<dynamic> candidates) {
    for (final candidate in candidates) {
      final values = _parseMediaList(candidate);
      if (values.isNotEmpty) return values.first;
    }
    return '';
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

  /// Parse businessTag from API — list of ids and/or populated tag objects.
  static List<ReelBusinessTag> _parseBusinessTags(dynamic raw) {
    if (raw == null || raw is! List) return const [];

    final tags = <ReelBusinessTag>[];
    for (final item in raw) {
      if (item is String) {
        final name = item.trim();
        if (name.isNotEmpty) tags.add(ReelBusinessTag(id: 0, name: name));
        continue;
      }
      if (item is int) {
        if (item > 0) tags.add(ReelBusinessTag(id: item, name: ''));
        continue;
      }
      if (item is num) {
        final id = item.toInt();
        if (id > 0) tags.add(ReelBusinessTag(id: id, name: ''));
        continue;
      }
      if (item is Map<String, dynamic>) {
        final nested =
            item['BusinessTag'] ??
            item['businessTag'] ??
            item['tag'] ??
            item['business_tag'];
        final Map<String, dynamic> source = nested is Map<String, dynamic>
            ? nested
            : item;
        final id = _parseBusinessTagId(source) != 0
            ? _parseBusinessTagId(source)
            : _parseBusinessTagId(item);
        final name =
            (source['name'] as String? ??
                    item['name'] as String? ??
                    source['title'] as String? ??
                    '')
                .trim();
        if (id > 0 || name.isNotEmpty) {
          tags.add(ReelBusinessTag(id: id, name: name));
        }
      }
    }
    return tags;
  }

  static int _parseBusinessTagId(Map<String, dynamic> json) {
    const idKeys = <String>[
      'BusinessTag_id',
      'businessTag_id',
      'BusinessTagId',
      'businessTagId',
      'id',
    ];
    for (final key in idKeys) {
      final raw = json[key];
      if (raw is int && raw > 0) return raw;
      if (raw is num && raw.toInt() > 0) return raw.toInt();
      if (raw is String) {
        final parsed = int.tryParse(raw);
        if (parsed != null && parsed > 0) return parsed;
      }
    }
    return 0;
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

  static bool? _parseNullableBool(dynamic raw) {
    if (raw == null) return null;
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    if (raw is String) {
      final normalized = raw.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return null;
  }

  static bool? _parseAllowComments(Map<String, dynamic> json) {
    final direct = _parseNullableBool(
      json['allowComments'] ??
          json['allow_comments'] ??
          json['AllowComments'] ??
          json['commentsEnabled'] ??
          json['comments_enabled'],
    );
    if (direct != null) return direct;

    for (final key in ['settings', 'privacy', 'postSettings', 'moreOptions']) {
      final nested = json[key];
      if (nested is Map<String, dynamic>) {
        final nestedValue = _parseNullableBool(
          nested['allowComments'] ??
              nested['allow_comments'] ??
              nested['commentsEnabled'],
        );
        if (nestedValue != null) return nestedValue;
      }
    }
    return null;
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
    String? creatorMongoId;
    if (json['created_by'] != null) {
      if (json['created_by'] is Map<String, dynamic>) {
        final creatorObj = json['created_by'] as Map<String, dynamic>;
        // If it's an object, extract user_id and mongo _id
        createdByValue = creatorObj['user_id'] as int?;
        creatorMongoId = creatorObj['_id']?.toString();
      } else if (json['created_by'] is int) {
        createdByValue = json['created_by'] as int;
      }
    }

    try {
      return ReelModel(
        id: json['_id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['Discription'] as String? ?? '',
        image: _parseMediaList(
          json['image'] ?? json['Image'] ?? json['images'] ?? json['Images'],
        ),
        emoji: json['emozi'] as String? ?? '',
        videoUrl: _parseMediaList(
          json['VideoUrl'] ??
              json['videoUrl'] ??
              json['video_url'] ??
              json['videos'] ??
              json['video'],
        ),
        coverImage: _parseFirstMediaString([
          json['Coverimage'],
          json['CoverImage'],
          json['coverImage'],
          json['cover_image'],
          json['thumbnailUrl'],
          json['thumbnail_url'],
          json['thumbnail'],
          json['thumb'],
        ]),
        status: json['Status'] as bool? ?? false,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : DateTime.now(),
        // reelType: json['ReelType'] as String?,
        reelType: json['ReelType']?.toString(),
        // songs: (json['Songs'] ?? json['songs'] ?? json['song']) as String?,
        songs: (() {
          final value = json['Songs'] ?? json['songs'] ?? json['song'];

          if (value == null) return null;

          if (value is String) return value;

          if (value is Map<String, dynamic>) {
            return value['title']?.toString() ??
                value['name']?.toString() ??
                value['song']?.toString();
          }

          return value.toString();
        })(),
        // trackId:
        //     (json['trackId'] ?? json['TrackId'] ?? json['track_id']) as String?,
        trackId: (() {
          final value =
              json['trackId'] ??
                  json['TrackId'] ??
                  json['track_id'];

          if (value == null) return null;
          if (value is String) return value;
          if (value is Map<String, dynamic>) {
            return value['_id']?.toString() ??
                value['id']?.toString();
          }
          return value.toString();
        })(),
        songImage: AudioPostUtils.resolveSongImageFromJson(json),
        // caption: json['capiton'] as String?,
        caption: (json['caption'] ?? json['capiton'] ?? json['Caption'])
            ?.toString(),
        hashtag: _parseHashtag(json['hashtag'] ?? json['Hashtag']),
        businessTags: _parseBusinessTags(
          json['businessTag'] ?? json['businessTags'] ?? json['BusinessTag'],
        ),
        createdBy: createdByValue,
        creatorMongoId: creatorMongoId,

        qrCode: (json['qrCode'] ??
            json['QrCode'] ??
            json['qr_code'])
            ?.toString(),

        // updatedBy: json['updated_by'] != null
        //     ? (json['updated_by'] is Map<String, dynamic>
        //           ? json['updated_by']['user_id'] as int?
        //           : json['updated_by'] as int?)
        //     : null,
        updatedBy: (() {
          final value = json['updated_by'];

          if (value == null) return null;

          if (value is Map<String, dynamic>) {
            final id = value['user_id'];
            if (id is int) return id;
            if (id is String) return int.tryParse(id);
            return null;
          }

          if (value is int) return value;

          if (value is String) return int.tryParse(value);

          return null;
        })(),
        realPostId: json['Real_Post_id'] as int?,
        totalRemix: _parseInt(
          json['TotalRemix'] ?? json['totalRemix'] ?? json['total_remix'],
        ),
        totalLike: _parseInt(
          json['TotalLike'] ??
              json['totalLike'] ??
              json['likeCount'] ??
              json['total_like'],
        ),
        totalComment: _parseInt(
          json['TotalComment'] ??
              json['totalComment'] ??
              json['commentCount'] ??
              json['total_comment'],
        ),
        totalGifts: _parseInt(
          json['TotalGifts'] ?? json['totalGifts'] ?? json['total_gifts'],
        ),
        totalShare: _parseInt(
          json['TotalShare'] ??
              json['totalShare'] ??
              json['reShare'] ??
              json['total_share'],
        ),
        totalSaves: _parseTotalSaves(json),
        savedUser: _parseSavedUser(json['savedUser']),
        senderName: json['SenderName']?.toString(),
        senderLogo: json['SenderLogo']?.toString(),
        senderBio: json['SenderBio']?.toString(),

        isFollowedByMe:
        json['isFollowedByMe'] as bool? ??
            json['SenderIsFollowed'] as bool? ??
            json['is_followed_by_me'] as bool?,
        challenName: (json['ChallenName'] ?? json['challenName']) as String?,
        isProductToBuy: json['isProductToBuy'] as bool? ?? false,
        postType: (json['PostType'] ?? json['post_type'])?.toString(),

        reShare: _parseInt(json['reShare'] ?? json['ReShare']),
        roseCount: json['roseCount'] as int? ?? 0,
        diamondCount: json['diamondCount'] as int? ?? 0,
        likedByMe: json['likedByMe'] as bool?,
        realPostLikeId: json['Real_Post_Like_id'] as int?,
        voteEnabled: json['vote_enabled'] as bool?,
        // voteOptions: (json['vote_options'] as List<dynamic>?)
        //     ?.map((e) => e as String)
        //     .toList(),
        // voteExpiry: json['vote_expiry'] as String?,
        // voteCount: json['voteCount'] as int?,
        // votedByMe: json['votedByMe'] as bool?,
        // totalVote: json['totalVote'] as int?,
        // myVote: json['myVote'] as String?,
        voteOptions: (json['vote_options'] as List?)
            ?.map((e) {
          if (e is String) return e;

          if (e is Map<String, dynamic>) {
            return e['title']?.toString() ??
                e['name']?.toString() ??
                e['option']?.toString() ??
                e['text']?.toString() ??
                '';
          }

          return e.toString();
        })
            .where((e) => e.isNotEmpty)
            .toList(),

        voteExpiry: json['vote_expiry']?.toString(),

        voteCount: (() {
          final value = json['voteCount'];
          if (value == null) return null;
          if (value is int) return value;
          if (value is num) return value.toInt();
          if (value is String) return int.tryParse(value);
          return null;
        })(),

        votedByMe: (() {
          final value = json['votedByMe'];
          if (value == null) return null;
          if (value is bool) return value;
          if (value is num) return value != 0;
          if (value is String) {
            final v = value.toLowerCase();
            return v == 'true' || v == '1';
          }
          return null;
        })(),

        totalVote: (() {
          final value = json['totalVote'];
          if (value == null) return null;
          if (value is int) return value;
          if (value is num) return value.toInt();
          if (value is String) return int.tryParse(value);
          return null;
        })(),

        myVote: (() {
          final value = json['myVote'];
          if (value == null) return null;

          if (value is String) return value;

          if (value is Map<String, dynamic>) {
            return value['option']?.toString() ??
                value['title']?.toString() ??
                value['name']?.toString() ??
                value['value']?.toString();
          }

          return value.toString();
        })(),
        voteSummary: _parseVoteSummary(json['voteSummary']),

        contentType:
        (json['contentType'] ??
            json['content_type'] ??
            json['ContentType'])
            ?.toString(),

        emotionTag:
        (json['emotionTag'] ??
            json['emotion_tag'])
            ?.toString(),

        isEffectApplied: json['IsEffectApplied'] as bool?,

        // effectName: (json['EffectName'] ?? json['effectName']) as String?,
        // effectImage: json['EffectImage'] as String?,
        effectName:
        (json['EffectName'] ??
            json['effectName'])
            ?.toString(),

        effectImage: json['EffectImage']?.toString(),

        // challengeEffectName:
        // (json['challenge_effect_name'] ??
        //     json['challengeEffectName'] ??
        //     json['ChallengeEffectName'])
        // as String?,
        textPostContent:
        (json['textPostContent'] ?? json['text_post_content']) as String?,
        // location: json['location'] as Map<String, dynamic>?,
        location: json['location'] is Map<String, dynamic>
            ? json['location'] as Map<String, dynamic>
            : null,

        locationAddress: _parseLocationAddress(json),
        isVisibility:
        json['isVisibility'] as bool? ??
            json['is_visibility'] as bool? ??
            (json['visibility'] != null ? json['visibility'] as bool : null),
        policies: json['policies']?.toString(),
        allowComments: _parseAllowComments(json),
        allowReuseOfContent: _parseNullableBool(
          json['allowReuseOfContent'] ?? json['allow_reuse_of_content'],
        ),
        contentDisclosureAds: _parseNullableBool(
          json['contentDisclosureAds'] ?? json['content_disclosure_ads'],
        ),

        alternativeText:
        (json['alternativeText'] ??
            json['alternative_text'])
            ?.toString(),

        aiGeneratedContent: _parseNullableBool(
          json['aiGeneratedContent'] ?? json['ai_generated_content'],
        ),
        identifySimilarProducts: _parseNullableBool(
          json['identifySimilarProducts'] ?? json['identify_similar_products'],
        ),
        allowVisualSearch: _parseNullableBool(
          json['allowVisualSearch'] ?? json['allow_visual_search'],
        ),
        saveToDevice: _parseNullableBool(
          json['saveToDevice'] ?? json['save_to_device'],
        ),
        saveWithWatermark: _parseNullableBool(
          json['saveWithWatermark'] ?? json['save_with_watermark'],
        ),
        pinVideo: json['pinVideo'] as bool?,
        audienceControl:
        (json['audienceControl'] ?? json['audience_control']) as String?,
        viewCount: _parseViewCount(json),

        averageRating: (() {
          final value = json['averageRating'] ?? json['AverageRating'];

          if (value == null) return null;
          if (value is int) return value;
          if (value is num) return value.toInt();
          if (value is String) return int.tryParse(value);

          return null;
        })(),

        totalRatings: (() {
          final value = json['totalRatings'] ?? json['TotalRatings'];

          if (value == null) return null;
          if (value is int) return value;
          if (value is num) return value.toInt();
          if (value is String) return int.tryParse(value);

          return null;
        })(),

        myStarRating: (() {
          final value = json['myStarRating'];

          if (value == null) return null;
          if (value is int) return value;
          if (value is num) return value.toInt();
          if (value is String) return int.tryParse(value);

          return null;
        })(),

        challengeType: json['challengeType']?.toString(),

        question: json['question']?.toString(),

        duration: json['duration']?.toString(),

        expiresAt: json['expiresAt']?.toString(),

        rules: json["Rules"]?.toString(),

        rewardTitle:
        json["RewardInfo"]?["title"]?.toString(),

        rewardUsage:
        json["RewardInfo"]?["usage"]?.toString(),

        participantCount: (() {
          final value = json["ParticipantCount"];

          if (value == null) return null;

          if (value is int) return value;

          if (value is num) return value.toInt();

          return int.tryParse(value.toString());
        })(),

        maxParticipants: (() {
          final value = json["MaxParticipants"];

          if (value == null) return null;

          if (value is int) return value;

          if (value is num) return value.toInt();

          return int.tryParse(value.toString());
        })(),

        allowMultipleAnswers: json['allowMultipleAnswers'] as bool?,

        options: (json['options'] as List?)
            ?.map(
              (e) => ReelVoteOption.fromJson(
            Map<String, dynamic>.from(e),
          ),
        )
            .toList(),

        vsItem1: json['vsItem1'] is Map
            ? ReelVsItem.fromJson(
          Map<String, dynamic>.from(json['vsItem1']),
        )
            : null,

        vsItem2: json['vsItem2'] is Map
            ? ReelVsItem.fromJson(
          Map<String, dynamic>.from(json['vsItem2']),
        )
            : null,
      );
    }catch (e, s) {
      debugPrint("ERROR => $e");
      debugPrint("$s");
      rethrow;
    }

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
      if (viewCount != null) 'viewCount': viewCount,

      if (challengeType != null) 'challengeType': challengeType,
      if (question != null) 'question': question,
      if (duration != null) 'duration': duration,
      if (expiresAt != null) 'expiresAt': expiresAt,

      if (averageRating != null) 'averageRating': averageRating,
      if (totalRatings != null) 'totalRatings': totalRatings,
      if (myStarRating != null) 'myStarRating': myStarRating,

      if (rules != null)
        "Rules": rules,

      if (rewardTitle != null || rewardUsage != null)
        "RewardInfo": {
          "title": rewardTitle,
          "usage": rewardUsage,
        },

      if (participantCount != null)
        "ParticipantCount": participantCount,

      if (maxParticipants != null)
        "MaxParticipants": maxParticipants,

      if (allowMultipleAnswers != null)
        'allowMultipleAnswers': allowMultipleAnswers,
      if (options != null)
        'options': options!.map((e) => e.toJson()).toList(),
      if (vsItem1 != null)
        'vsItem1': vsItem1!.toJson(),
      if (vsItem2 != null)
        'vsItem2': vsItem2!.toJson(),
    };
  }

  ReelModel copyWithAllowComments(bool allowComments) {
    return ReelModel(
      id: id,
      title: title,
      description: description,
      image: image,
      emoji: emoji,
      videoUrl: videoUrl,
      coverImage: coverImage,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      reelType: reelType,
      songs: songs,
      trackId: trackId,
      songImage: songImage,
      caption: caption,
      hashtag: hashtag,
      businessTags: businessTags,
      createdBy: createdBy,
      qrCode: qrCode,
      updatedBy: updatedBy,
      realPostId: realPostId,
      totalRemix: totalRemix,
      totalLike: totalLike,
      totalComment: totalComment,
      totalGifts: totalGifts,
      totalShare: totalShare,
      totalSaves: totalSaves,
      savedUser: savedUser,
      senderName: senderName,
      senderLogo: senderLogo,
      senderBio: senderBio,
      isFollowedByMe: isFollowedByMe,
      challenName: challenName,
      isProductToBuy: isProductToBuy,
      postType: postType,
      reShare: reShare,
      roseCount: roseCount,
      diamondCount: diamondCount,
      likedByMe: likedByMe,
      realPostLikeId: realPostLikeId,
      voteEnabled: voteEnabled,
      voteOptions: voteOptions,
      voteExpiry: voteExpiry,
      voteCount: voteCount,
      votedByMe: votedByMe,
      totalVote: totalVote,
      myVote: myVote,
      voteSummary: voteSummary,
      contentType: contentType,
      emotionTag: emotionTag,
      isEffectApplied: isEffectApplied,
      effectName: effectName,
      effectImage: effectImage,
      challengeEffectName: challengeEffectName,
      textPostContent: textPostContent,
      location: location,
      locationAddress: locationAddress,
      isVisibility: isVisibility,
      policies: policies,
      allowComments: allowComments,
      allowReuseOfContent: allowReuseOfContent,
      contentDisclosureAds: contentDisclosureAds,
      alternativeText: alternativeText,
      aiGeneratedContent: aiGeneratedContent,
      identifySimilarProducts: identifySimilarProducts,
      allowVisualSearch: allowVisualSearch,
      saveToDevice: saveToDevice,
      saveWithWatermark: saveWithWatermark,
      pinVideo: pinVideo,
      audienceControl: audienceControl,
      viewCount: viewCount,

      options: options,
      vsItem1: vsItem1,
      vsItem2: vsItem2,
      challengeType: challengeType,
      question: question,
      duration: duration,
      expiresAt: expiresAt,

      averageRating: averageRating,
      totalRatings: totalRatings,
      myStarRating: myStarRating,

      allowMultipleAnswers: allowMultipleAnswers,
    );
  }
}
