import 'package:equatable/equatable.dart';

/// Domain entity representing a reel draft
class ReelDraft extends Equatable {
  const ReelDraft({
    this.id,
    this.reelDraftPostId,
    required this.title,
    required this.description,
    required this.image,
    required this.emoji,
    required this.videoUrl,
    required this.coverImage,
    required this.status,
    required this.reelType,
    this.trackId,
    this.tagged,
    this.songs,
    this.hashtag,
    this.caption,
    this.effectImage,
    this.effectName,
    this.isEffectApplied = false,
  });

  final String? id;
  final int? reelDraftPostId;
  final String title;
  final String description;
  final List<String> image;
  final String emoji;
  final List<String> videoUrl;
  final String coverImage;
  final bool status;
  final String reelType;
  final String? trackId;
  final List<String>? tagged;
  final String? songs;
  final String? hashtag;
  final String? caption;
  final String? effectImage;
  final String? effectName;
  final bool isEffectApplied;

  @override
  List<Object?> get props => [
        id,
        reelDraftPostId,
        title,
        description,
        image,
        emoji,
        videoUrl,
        coverImage,
        status,
        reelType,
        trackId,
        tagged,
        songs,
        hashtag,
        caption,
        effectImage,
        effectName,
        isEffectApplied,
      ];
}
