import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';

/// Data model for social post feed items
class SocialPostData {
  const SocialPostData({
    required this.imageAssets,
    required this.creatorAvatar,
    required this.creatorNameKey,
    required this.creatorSubtitleKey,
    required this.overlayWordKey,
    required this.captionKey,
    required this.productLabelKey,
    required this.challengeLabelKey,
    required this.songLabelKey,
    required this.likes,
    required this.shares,
    required this.comments,
    required this.gifts,
    required this.saves,
    this.remix = 0,
    this.reelId,
    this.videoUrl,
    this.creatorId,
    this.trackId,
    this.songImage,
    this.createdAt,
    this.reShare,
    this.roseCount,
    this.diamondCount,
  });

  final List<String> imageAssets;

  /// Get the first/primary image asset for backwards compatibility
  String get imageAsset => imageAssets.isNotEmpty ? imageAssets.first : '';

  /// Check if this post has multiple images
  bool get hasMultipleImages => imageAssets.length > 1;
  final String creatorAvatar;
  final String creatorNameKey;
  final int? reelId;
  final String? creatorId;
  final String creatorSubtitleKey;
  final String overlayWordKey;
  final String captionKey;
  final String productLabelKey;
  final String challengeLabelKey;
  final String songLabelKey;
  final int likes;
  final int shares;
  final int comments;
  final int gifts;
  final int saves;
  final int remix;
  final List<String>? videoUrl;
  final String? trackId;
  final String? songImage;
  final DateTime? createdAt;
  final int? reShare;
  final int? roseCount;
  final int? diamondCount;

  /// Check if this is a video-only post (no images, only videos)
  bool get isVideo =>
      videoUrl != null && videoUrl!.isNotEmpty && imageAssets.isEmpty;

  /// Get all media items (images + videos combined)
  List<SocialPostMediaItem> get mediaItems {
    final List<SocialPostMediaItem> items = [];

    // Add all images
    for (final imageUrl in imageAssets) {
      items.add(SocialPostMediaItem(url: imageUrl, isVideo: false));
    }

    // Add all videos
    if (videoUrl != null) {
      for (final videoUrlItem in videoUrl!) {
        items.add(SocialPostMediaItem(url: videoUrlItem, isVideo: true));
      }
    }

    return items;
  }

  /// Check if this post has multiple media items (images + videos)
  bool get hasMultipleMedia => mediaItems.length > 1;

  /// Check if this post has any video
  bool get hasVideo => videoUrl != null && videoUrl!.isNotEmpty;
}

/// Helper class for media items
class SocialPostMediaItem {
  SocialPostMediaItem({
    required this.url,
    required this.isVideo,
  });

  final String url;
  final bool isVideo;
}

/// Extension to convert Reel entity to SocialPostData
extension ReelToSocialPostData on Reel {
  SocialPostData toSocialPostData() {
    // Collect all images from reel
    // If video exists, don't use coverImage - only show the video
    final List<String> imageUrls = image.isNotEmpty
        ? List<String>.from(image)
        : (videoUrl.isNotEmpty
              ? <String>[] // Don't use coverImage when video exists
              : (coverImage.isNotEmpty ? [coverImage] : <String>[]));

    // Use sender name from API, fallback to title
    final creatorName = senderName?.isNotEmpty == true
        ? senderName!
        : (title.isNotEmpty ? title : 'dashboardCreatorAllneeda');

    // Use sender logo from API
    final creatorAvatar = senderLogo ?? '';

    // Use sender bio from API, fallback to default
    final creatorSubtitle = senderBio?.isNotEmpty == true
        ? senderBio!
        : 'dashboardCreatorSubtitle';

    // Use challenge name from API if available
    final challengeLabel = challenName?.isNotEmpty == true
        ? challenName!
        : 'dashboardChallengeNotification';

    return SocialPostData(
      imageAssets: imageUrls,
      creatorAvatar: creatorAvatar,
      creatorNameKey: creatorName,
      creatorSubtitleKey: creatorSubtitle,
      overlayWordKey: 'dashboardOverlayAllneeda',
      captionKey: caption ?? description,
      productLabelKey: isProductToBuy == true
          ? 'dashboardProductPremium'
          : 'dashboardProductPremium',
      challengeLabelKey: challengeLabel,
      songLabelKey: songs ?? 'dashboardSongFavoriteGirl',
      likes: totalLike ?? 0,
      shares: totalShare ?? 0,
      comments: totalComment ?? 0,
      gifts: totalGifts ?? 0,
      saves: 0, // API doesn't provide saves count
      remix: totalRemix ?? 0,
      reelId: realPostId,
      videoUrl: videoUrl.isNotEmpty ? videoUrl : null,
      creatorId: createdBy?.toString(),
      trackId: trackId,
      songImage: songImage,
      createdAt: createdAt,
      reShare: reShare ?? 0,
      roseCount: roseCount ?? 0,
      diamondCount: diamondCount ?? 0,
    );
  }
}
