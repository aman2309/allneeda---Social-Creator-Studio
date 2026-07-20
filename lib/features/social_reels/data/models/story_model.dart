import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:mr_amani_customer_app/core/utils/location_address_formatter.dart';

/// Story creator model for the created_by field
class StoryCreatorModel {
  const StoryCreatorModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.userId,
    this.bio,
    this.email,
    this.userImage,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phoneNo;
  final int userId;
  final String? bio;
  final String? email;
  final String? userImage;

  factory StoryCreatorModel.fromJson(Map<String, dynamic> json) {
    return StoryCreatorModel(
      id: json['_id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phoneNo: json['phoneNo'] as String? ?? '',
      userId: json['user_id'] as int? ?? 0,
      bio: json['Bio'] as String?,
      email: json['Email'] as String?,
      userImage: json['user_image'] as String?,
    );
  }

  String get fullName => '$firstName $lastName'.trim();
}

/// Story data model
class StoryModel {
  const StoryModel({
    required this.id,
    required this.title,
    required this.description,
    required this.images,
    required this.emoji,
    required this.videoUrls,
    required this.coverImage,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.songs,
    this.trackId,
    this.songImage,
    this.reelType,
    this.postType,
    this.audience,
    this.creator,
    this.updatedBy,
    this.likeCount,
    this.realPostId,
    this.hashtag,
    this.location,
    this.locationAddress,
    this.allowUserToDownload = true,
  });

  final String id;
  final String title;
  final String description;
  final List<String> images;
  final String emoji;
  final List<String> videoUrls;
  final String coverImage;
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? songs;
  final String? trackId;
  final String? songImage;
  final String? reelType;
  final String? postType;
  final String? audience;
  final StoryCreatorModel? creator;
  final int? updatedBy;
  final int? likeCount;
  final int? realPostId;
  final String? hashtag;

  /// Location GeoJSON: { "type": "Point", "coordinates": [lng, lat] }
  final Map<String, dynamic>? location;

  /// Display name/address for location
  final String? locationAddress;
  final bool allowUserToDownload;

  static bool _parseAllowUserToDownload(Map<String, dynamic> json) {
    final raw = json['allowUserToDownload'];
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    if (raw is String) {
      final normalized = raw.trim().toLowerCase();
      if (normalized == 'false' || normalized == '0') return false;
      if (normalized == 'true' || normalized == '1') return true;
    }
    return true;
  }

  /// Latitude from location coordinates
  double? get locationLat {
    if (location == null) return null;
    final coords = location!['coordinates'] as List?;
    if (coords == null || coords.length < 2) return null;
    final lat = coords[1];
    return lat is num ? lat.toDouble() : null;
  }

  /// Longitude from location coordinates
  double? get locationLng {
    if (location == null) return null;
    final coords = location!['coordinates'] as List?;
    if (coords == null || coords.isEmpty) return null;
    final lng = coords[0];
    return lng is num ? lng.toDouble() : null;
  }

  /// Whether story has location with coordinates and place name. Excludes 0,0.
  bool get hasLocation =>
      locationLat != null &&
      locationLng != null &&
      (locationLat != 0 || locationLng != 0) &&
      locationAddress != null &&
      locationAddress!.trim().isNotEmpty;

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

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    StoryCreatorModel? creator;
    if (json['created_by'] != null &&
        json['created_by'] is Map<String, dynamic>) {
      creator = StoryCreatorModel.fromJson(
        json['created_by'] as Map<String, dynamic>,
      );
    }

