/// Request model for creating a reshare reel/post
class CreateReShareReelRequestModel {
  const CreateReShareReelRequestModel({
    this.sharePostId,
    required this.title,
    required this.description,
    required this.image,
    required this.emoji,
    required this.videoUrl,
    required this.coverImage,
    required this.status,
    this.reelType,
    this.shoppingDealsItemId,
    this.trackId,
    this.tagged,
    this.songs,
    this.hashtag,
    this.caption,
  });

  final String? sharePostId;
  final String title;
  final String description;
  final List<String> image;
  final String emoji;
  final List<String> videoUrl;
  final String coverImage;
  final bool status;
  final String? reelType;
  final String? shoppingDealsItemId;
  final String? trackId;
  final List<String>? tagged;
  final String? songs;
  final String? hashtag;
  final String? caption;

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

    // Only include sharePostId if it has a valid value
    if (sharePostId != null && sharePostId!.isNotEmpty) {
      json['sharePostId'] = sharePostId;
    } else {
      json['sharePostId'] = '';
    }

    // Only include shoppingDealsItem_id if it has a valid value
    // Don't include it at all if null or empty to avoid ObjectId casting errors
    if (shoppingDealsItemId != null && shoppingDealsItemId!.isNotEmpty) {
      json['shoppingDealsItem_id'] = shoppingDealsItemId;
    }

    if (reelType != null) {
      json['ReelType'] = reelType;
    }

    // Only include Songs if it has a value
    if (songs != null && songs!.isNotEmpty) {
      json['Songs'] = songs;
    } else {
      json['Songs'] = '';
    }

    // Only include trackId if it has a value
    if (trackId != null && trackId!.isNotEmpty) {
      json['trackId'] = trackId;
    } else {
      json['trackId'] = '';
    }

    // Only include capiton if it has a value - note: API spells it "capiton"
    if (caption != null && caption!.isNotEmpty) {
      json['capiton'] = caption;
    } else {
      json['capiton'] = '';
    }

    // Only include hashtag if it has a value
    if (hashtag != null && hashtag!.isNotEmpty) {
      json['hashtag'] = hashtag;
    } else {
      json['hashtag'] = '';
    }

    return json;
  }
}
