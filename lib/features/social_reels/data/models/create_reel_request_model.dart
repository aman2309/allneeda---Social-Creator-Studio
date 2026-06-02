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
    this.songs,
    this.trackId,
    this.songImage,
    this.caption,
    this.hashtag,
    this.shareTo,
    this.shoppingDealsItemId,
    this.tagged,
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
  final String? songs;
  final String? trackId;
  final String? songImage;
  final String? caption;
  final String? hashtag;
  final List<String>? shareTo;
  final String? shoppingDealsItemId;
  final List<String>? tagged;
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
      'title': title,
      // Backend field is spelled "Discription"
      'Discription': description,
      // Backend expects arrays for image and VideoUrl
      'image': image,
      'emozi': emoji,
      'VideoUrl': videoUrl,
      'Coverimage': coverImage,
      'Status': status,
      // Always include tagged array (MongoDB IDs)
      'tagged': tagged ?? <String>[],
    };

    // Only include shoppingDealsItem_id if it has a valid value
    if (shoppingDealsItemId != null && shoppingDealsItemId!.isNotEmpty) {
      json['shoppingDealsItem_id'] = shoppingDealsItemId;
    }

    if (reelType != null) {
      json['ReelType'] = reelType;
    }

    // Only include Songs if it has a value
    if (songs != null && songs!.isNotEmpty) {
      json['Songs'] = songs;
    }

    // Only include trackId if it has a value
    if (trackId != null && trackId!.isNotEmpty) {
      json['trackId'] = trackId;
    }

    // Only include SongImage if it has a value
    if (songImage != null && songImage!.isNotEmpty) {
      json['SongImage'] = songImage;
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
    json['allowReuseOfContent'] = allowReuseOfContent;
    json['contentDisclosureAds'] = contentDisclosureAds;
    if (alternativeText != null && alternativeText!.isNotEmpty) {
      json['alternativeText'] = alternativeText;
    }
    json['aiGeneratedContent'] = aiGeneratedContent;
    json['identifySimilarProducts'] = identifySimilarProducts;
    json['allowVisualSearch'] = allowVisualSearch;
    json['saveToDevice'] = saveToDevice;
    json['saveWithWatermark'] = saveWithWatermark;
    json['audienceControl'] = audienceControl;
    json['allowDownload'] = allowDownload;
    return json;
  }
}
