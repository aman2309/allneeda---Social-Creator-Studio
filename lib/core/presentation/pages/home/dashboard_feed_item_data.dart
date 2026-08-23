part of 'dashboard_page.dart';

/// Format time ago string (e.g., "2h ago", "5m ago", "3d ago")
String _formatTimeAgo(DateTime date) {
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inMinutes < 1) {
    return 'Just now';
  } else if (difference.inMinutes < 60) {
    return '${difference.inMinutes}m ago';
  } else if (difference.inHours < 24) {
    return '${difference.inHours}h ago';
  } else if (difference.inDays == 1) {
    return 'Yesterday';
  } else if (difference.inDays < 7) {
    return '${difference.inDays}d ago';
  } else if (difference.inDays < 30) {
    final weeks = (difference.inDays / 7).floor();
    return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
  } else if (difference.inDays < 365) {
    final months = (difference.inDays / 30).floor();
    return months == 1 ? '1 month ago' : '$months months ago';
  } else {
    final years = (difference.inDays / 365).floor();
    return years == 1 ? '1 year ago' : '$years years ago';
  }
}

/// Derives total gift count from a reel: use TotalGifts if present, else roseCount + diamondCount.
int _totalGiftsFromReel(dynamic reel) {
  final total = reel.totalGifts;
  if (total != null && total > 0) return total;
  final rose = reel.roseCount ?? 0;
  final diamond = reel.diamondCount ?? 0;
  return rose + diamond;
}

/// Derives save count from a reel.
/// Prefer savedUser.length when available (from API).
int _savesFromReel(dynamic reel) {
  final savedUser = reel.savedUser;
  if (savedUser != null && savedUser.isNotEmpty) return savedUser.length;
  return reel.totalSaves ?? 0;
}

