import 'dart:convert';

abstract class SearchResultItem {
  final String type;
  SearchResultItem(this.type);

  factory SearchResultItem.fromJson(Map<String, dynamic> json) {
    switch (json['type']) {
      case 'user':
        return UserResult.fromJson(json);
      case 'video':
        return VideoResult.fromJson(json);
      case 'sound':
        return SoundResult.fromJson(json);
      case 'hashtag':
        return HashtagResult.fromJson(json);
      default:
        // Default to Video if type is missing but typical video fields are present
        if (json.containsKey('Real_Post_id')) {
           return VideoResult.fromJson({...json, 'type': 'video'});
        }
        throw FormatException('Unknown search result type: ${json['type']}');
    }
  }
}

class UserResult extends SearchResultItem {
  final int userId;
  final String name;
  final String userImage;
  final String? personType;
  final int followerCount;

  UserResult({
    required this.userId,
    required this.name,
    required this.userImage,
    this.personType,
    required this.followerCount,
  }) : super('user');

  factory UserResult.fromJson(Map<String, dynamic> j) => UserResult(
        userId: j['user_id'] as int? ?? 0,
        name: j['name'] as String? ?? '',
        userImage: j['user_image'] as String? ?? '',
        personType: j['personType'] as String?,
        followerCount: j['followerCount'] as int? ?? 0,
      );
}

class VideoResult extends SearchResultItem {
  final int realPostId;
  final String title;
  final String caption;
  final String description;
  final String hashtag; // raw comma-separated string
  final String songs;
  final String songImage;
  final String coverImage;
  final List<String> videoUrl;
  final String reelType; // Post | Story | Live
  final int likeCount;
  final int commentCount;
  final int viewCount;
  final int createdBy;
  final DateTime createdAt;

  VideoResult({
    required this.realPostId,
    required this.title,
    required this.caption,
    required this.description,
    required this.hashtag,
    required this.songs,
    required this.songImage,
    required this.coverImage,
    required this.videoUrl,
    required this.reelType,
    required this.likeCount,
    required this.commentCount,
    required this.viewCount,
    required this.createdBy,
    required this.createdAt,
  }) : super('video');

  factory VideoResult.fromJson(Map<String, dynamic> j) => VideoResult(
        realPostId: j['Real_Post_id'] as int? ?? 0,
        title: j['title'] as String? ?? '',
        caption: j['caption'] as String? ?? '',
        description: j['Discription'] as String? ?? '',
        hashtag: j['hashtag'] as String? ?? '',
        songs: j['Songs'] as String? ?? '',
        songImage: j['SongImage'] as String? ?? '',
        coverImage: j['Coverimage'] as String? ?? '',
        videoUrl: _parseMediaList(j['VideoUrl']),
        reelType: j['ReelType'] as String? ?? 'Post',
        likeCount: j['likeCount'] as int? ?? 0,
        commentCount: j['commentCount'] as int? ?? 0,
        viewCount: j['viewCount'] as int? ?? 0,
        createdBy: j['created_by'] as int? ?? 0,
        createdAt: j['created_at'] != null 
            ? DateTime.tryParse(j['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );

  static List<String> _parseMediaList(dynamic raw) {
    if (raw == null) return const [];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    if (raw is String) {
      if (raw.startsWith('[') && raw.endsWith(']')) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is List) return decoded.map((e) => e.toString()).toList();
        } catch (_) {}
      }
      return [raw];
    }
    return const [];
  }
}

class SoundResult extends SearchResultItem {
  final String song;
  final String songImage;
  final int usageCount;

  SoundResult({
    required this.song,
    required this.songImage,
    required this.usageCount,
  }) : super('sound');

  factory SoundResult.fromJson(Map<String, dynamic> j) => SoundResult(
        song: j['song'] as String? ?? '',
        songImage: j['SongImage'] as String? ?? '',
        usageCount: j['usageCount'] as int? ?? 0,
      );
}

class HashtagResult extends SearchResultItem {
  final String hashtag;
  final int postCount;

  HashtagResult({
    required this.hashtag,
    required this.postCount,
  }) : super('hashtag');

  factory HashtagResult.fromJson(Map<String, dynamic> j) => HashtagResult(
        hashtag: j['hashtag'] as String? ?? '',
        postCount: j['postCount'] as int? ?? 0,
      );
}
