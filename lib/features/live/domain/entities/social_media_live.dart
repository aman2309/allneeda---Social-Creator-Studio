import 'package:equatable/equatable.dart';
import 'live_recording.dart';

/// Social media live stream entity
class SocialMediaLive extends Equatable {
  const SocialMediaLive({
    required this.id,
    required this.liveSubject,
    required this.liveDescription,
    required this.platforms,
    required this.reelId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.socialMediaLiveId,
    required this.token,
    required this.channelName,
    required this.uid,
    required this.appId,
    this.expiresAt,
    this.createdBy,
    this.updatedBy,
    this.isAudioOnly = false,
    this.typeOfCall,
    this.profilePic,
    this.audienceCount = 0,
    this.isFollowedByMe,
    this.platform,
    this.antmediaStreamId,
    this.antmediaRoomId,
    this.contentType = LiveContentType.activeLive,
    this.recording,
    this.replayViewCount = 0,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isHighlighted = false,
    this.maxGuestSlots,
  });

  final String id;
  final String liveSubject;
  final String liveDescription;
  final LivePlatforms platforms;
  final int reelId;
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int socialMediaLiveId;
  final String token;
  final String channelName;
  final int uid;
  final String appId;
  final DateTime? expiresAt;
  final LiveCreator? createdBy;
  final LiveCreator? updatedBy;
  final bool isAudioOnly;
  final String? typeOfCall; // "audio" or "video"
  final String? profilePic; // Host's profile picture URL
  final int audienceCount;

  /// Whether current user follows the host (from API)
  final bool? isFollowedByMe;

  /// Platform: "antmedia" for Ant Media streams, null/empty for Agora
  final String? platform;

  /// Ant Media stream ID (when platform == "antmedia")
  final String? antmediaStreamId;

  /// Ant Media room ID for conference mode (when platform == "antmedia")
  final String? antmediaRoomId;

  final LiveContentType contentType;
  final LiveRecording? recording;
  final int replayViewCount;
  final int likeCount;
  final int commentCount;
  final bool isHighlighted;

  /// Host's configured cap on extra guest/co-host seats (0-9), synced from
  /// the backend. Null means the host hasn't configured it yet — distinct
  /// from 0 (host explicitly opened zero extra seats).
  final int? maxGuestSlots;

  /// Check if this is an audio-only live stream
  bool get isAudioLive => typeOfCall == 'audio' || isAudioOnly;

  SocialMediaLive copyWith({
    String? id,
    String? liveSubject,
    String? liveDescription,
    LivePlatforms? platforms,
    int? reelId,
    bool? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? socialMediaLiveId,
    String? token,
    String? channelName,
    int? uid,
    String? appId,
    DateTime? expiresAt,
    LiveCreator? createdBy,
    LiveCreator? updatedBy,
    bool? isAudioOnly,
    String? typeOfCall,
    String? profilePic,
    int? audienceCount,
    bool? isFollowedByMe,
    String? platform,
    String? antmediaStreamId,
    String? antmediaRoomId,
    LiveContentType? contentType,
    LiveRecording? recording,
    int? replayViewCount,
    int? likeCount,
    int? commentCount,
    bool? isHighlighted,
    int? maxGuestSlots,
  }) {
    return SocialMediaLive(
      id: id ?? this.id,
      liveSubject: liveSubject ?? this.liveSubject,
      liveDescription: liveDescription ?? this.liveDescription,
      platforms: platforms ?? this.platforms,
      reelId: reelId ?? this.reelId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      socialMediaLiveId: socialMediaLiveId ?? this.socialMediaLiveId,
      token: token ?? this.token,
      channelName: channelName ?? this.channelName,
      uid: uid ?? this.uid,
      appId: appId ?? this.appId,
      expiresAt: expiresAt ?? this.expiresAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      isAudioOnly: isAudioOnly ?? this.isAudioOnly,
      typeOfCall: typeOfCall ?? this.typeOfCall,
      profilePic: profilePic ?? this.profilePic,
      audienceCount: audienceCount ?? this.audienceCount,
      isFollowedByMe: isFollowedByMe ?? this.isFollowedByMe,
      platform: platform ?? this.platform,
      antmediaStreamId: antmediaStreamId ?? this.antmediaStreamId,
      antmediaRoomId: antmediaRoomId ?? this.antmediaRoomId,
      contentType: contentType ?? this.contentType,
      recording: recording ?? this.recording,
      replayViewCount: replayViewCount ?? this.replayViewCount,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      isHighlighted: isHighlighted ?? this.isHighlighted,
      maxGuestSlots: maxGuestSlots ?? this.maxGuestSlots,
    );
  }

  @override
  List<Object?> get props => [
    id,
    liveSubject,
    liveDescription,
    platforms,
    reelId,
    status,
    createdAt,
    updatedAt,
    socialMediaLiveId,
    token,
    channelName,
    uid,
    appId,
    expiresAt,
    createdBy,
    updatedBy,
    isAudioOnly,
    typeOfCall,
    profilePic,
    audienceCount,
    isFollowedByMe,
    platform,
    antmediaStreamId,
    antmediaRoomId,
    contentType,
    recording,
    replayViewCount,
    likeCount,
    commentCount,
    isHighlighted,
    maxGuestSlots,
  ];
}


/// Platforms configuration for live stream
class LivePlatforms extends Equatable {
  const LivePlatforms({
    required this.showTalk,
    required this.instagram,
    required this.facebook,
    required this.ourApp,
  });

  final bool showTalk;
  final bool instagram;
  final bool facebook;
  final bool ourApp;

  @override
  List<Object?> get props => [showTalk, instagram, facebook, ourApp];
}

/// Creator information for live stream
class LiveCreator extends Equatable {
  const LiveCreator({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.userId,
    this.email,
    this.userImage,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phoneNo;
  final int userId;
  final String? email;
  final String? userImage;

  String get fullName => '$firstName $lastName';

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    phoneNo,
    userId,
    email,
    userImage,
  ];
}