/// Maps a [Reel] entity to dashboard feed card data (dashboard + profile player).
DashboardFeedItemData mapReelToDashboardFeedItem(
  Reel reel, {
  int? currentUserId,
}) {
  final isAudioReel = AudioPostUtils.isAudioPost(
    songImage: reel.songImage,
    postType: reel.postType,
    songs: reel.songs,
    videoUrls: reel.videoUrl,
    imageUrls: reel.image,
  );
  // Audio posts: only text-overlay images — never duplicate cover/preview video as a slide.
  final List<String> imageUrls;
  if (isAudioReel) {
    imageUrls = reel.image.isNotEmpty
        ? List<String>.from(reel.image)
        : (reel.coverImage.isNotEmpty ? [reel.coverImage] : <String>[]);
  } else {
    imageUrls = reel.image.isNotEmpty
        ? List<String>.from(reel.image)
        : (reel.videoUrl.isNotEmpty
              ? <String>[]
              : (reel.coverImage.isNotEmpty ? [reel.coverImage] : <String>[]));
  }
  final audioUrl = isAudioReel
      ? (AudioPostUtils.resolveAudioPlaybackUrl(reel.songs) ??
            (reel.videoUrl.isNotEmpty ? reel.videoUrl.first : null))
      : null;

  final creatorName = reel.senderName?.isNotEmpty == true
      ? reel.senderName!
      : (reel.title.isNotEmpty ? reel.title : 'dashboardCreatorAllneeda');

  final creatorAvatar = reel.senderLogo ?? '';

  final creatorSubtitle = reel.senderBio?.isNotEmpty == true
      ? reel.senderBio!
      : 'dashboardCreatorSubtitle';

  final savedByMe =
      currentUserId != null &&
      (reel.savedUser?.contains(currentUserId) ?? false);

  return DashboardFeedItemData(
    imageAssets: imageUrls,
    videoPosterUrl: reel.coverImage.isNotEmpty ? reel.coverImage : null,
    creatorAvatar: creatorAvatar,
    creatorNameKey: creatorName,
    creatorSubtitleKey: creatorSubtitle,
    overlayWordKey: 'dashboardOverlayAllneeda',
    titleKey: reel.title,
    captionKey: reel.caption ?? reel.description,
    hashtagKey: reel.hashtag ?? '',
    businessTagNames: BusinessTagLookup.instance.namesForTags(
      reel.businessTags,
    ),
    productLabelKey: reel.isProductToBuy == true
        ? 'dashboardProductPremium'
        : 'dashboardProductPremium',
    songLabelKey: reel.songs ?? '',
    likes: reel.totalLike ?? 0,
    shares: reel.totalShare ?? 0,
    comments: reel.totalComment ?? 0,
    gifts: _totalGiftsFromReel(reel),
    saves: _savesFromReel(reel),
    remix: reel.totalRemix ?? 0,
    reelId: reel.realPostId,
    videoUrl: isAudioReel
        ? null
        : (reel.videoUrl.isNotEmpty ? reel.videoUrl : null),
    audioUrl: audioUrl,
    creatorId: reel.createdBy?.toString(),
    qrCode: reel.qrCode,
    trackId: reel.trackId,
    songImage: reel.songImage,
    createdAt: reel.createdAt,
    reShare: reel.reShare ?? 0,
    realPostId: reel.realPostId ?? 0,
    roseCount: reel.roseCount ?? 0,
    diamondCount: reel.diamondCount ?? 0,
    isLiked: reel.likedByMe,
    realPostLikeId: reel.realPostLikeId,
    voteEnabled: reel.voteEnabled,
    voteOptions: reel.voteOptions,
    voteExpiry: reel.voteExpiry,
    voteCount: reel.voteCount ?? 0,
    votedByMe: reel.votedByMe ?? false,
    totalVote: reel.totalVote ?? reel.voteCount ?? 0,
    myVote: reel.myVote,
    voteSummary: reel.voteSummary,
    contentType: reel.contentType,
    postType: reel.postType,
    emotionTag: reel.emotionTag,
    textPostContent: reel.textPostContent,
    emotionEmoji: reel.contentType == 'Emotions' ? reel.emoji : null,
    effectName: reel.effectName,
    isEffectApplied: reel.isEffectApplied,
    isFollowedByMe: reel.isFollowedByMe,
    savedByMe: savedByMe,
    locationAddress: reel.locationAddress,
    locationLat: _latFromLocation(reel.location),
    locationLng: _lngFromLocation(reel.location),
    allowComments: ReelAllowCommentsLookup.instance.commentsEnabled(reel),
    audienceControl: reel.audienceControl,
    alternativeText: reel.alternativeText,
    aiGeneratedContent: reel.aiGeneratedContent ?? false,
    isPendingUpload: SocialReelProvider.isOptimisticReelId(reel.id),

    challengeType: reel.challengeType,
    question: reel.question,
    duration: reel.duration,
    expiresAt: reel.expiresAt,

    averageRating: reel.averageRating,
    totalRatings: reel.totalRatings,
    myStarRating: reel.myStarRating,

    allowMultipleAnswers: reel.allowMultipleAnswers,
    options: reel.options,
    vsItem1: reel.vsItem1,
    vsItem2: reel.vsItem2,
    reward: reel.rewardTitle,
    usage: reel.rewardUsage,
    rules: reel.rules,
    currentParticipants: reel.participantCount,

    maxParticipants: reel.maxParticipants,

    isAudioPost: isAudioReel,
    creatorMongoId: reel.creatorMongoId,
  );
}

/// Extract latitude from location GeoJSON. Format: { "coordinates": [lng, lat] }
double? _latFromLocation(Map<String, dynamic>? loc) {
  if (loc == null) return null;
  final coords = loc['coordinates'] as List?;
  if (coords == null || coords.length < 2) return null;
  final lat = coords[1];
  if (lat is num) return lat.toDouble();
  return null;
}

/// Extract longitude from location GeoJSON. Format: { "coordinates": [lng, lat] }
double? _lngFromLocation(Map<String, dynamic>? loc) {
  if (loc == null) return null;
  final coords = loc['coordinates'] as List?;
  if (coords == null || coords.isEmpty) return null;
  final lng = coords[0];
  if (lng is num) return lng.toDouble();
  return null;
}

bool _isNetworkMediaUrl(String url) =>
    url.startsWith('http://') || url.startsWith('https://');

bool _isLocalMediaPath(String path) {
  if (path.isEmpty || _isNetworkMediaUrl(path)) return false;
  if (path.startsWith('file://')) return true;
  if (path.startsWith('assets/')) return false;
  return path.startsWith('/');
}