    return StoryModel(
      id: json['_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['Discription'] as String? ?? '',
      images: AudioPostUtils.filterNonEmptyMediaUrls(
        (json['image'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
            [],
      ),
      emoji: json['emozi'] as String? ?? '',
      videoUrls: AudioPostUtils.filterNonEmptyMediaUrls(
        (json['VideoUrl'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
      ),
      coverImage: (json['Coverimage'] as String? ?? '').trim(),
      status: json['Status'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      songs: (json['Songs'] ?? json['songs'] ?? json['song']) as String?,
      trackId:
          (json['trackId'] ?? json['TrackId'] ?? json['track_id']) as String?,
      songImage: AudioPostUtils.resolveSongImageFromJson(json),
      reelType: json['ReelType'] as String?,
      postType: json['PostType'] as String?,
      audience: json['audience'] as String?,
      creator: creator,
      updatedBy: json['updated_by'] is int ? json['updated_by'] as int : null,
      likeCount: json['likeCount'] as int? ?? 0,
      realPostId: json['Real_Post_id'] as int?,
      hashtag: _parseHashtag(json['hashtag'] ?? json['Hashtag']),
      location: json['location'] as Map<String, dynamic>?,
      locationAddress: _parseLocationAddress(json),
      allowUserToDownload: _parseAllowUserToDownload(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'Discription': description,
      'image': images,
      'emozi': emoji,
      'VideoUrl': videoUrls,
      'Coverimage': coverImage,
      'Status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (songs != null) 'Songs': songs,
      if (trackId != null) 'trackId': trackId,
      if (songImage != null) 'songImage': songImage,
      if (reelType != null) 'ReelType': reelType,
      if (postType != null) 'PostType': postType,
      if (audience != null) 'audience': audience,
      if (creator != null)
        'created_by': {
          '_id': creator!.id,
          'firstName': creator!.firstName,
          'lastName': creator!.lastName,
          'phoneNo': creator!.phoneNo,
          'user_id': creator!.userId,
          if (creator!.bio != null) 'Bio': creator!.bio,
          if (creator!.email != null) 'Email': creator!.email,
          if (creator!.userImage != null) 'user_image': creator!.userImage,
        },
      if (updatedBy != null) 'updated_by': updatedBy,
      if (likeCount != null) 'likeCount': likeCount,
      if (realPostId != null) 'Real_Post_id': realPostId,
      if (hashtag != null) 'hashtag': hashtag,
      'allowUserToDownload': allowUserToDownload,
    };
  }

  /// Get the display image (first image or cover image)
  String get displayImage {
    if (images.isNotEmpty) {
      return images.first;
    }
    return coverImage;
  }

  /// Check if this story has a video
  bool get hasVideo => videoUrls.isNotEmpty;

  /// Recorded audio / voice story.
  bool get isAudioStory => AudioPostUtils.isAudioPost(
    songImage: songImage,
    postType: postType,
    songs: songs,
    videoUrls: videoUrls,
    imageUrls: images,
  );

  /// URL to play voice audio for this story.
  String? get audioPlaybackUrl {
    final fromSongs = AudioPostUtils.resolveAudioPlaybackUrl(songs);
    if (fromSongs != null) return fromSongs;
    final type = postType?.trim().toLowerCase();
    if (type == 'audio' && videoUrls.isNotEmpty) return videoUrls.first;
    if (isAudioStory && videoUrls.isNotEmpty) return videoUrls.first;
    return null;
  }

  /// Whether this story has something to show in the viewer.
  bool get hasViewableMedia =>
      hasVideo ||
      displayImage.isNotEmpty ||
      (isAudioStory && audioPlaybackUrl != null);

  /// Drops empty segments and orphan image-only fragments from bad audio uploads.
  static List<StoryModel> filterForViewer(List<StoryModel> stories) {
    if (stories.isEmpty) return stories;

    final withMedia = stories.where((s) => s.hasViewableMedia).toList();
    final list = withMedia.isNotEmpty ? withMedia : stories;

    final audioWithPlayback = list
        .where((s) => s.isAudioStory && s.audioPlaybackUrl != null)
        .toList();
    if (audioWithPlayback.length != 1 || list.length <= 1) {
      return list;
    }

    final canonical = audioWithPlayback.first;
    final orphans = list
        .where(
          (s) =>
              s.id != canonical.id &&
              !s.isAudioStory &&
              !s.hasVideo &&
              (s.songs == null || s.songs!.trim().isEmpty),
        )
        .toList();
    if (orphans.length == list.length - 1) {
      return [canonical];
    }
    return list;
  }

  /// Get the first video URL if available
  String? get videoUrl => videoUrls.isNotEmpty ? videoUrls.first : null;

  /// Check if the story is owned by a specific user
  bool isOwnedBy(int userId) {
    return creator?.userId == userId;
  }
}

/// Story response model for API response
class StoryResponseModel {
  const StoryResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  final bool success;
  final String message;
  final List<StoryModel> data;

  factory StoryResponseModel.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List<dynamic>?;
    final stories =
        dataList
            ?.map((e) => StoryModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return StoryResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: stories,
    );
  }
}
