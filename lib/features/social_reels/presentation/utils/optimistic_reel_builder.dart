import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/create_reel_request_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/optimistic_reel_data.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel_business_tag.dart';

/// Builds a [ReelModel] for immediate display on the home feed.
class OptimisticReelBuilder {
  static ReelModel build({
    required String pendingId,
    required OptimisticReelData data,
  }) {
    final now = DateTime.now();
    final trimmedCaption = data.caption.trim();
    final hashtags = data.hashtags?.trim() ?? '';
    final description = [
      trimmedCaption,
      hashtags,
    ].where((e) => e.isNotEmpty).join('\n');

    final hasEmotionTag = data.contentType == ContentType.emotions &&
        data.emotionTag != null &&
        data.emotionTag!.isNotEmpty;
    final emoji = hasEmotionTag
        ? (emotionTagToEmoji[data.emotionTag!] ?? '😊')
        : '😊';

    var postTitle = data.title.trim();
    if (postTitle.isEmpty) {
      postTitle = trimmedCaption.isNotEmpty
          ? trimmedCaption
          : (hasEmotionTag
              ? 'Feeling ${data.emotionTag![0].toUpperCase()}${data.emotionTag!.substring(1)}'
              : 'New post');
    }

    final isAudioPost =
        data.audioPath != null && data.audioPath!.trim().isNotEmpty;

    // FFmpeg preview video is for create-post UI only — not shown on the feed.
    final localImages = List<String>.from(data.imagePaths);
    final localVideos = isAudioPost
        ? <String>[]
        : List<String>.from(data.videoPaths);
    final cover = localImages.isNotEmpty
        ? localImages.first
        : (localVideos.isNotEmpty ? localVideos.first : '');

    String? postType;
    if (isAudioPost) {
      postType = 'audio';
    } else if (localVideos.isNotEmpty) {
      postType = 'video';
    } else if (localImages.isNotEmpty) {
      postType = 'image';
    }

    Map<String, dynamic>? location;
    if (data.locationLat != null && data.locationLng != null) {
      location = {
        'type': 'Point',
        'coordinates': [data.locationLng!, data.locationLat!],
        if (data.locationAddress != null && data.locationAddress!.isNotEmpty)
          'address': data.locationAddress,
      };
    }

    return ReelModel(
      id: pendingId,
      title: postTitle,
      description: description,
      image: localImages,
      emoji: emoji,
      videoUrl: localVideos,
      coverImage: cover,
      status: true,
      createdAt: now,
      updatedAt: now,
      reelType: 'Post',
      songs: isAudioPost && data.audioPath != null && data.audioPath!.isNotEmpty
          ? data.audioPath
          : data.selectedMusic,
      trackId: data.trackId,
      songImage: isAudioPost ? data.audioBg : data.songImage,
      caption: trimmedCaption.isNotEmpty ? trimmedCaption : null,
      hashtag: hashtags.isNotEmpty ? hashtags : null,
      businessTags: data.businessTagNames
          .map(
            (name) => ReelBusinessTag(id: 0, name: name),
          )
          .toList(),
      createdBy: data.createdBy,
      senderName: data.senderName,
      senderLogo: data.senderLogo,
      senderBio: data.senderBio,
      contentType: data.contentType?.value,
      emotionTag: data.emotionTag,
      effectName: data.effectName,
      effectImage: data.effectImagePath,
      isEffectApplied: data.isEffectApplied,
      textPostContent: data.textPostContent,
      location: location,
      locationAddress: data.locationAddress,
      postType: postType,
      voteEnabled: data.voteEnabled,
      voteOptions: data.voteOptions,
      totalLike: 0,
      totalComment: 0,
      totalShare: 0,
      totalRemix: 0,
      likedByMe: false,
      allowComments: data.allowComments,
    );
  }
}
