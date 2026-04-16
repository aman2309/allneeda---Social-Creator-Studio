import 'reel_model.dart';

/// Response model for searchHomeData API
/// GET: api/v2/Reel/searchHomeData?search=...
class SearchHomeDataResponseModel {
  const SearchHomeDataResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  final bool success;
  final String message;
  final SearchHomeData data;
  final DateTime timestamp;

  factory SearchHomeDataResponseModel.fromJson(Map<String, dynamic> json) {
    return SearchHomeDataResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: json['data'] != null
          ? SearchHomeData.fromJson(json['data'] as Map<String, dynamic>)
          : const SearchHomeData(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }
}

/// Inner data model containing videos, live, rooms, votes, challenges
class SearchHomeData {
  const SearchHomeData({
    this.videos = const [],
    this.live = const [],
    this.rooms = const [],
    this.votes = const [],
    this.challenges = const [],
    this.friends = const [], // ✅ ADD THIS

  });

  final List<ReelModel> videos;
  final List<ReelModel> live;
  final List<ReelModel> rooms;
  final List<ReelModel> votes;
  final List<ReelModel> challenges;
  final List<FriendModel> friends; // ✅ ADD THIS


  factory SearchHomeData.fromJson(Map<String, dynamic> json) {
    return SearchHomeData(
      videos: _parseReelList(json['videos']),
      live: _parseReelList(json['live']),
      rooms: _parseReelList(json['rooms']),
      votes: _parseReelList(json['votes']),
      challenges: _parseReelList(json['challenges']),
      friends: _parseFriends(json['friends']), // ✅ ADD THIS

    );

  }

  static List<ReelModel> _parseReelList(dynamic raw) {
    if (raw == null || raw is! List<dynamic>) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((e) => ReelModel.fromJson(e))
        .toList();
  }
  static List<FriendModel> _parseFriends(dynamic raw) {
    if (raw == null || raw is! List<dynamic>) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((e) => FriendModel.fromJson(e))
        .toList();
  }
}

class FriendModel {
  final String id;
  final String firstName;
  final String lastName;
  final String userImage;
  final String bio;

  FriendModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.userImage,
    required this.bio,
  });

  factory FriendModel.fromJson(Map<String, dynamic> json) {
    return FriendModel(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      userImage: json['user_image'] ?? '',
      bio: json['Bio'] ?? '',
    );
  }
}