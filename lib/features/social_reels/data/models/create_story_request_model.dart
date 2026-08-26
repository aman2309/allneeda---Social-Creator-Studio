import 'create_reel_request_model.dart';

/// Request model for creating a social story
class CreateStoryRequestModel {
  const CreateStoryRequestModel({
    required this.title,
    required this.description,
    required this.image,
    required this.emoji,
    required this.videoUrl,
    required this.coverImage,
    required this.status,
    required this.postType,
    this.songs,
    this.trackId,
    this.songImage,
    this.caption,
    this.hashtag,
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
    this.allowUserToDownload = false,
  });

  final String title;
  final String description;
  final List<String> image;
  final String emoji;
  final List<String> videoUrl;
  final String coverImage;
  final bool status;
  final String postType; // "Image" or "Video"
  final String? songs;
  final String? trackId;
  final String? songImage;
  final String? caption;
  final String? hashtag;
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
  final bool allowUserToDownload;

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
      'ReelType': 'Story',
      'PostType': postType,
      // Always include tagged array (MongoDB IDs)
      'tagged': tagged ?? <String>[],
      'contentType': contentType.value,
    };

    if (songs != null && songs!.isNotEmpty) {
      json['Songs'] = songs;
    }

    if (trackId != null && trackId!.isNotEmpty) {
      json['trackId'] = trackId;
    }

    if (songImage != null && songImage!.isNotEmpty) {
      json['songImage'] = songImage;
    }

    if (caption != null && caption!.isNotEmpty) {
      json['capiton'] = caption;
    }

    if (hashtag != null && hashtag!.isNotEmpty) {
      json['hashtag'] = hashtag;
    }

    if (effectImage != null && effectImage!.isNotEmpty) {
      json['effectImage'] = effectImage;
    }

    if (effectName != null && effectName!.isNotEmpty) {
      json['effectName'] = effectName;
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

    if (voteEnabled != null) {
      json['vote_enabled'] = voteEnabled;
    }

    if (voteOptions != null && voteOptions!.isNotEmpty) {
      json['vote_options'] = voteOptions;
    }

    if (voteExpiry != null && voteExpiry!.isNotEmpty) {
      json['vote_expiry'] = voteExpiry;
    }

    if (challengeEffectName != null && challengeEffectName!.isNotEmpty) {
      json['challenge_effect_name'] = challengeEffectName;
    }

    if (location != null) {
      json['location'] = location;
    }

    json['link'] = link ?? '';

    json['isVisibility'] = isVisibility;
    json['allowUserToDownload'] = allowUserToDownload;

    return json;
  }
}