String _resolveLocalMediaPath(String path) =>
    path.startsWith('file://') ? Uri.parse(path).path : path;

VideoPlayerController _createFeedVideoController(
  String videoUrl, {
  required bool mixWithOthers,
}) {
  if (_isLocalMediaPath(videoUrl)) {
    return VideoPlayerController.file(
      File(_resolveLocalMediaPath(videoUrl)),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: mixWithOthers),
    );
  }
  return VideoPlayerController.networkUrl(
    Uri.parse(_fixMediaUrl(videoUrl)),
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: mixWithOthers),
  );
}

class DashboardFeedItemData {
  const DashboardFeedItemData({
    required this.imageAssets,
    this.videoPosterUrl,
    required this.creatorAvatar,
    required this.creatorNameKey,
    required this.creatorSubtitleKey,
    required this.overlayWordKey,
    this.titleKey = '',
    required this.captionKey,
    this.hashtagKey = '',
    this.businessTagNames = const [],
    required this.productLabelKey,
    required this.songLabelKey,
    required this.likes,
    required this.shares,
    required this.comments,
    required this.gifts,
    required this.saves,
    this.remix = 0,
    this.reelId,
    this.videoUrl,
    this.audioUrl,
    this.creatorId,
    this.qrCode,
    this.trackId,
    this.songImage,
    this.createdAt,
    this.reShare,
    this.realPostId,
    this.roseCount,
    this.diamondCount,
    this.isLiked,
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
    this.postType,
    this.emotionTag,
    this.emotionEmoji,
    this.effectName,
    this.isEffectApplied,
    this.isFollowedByMe,
    this.savedByMe = false,
    this.textPostContent,
    this.locationAddress,
    this.locationLat,
    this.locationLng,
    this.allowComments = true,
    this.audienceControl,
    this.alternativeText,
    this.aiGeneratedContent = false,
    this.isPendingUpload = false,
    this.isAudioPost = false,
    this.challengeType,
    this.question,
    this.duration,
    this.expiresAt,
    this.averageRating,
    this.totalRatings,
    this.myStarRating,
    this.allowMultipleAnswers,
    this.options,
    this.vsItem1,
    this.vsItem2,

    this.reward,
    this.usage,
    this.rules,
    this.maxParticipants,
    this.currentParticipants,
    this.creatorMongoId,
  });

  final List<String> imageAssets;
  final String? videoPosterUrl;
  final bool isPendingUpload;
  final bool isAudioPost;

  final String? challengeType;

  final String? question;

  final String? duration;

  final String? expiresAt;

  final int? averageRating;
  final int? totalRatings;
  final int? myStarRating;

  final bool? allowMultipleAnswers;

  final List<ReelVoteOption>? options;

  final ReelVsItem? vsItem1;

  final ReelVsItem? vsItem2;

  final String? reward;
  final String? usage;

  final String? rules;

  final int? maxParticipants;

  final int? currentParticipants;

  final String? creatorMongoId;

  /// Get the first/primary image asset for backwards compatibility
  String get imageAsset {
    if (imageAssets.isNotEmpty) return imageAssets.first;
    return videoPosterUrl ?? '';
  }

  /// Check if this post has multiple images
  bool get hasMultipleImages => imageAssets.length > 1;
  final String creatorAvatar;
  final String creatorNameKey;
  final int? reelId;
  final String? creatorId;
  final String? qrCode; // ✅ ADD
  final String creatorSubtitleKey;
  final String overlayWordKey;
  final String titleKey;
  final String captionKey;
  final String hashtagKey;
  final List<String> businessTagNames;
  final String productLabelKey;
  final String songLabelKey;
  final int likes;
  final int shares;
  final int comments;
  final int gifts;
  final int saves;
  final int remix;
  final List<String>? videoUrl;
  final String? audioUrl;
  final String? trackId;
  final String? songImage;
  final DateTime? createdAt;
  final int? realPostId;
  final int? reShare;
  final int? roseCount;
  final int? diamondCount;
  final bool? isLiked;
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
  final String? postType;

  /// True if this post has voting enabled.
  bool get isVote =>
      voteEnabled == true || contentType?.toLowerCase() == 'vote';

  /// True if this post is an emotion post (contentType or has emotionTag).
  bool get isEmotion =>
      contentType?.toLowerCase() == 'emotions' ||
      (emotionTag != null && emotionTag!.isNotEmpty);

