/// Enum for content types in reels
enum ContentType {
  none('none'),
  challenges('challenges'),
  vote('Vote'),
  ar('AR'),
  emotions('Emotions'),
  text('text');

  const ContentType(this.value);
  final String value;

  static ContentType fromString(String value) {
    return ContentType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ContentType.none,
    );
  }
}

/// Request model for creating a social reel/post
class CreateReelRequestModel {
  const CreateReelRequestModel({
    required this.title,
    required this.description,
    required this.image,
    required this.emoji,
    required this.videoUrl,
    required this.coverImage,
    required this.status,
    this.reelType,
    this.postType,
    this.songs,
    this.trackId,
    this.songImage,
    this.caption,
    this.hashtag,
    this.shareTo,
    this.tiktokOptions,
    this.shoppingDealsItemId,
    this.tagged,
    this.businessTag,
    this.effectImage,
    this.effectName,
    this.isEffectApplied = false,
    this.deviceInfo,
    this.moodBackground,
    this.emotionTag,
    this.contentType = ContentType.none,
    this.voteEnabled,
    this.voteOptions,
    this.voteExpiry,
    this.challengeEffectName,
    this.location,
    this.link,
    this.isVisibility = true,
    this.textPostContent,
    this.policies,
    this.allowComments = true,
    this.allowReuseOfContent = true,
    this.contentDisclosureAds = false,
    this.alternativeText,
    this.aiGeneratedContent = false,
    this.identifySimilarProducts = false,
    this.allowVisualSearch = true,
    this.saveToDevice = false,
    this.saveWithWatermark = false,
    this.audienceControl = 'public',
    this.allowDownload = false,
  });

  final String title;
  final String description;
  final List<String> image;
  final String emoji;
  final List<String> videoUrl;
  final String coverImage;
  final bool status;
  final String? reelType;
  final String? postType;
  final String? songs;
  final String? trackId;
  final String? songImage;
  final String? caption;
  final String? hashtag;
  final List<String>? shareTo;
  final Map<String, dynamic>? tiktokOptions;
  final String? shoppingDealsItemId;
  final List<String>? tagged;

  /// Static master tags as strings; registered businesses as numeric ids.
  final List<Object>? businessTag;
  final String? effectImage;
  final String? effectName;
  final bool isEffectApplied;
  final String? deviceInfo;
  final String? moodBackground;
  final String? emotionTag;
  final ContentType contentType;
  final bool? voteEnabled;
  final List<String>? voteOptions;
  final String? voteExpiry;
  final String? challengeEffectName;

  /// GeoJSON Point: { "type": "Point", "coordinates": [longitude, latitude] }
  final Map<String, dynamic>? location;
  final String? link;
  final bool isVisibility;

  /// JSON string for text posts: array of { text, textColor, backgroundColor, alignment, fontSize, hasBackground }
  final String? textPostContent;

  /// policies: "Everyone" | "Friends" | "Only Me"
  final String? policies;
  final bool allowComments;
  final bool allowReuseOfContent;
  final bool contentDisclosureAds;
  final String? alternativeText;
  final bool aiGeneratedContent;
  final bool identifySimilarProducts;
  final bool allowVisualSearch;
  final bool saveToDevice;
  final bool saveWithWatermark;

  /// audienceControl: "public" | "18_plus"
  final String audienceControl;

  final bool allowDownload;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{
      // Backend field is spelled "Discription" (required, non-empty)
      'Discription': description.trim(),
      // Backend expects arrays for image and VideoUrl
      'image': image,
      'emozi': emoji,
      'VideoUrl': videoUrl,
      'Coverimage': coverImage,
      'Status': status,
      // Always include tagged array (MongoDB IDs)
      'tagged': tagged ?? <String>[],
      'businessTag': businessTag ?? <Object>[],
    };

    // Title is optional — omit when empty (backend rejects empty strings)
    final trimmedTitle = title.trim();
    if (trimmedTitle.isNotEmpty) {
      json['title'] = trimmedTitle;
    }

    // Only include shoppingDealsItem_id if it has a valid value
    if (shoppingDealsItemId != null && shoppingDealsItemId!.isNotEmpty) {
      json['shoppingDealsItem_id'] = shoppingDealsItemId;
    }

