import '../../domain/entities/social_media_live.dart';
import '../../domain/entities/live_recording.dart';
import 'live_recording_model.dart';

/// Social media live data model
class SocialMediaLiveModel extends SocialMediaLive {
  const SocialMediaLiveModel({
    required super.id,
    required super.liveSubject,
    required super.liveDescription,
    required super.platforms,
    required super.reelId,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    required super.socialMediaLiveId,
    required super.token,
    required super.channelName,
    required super.uid,
    required super.appId,
    super.expiresAt,
    super.createdBy,
    super.updatedBy,
    super.isAudioOnly,
    super.typeOfCall,
    super.profilePic,
    super.audienceCount,
    super.isFollowedByMe,
    super.platform,
    super.antmediaStreamId,
    super.antmediaRoomId,
    super.contentType,
    super.recording,
    super.replayViewCount,
    super.likeCount,
    super.commentCount,
    super.isHighlighted,
    super.maxGuestSlots,
  });

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  /// Parse joinedUser: if List, return length; else try as int
  static int? _parseJoinedUserCount(dynamic v) {
    if (v == null) return null;
    if (v is List) return v.length;
    return _parseInt(v);
  }

  factory SocialMediaLiveModel.fromJson(Map<String, dynamic> json) {
    return SocialMediaLiveModel(
      id: json['_id'] as String? ?? '',
      liveSubject: json['liveSubject'] as String? ?? '',
      liveDescription: json['liveDescription'] as String? ?? '',
      platforms: LivePlatformsModel.fromJson(
        json['PlatForms'] as Map<String, dynamic>? ?? {},
      ),
      reelId: json['Reel_Id'] as int? ?? 0,
      status: json['Status'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      socialMediaLiveId: json['SocialMedia_Live_id'] as int? ?? 0,
      token: (json['token'] as String? ?? '').trim(),
      channelName: (json['channelName'] as String? ?? '').trim(),
      uid: json['uid'] as int? ?? 0,
      appId: (json['appId'] as String? ?? '').trim(),
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'] as String)
          : null,
      createdBy: (json['created_by'] is Map<String, dynamic>)
          ? LiveCreatorModel.fromJson(
              json['created_by'] as Map<String, dynamic>,
            )
          : null,
      updatedBy: (json['updated_by'] is Map<String, dynamic>)
          ? LiveCreatorModel.fromJson(
              json['updated_by'] as Map<String, dynamic>,
            )
          : null,
      isAudioOnly:
          json['isAudioOnly'] as bool? ??
          (json['typeOfCall'] as String?)?.toLowerCase() == 'audio',
      typeOfCall: json['typeOfCall'] as String?,
      profilePic: json['profilePic'] as String?,
      audienceCount:
          _parseJoinedUserCount(json['joinedUser']) ??
          _parseInt(json['joinedUserCount']) ??
          _parseInt(json['audienceCount']) ??
          _parseInt(json['audience_count']) ??
          _parseInt(json['viewerCount']) ??
          0,
      isFollowedByMe:
          json['isFollowedByMe'] as bool? ??
          json['is_followed_by_me'] as bool? ??
          json['SenderIsFollowed'] as bool?,
      platform: (json['platform'] as String?)?.trim(),
      antmediaStreamId: (json['antmedia_streamId'] as String?)?.trim(),
      antmediaRoomId: (json['antmedia_roomId'] as String?)?.trim(),
      contentType: _parseContentType(json),
      recording: json['recording'] != null
          ? LiveRecordingModel.fromJson(
              json['recording'] as Map<String, dynamic>,
            )
          : (json['recordingUrl'] != null
                ? LiveRecordingModel(
                    playbackUrl: json['recordingUrl'] as String,
                    status: LiveRecordingStatus.published,
                  )
                : null),
      replayViewCount: json['replayViewCount'] as int? ?? 0,
      likeCount: _parseInt(json['likeCount']) ?? 0,
      commentCount: _parseInt(json['commentCount']) ?? 0,
      isHighlighted: json['isHighlighted'] as bool? ?? false,
      maxGuestSlots: _parseInt(json['maxGuestSlots']),
    );
  }

  static LiveContentType _parseContentType(Map<String, dynamic> json) {
    final status = json['Status'] as bool? ?? false;
    final type =
        json['contentType']?.toString() ?? json['liveContentType']?.toString();

    if (type?.toLowerCase() == 'recordedreplay' ||
        type?.toLowerCase() == 'replay') {
      return LiveContentType.recordedReplay;
    }

    if (!status &&
        (json['recordingUrl'] != null || json['recording'] != null)) {
      return LiveContentType.recordedReplay;
    }

    return LiveContentType.activeLive;
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'liveSubject': liveSubject,
      'liveDescription': liveDescription,
      'PlatForms': (platforms as LivePlatformsModel).toJson(),
      'Reel_Id': reelId,
      'Status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'SocialMedia_Live_id': socialMediaLiveId,
      if (recording?.playbackUrl != null)
        'recordingUrl': recording!.playbackUrl,
      if (createdBy != null)
        'created_by': (createdBy as LiveCreatorModel).toJson(),
      if (updatedBy != null)
        'updated_by': (updatedBy as LiveCreatorModel).toJson(),
      if (maxGuestSlots != null) 'maxGuestSlots': maxGuestSlots,
    };
  }
}

/// Live platforms model
class LivePlatformsModel extends LivePlatforms {
  const LivePlatformsModel({
    required super.showTalk,
    required super.instagram,
    required super.facebook,
    required super.ourApp,
  });

  factory LivePlatformsModel.fromJson(Map<String, dynamic> json) {
    return LivePlatformsModel(
      showTalk: json['showTalk'] as bool? ?? false,
      instagram: json['instagram'] as bool? ?? false,
      facebook: json['facebook'] as bool? ?? false,
      ourApp: json['ourApp'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'showTalk': showTalk,
      'instagram': instagram,
      'facebook': facebook,
      'ourApp': ourApp,
    };
  }
}

/// Live creator model
class LiveCreatorModel extends LiveCreator {
  const LiveCreatorModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.phoneNo,
    required super.userId,
    super.email,
    super.userImage,
  });

  factory LiveCreatorModel.fromJson(Map<String, dynamic> json) {
    return LiveCreatorModel(
      id: json['_id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phoneNo: json['phoneNo'] as String? ?? '',
      userId: json['user_id'] as int? ?? 0,
      email: json['Email'] as String?,
      userImage: json['userImage'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNo': phoneNo,
      'user_id': userId,
      if (email != null) 'Email': email,
    };
  }
}