  final String? emotionTag;

  /// Stored emoji for emotion posts (from reel.emoji when contentType is Emotions).
  final String? emotionEmoji;
  final String? effectName;

  /// Whether a visual effect/template is applied to this reel.
  final bool? isEffectApplied;

  /// Whether the current user follows the creator of this reel.
  final bool? isFollowedByMe;

  /// JSON string for text posts: array of { text, textColor, backgroundColor, alignment, fontSize, hasBackground }
  final String? textPostContent;

  /// True if this is a text-only post (contentType is text).
  bool get isTextPost =>
      contentType?.toLowerCase() == 'text' ||
      (textPostContent != null && textPostContent!.isNotEmpty);

  /// True if current user has saved this reel (from savedUser.contains).
  final bool savedByMe;

  /// Location display name (e.g. "Central Park")
  final String? locationAddress;

  /// Latitude for opening Google Maps
  final double? locationLat;

  /// Longitude for opening Google Maps
  final double? locationLng;

  /// Whether comments are allowed. Old reels: true.
  final bool allowComments;

  /// audienceControl: "public" | "18_plus". Old reels: null.
  final String? audienceControl;

  /// Alternative text for accessibility.
  final String? alternativeText;

  /// Whether content is AI-generated.
  final bool aiGeneratedContent;

  /// Whether this post has location (coordinates + place name). Excludes 0,0.
  bool get hasLocation =>
      locationLat != null &&
      locationLng != null &&
      (locationLat != 0 || locationLng != 0) &&
      locationAddress != null &&
      locationAddress!.trim().isNotEmpty;

  /// Video-only post — excludes image posts even if they carry a videoUrl.
  bool get isVideo {
    if (isAudioPost) return false;
    final type = postType?.trim().toLowerCase();
    if (type == 'image' || type == 'audio') return false;
    if (type == 'video') {
      return videoUrl != null && videoUrl!.isNotEmpty;
    }
    return videoUrl != null && videoUrl!.isNotEmpty && imageAssets.isEmpty;
  }

  /// Photo/image-only post (no video) — show full image without cropping in feed.
  bool get isImagePost {
    if (isAudioPost || isTextPost || isVideo) return false;
    final type = postType?.trim().toLowerCase();
    if (type == 'image') return imageAssets.isNotEmpty;
    return imageAssets.isNotEmpty && (videoUrl == null || videoUrl!.isEmpty);
  }

  /// Get all media items (images + videos combined)
  List<_MediaItem> get mediaItems {
    final List<_MediaItem> items = [];

    // Add all images
    for (final imageUrl in imageAssets) {
      items.add(_MediaItem(url: imageUrl, isVideo: false));
    }

    // Audio posts use [audioUrl] for playback — not carousel video slides.
    if (!isAudioPost && videoUrl != null) {
      for (final videoUrlItem in videoUrl!) {
        items.add(_MediaItem(url: videoUrlItem, isVideo: true));
      }
    }

    return items;
  }

  /// Check if this post has multiple media items (images + videos)
  bool get hasMultipleMedia => mediaItems.length > 1;

  /// Check if this post has any video
  bool get hasVideo => videoUrl != null && videoUrl!.isNotEmpty;
}

class _StoryData {
  const _StoryData({
    this.assetPath,
    this.imageUrl,
    this.isOwner = false,
    this.isAddStory = false,
    this.hasStories = false,
    this.storyModel,
    this.userStories,
    this.creatorName,
    this.creatorImage,
  });

  final String? assetPath;
  final String? imageUrl;
  final bool isOwner;
  final bool isAddStory;
  final bool hasStories;
  final StoryModel? storyModel;
  final List<StoryModel>? userStories;
  final String? creatorName;
  final String? creatorImage;

  /// Get the display image (prefers imageUrl, falls back to assetPath)
  String get displayImage => imageUrl ?? assetPath ?? '';

  String displayLabel(BuildContext context) {
    if (isOwner) {
      return AppLocalizations.of(context)?.translate('dashboardStoryMe') ??
          'Me';
    }

    final name = creatorName?.trim();
    return name == null || name.isEmpty ? 'Unknown' : name;
  }
}
