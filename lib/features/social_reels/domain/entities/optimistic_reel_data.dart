import 'package:mr_amani_customer_app/features/social_reels/data/models/create_reel_request_model.dart';

/// Local post data used to build an optimistic feed item before the API responds.
class OptimisticReelData {
  const OptimisticReelData({
    required this.imagePaths,
    required this.videoPaths,
    required this.title,
    required this.caption,
    this.hashtags,
    this.businessTagNames = const [],
    this.senderName,
    this.senderLogo,
    this.senderBio,
    this.createdBy,
    this.selectedMusic,
    this.trackId,
    this.songImage,
    this.audioBg,
    this.audioPath,
    this.contentType,
    this.emotionTag,
    this.textPostContent,
    this.effectName,
    this.effectImagePath,
    this.isEffectApplied = false,
    this.voteEnabled = false,
    this.voteOptions,
    this.locationAddress,
    this.locationLat,
    this.locationLng,
    this.allowComments = true,
  });

  final List<String> imagePaths;
  final List<String> videoPaths;
  final String title;
  final String caption;
  final String? hashtags;
  final List<String> businessTagNames;
  final String? senderName;
  final String? senderLogo;
  final String? senderBio;
  final int? createdBy;
  final String? selectedMusic;
  final String? trackId;
  final String? songImage;
  final String? audioBg;
  final String? audioPath;
  final ContentType? contentType;
  final String? emotionTag;
  final String? textPostContent;
  final String? effectName;
  final String? effectImagePath;
  final bool isEffectApplied;
  final bool voteEnabled;
  final List<String>? voteOptions;
  final String? locationAddress;
  final double? locationLat;
  final double? locationLng;
  final bool allowComments;
}