    if (reelType != null) {
      json['ReelType'] = reelType;
    }

    if (postType != null && postType!.trim().isNotEmpty) {
      json['PostType'] = postType;
    }

    // Include both legacy and new casing variants for compatibility.
    if (songs != null && songs!.isNotEmpty) {
      json['Songs'] = songs;
      json['songs'] = songs;
    }

    // Include common track id aliases used by different backend revisions.
    if (trackId != null && trackId!.isNotEmpty) {
      json['trackId'] = trackId;
      json['TrackId'] = trackId;
    }

    // Some endpoints expect SongImage, others expect songImage.
    if (songImage != null && songImage!.isNotEmpty) {
      json['SongImage'] = songImage;
      json['songImage'] = songImage;
    }

    // Only include capiton if it has a value - note: API spells it "capiton"
    if (caption != null && caption!.isNotEmpty) {
      json['capiton'] = caption;
    }

    // Only include hashtag if it has a value
    if (hashtag != null && hashtag!.isNotEmpty) {
      json['hashtag'] = hashtag;
    }

    if (shareTo != null && shareTo!.isNotEmpty) {
      json['shareTo'] = shareTo;
    }

    if (tiktokOptions != null && tiktokOptions!.isNotEmpty) {
      json['tiktokOptions'] = tiktokOptions;
    }

    // Effect fields - only pass if effect is applied
    if (isEffectApplied) {
      if (effectImage != null && effectImage!.isNotEmpty) {
        json['EffectImage'] = effectImage;
      }
      if (effectName != null && effectName!.isNotEmpty) {
        json['EffectName'] = effectName;
      }
      json['IsEffectApplied'] = true;
    }

    // Add new fields
    if (deviceInfo != null && deviceInfo!.isNotEmpty) {
      json['device_info'] = deviceInfo;
    }

    if (moodBackground != null && moodBackground!.isNotEmpty) {
      json['moodBackground'] = moodBackground;
    }

    if (emotionTag != null && emotionTag!.isNotEmpty) {
      json['emotionTag'] = emotionTag;
    }

    json['contentType'] = contentType.value;

    if (challengeEffectName != null && challengeEffectName!.isNotEmpty) {
      json['challenge_effect_name'] = challengeEffectName;
    }

    if (voteEnabled != null) {
      json['vote_enabled'] = voteEnabled;
    }

    if (voteOptions != null && voteOptions!.isNotEmpty) {
      json['vote_options'] = voteOptions;
    }

    if (voteExpiry != null && voteExpiry!.isNotEmpty) {
      json['vote_expiry'] = voteExpiry;
    }

    if (location != null) {
      json['location'] = location;
    }

    json['link'] = link ?? '';

    json['isVisibility'] = isVisibility;

    if (textPostContent != null && textPostContent!.isNotEmpty) {
      json['textPostContent'] = textPostContent;
    }

    if (policies != null && policies!.isNotEmpty) {
      json['policies'] = policies;
    }
    json['allowComments'] = allowComments;
    json['allow_comments'] = allowComments;
    json['allowReuseOfContent'] = allowReuseOfContent;
    json['allow_reuse_of_content'] = allowReuseOfContent;
    json['contentDisclosureAds'] = contentDisclosureAds;
    json['content_disclosure_ads'] = contentDisclosureAds;
    if (alternativeText != null && alternativeText!.isNotEmpty) {
      json['alternativeText'] = alternativeText;
      json['alternative_text'] = alternativeText;
    }
    json['aiGeneratedContent'] = aiGeneratedContent;
    json['ai_generated_content'] = aiGeneratedContent;
    json['identifySimilarProducts'] = identifySimilarProducts;
    json['identify_similar_products'] = identifySimilarProducts;
    json['allowVisualSearch'] = allowVisualSearch;
    json['allow_visual_search'] = allowVisualSearch;
    json['saveToDevice'] = saveToDevice;
    json['save_to_device'] = saveToDevice;
    json['saveWithWatermark'] = saveWithWatermark;
    json['save_with_watermark'] = saveWithWatermark;
    json['audienceControl'] = audienceControl;
    json['audience_control'] = audienceControl;
    json['allowDownload'] = allowDownload;
    return json;
  }
}
