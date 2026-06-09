/// Request model for updating a social reel/post
class UpdateReelRequestModel {
  const UpdateReelRequestModel({
    this.title,
    this.description,
    this.image,
    this.emozi,
    this.videoUrl,
    this.coverImage,
    this.status,
    this.reelType,
    this.shoppingDealsItemId,
    this.tagged,
    this.songs,
    this.hashtag,
    this.caption,
  });

  final String? title;
  final String? description;
  final List<String>? image;
  final String? emozi;
  final List<String>? videoUrl;
  final String? coverImage;
  final bool? status;
  final String? reelType;
  final String? shoppingDealsItemId;
  final List<String>? tagged;
  final String? songs;
  final String? hashtag;
  final String? caption;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{};

    if (title != null) {
      json['title'] = title;
    }

    if (description != null) {
      // Backend field is spelled "Discription"
      json['Discription'] = description;
    }

    if (image != null) {
      json['image'] = image;
    }

    if (emozi != null) {
      json['emozi'] = emozi;
    }

    if (videoUrl != null) {
      json['VideoUrl'] = videoUrl;
    }

    if (coverImage != null) {
      json['Coverimage'] = coverImage;
    }

    if (status != null) {
      json['Status'] = status;
    }

    if (reelType != null) {
      json['ReelType'] = reelType;
    }

    if (shoppingDealsItemId != null && shoppingDealsItemId!.isNotEmpty) {
      json['shoppingDealsItem_id'] = shoppingDealsItemId;
    }

    // Always include tagged array (even if empty)
    json['tagged'] = tagged ?? <String>[];

    if (songs != null) {
      json['Songs'] = songs;
    } else {
      json['Songs'] = '';
    }

    if (hashtag != null) {
      json['hashtag'] = hashtag;
    } else {
      json['hashtag'] = '';
    }

    if (caption != null) {
      json['capiton'] = caption;
    } else {
      json['capiton'] = '';
    }

    return json;
  }
}

