// import 'reel_model.dart';
//
// /// Response model for searchHomeData API
// /// GET: api/v2/Reel/searchHomeData?search=...
// class SearchHomeDataResponseModel {
//   const SearchHomeDataResponseModel({
//     required this.success,
//     required this.message,
//     required this.data,
//     required this.timestamp,
//   });
//
//   final bool success;
//   final String message;
//   final SearchHomeData data;
//   final DateTime timestamp;
//
//   factory SearchHomeDataResponseModel.fromJson(Map<String, dynamic> json) {
//     return SearchHomeDataResponseModel(
//       success: json['success'] as bool? ?? false,
//       message: json['message'] as String? ?? '',
//       data: json['data'] != null
//           ? SearchHomeData.fromJson(json['data'] as Map<String, dynamic>)
//           : const SearchHomeData(),
//       timestamp: json['timestamp'] != null
//           ? DateTime.parse(json['timestamp'] as String)
//           : DateTime.now(),
//     );
//   }
// }
//
// /// Inner data model containing videos, live, rooms, votes, challenges
// class SearchHomeData {
//   const SearchHomeData({
//     this.videos = const [],
//     this.live = const [],
//     this.rooms = const [],
//     this.votes = const [],
//     this.challenges = const [],
//     this.friends = const [], // ✅ ADD THIS
//
//   });
//
//   final List<ReelModel> videos;
//   final List<ReelModel> live;
//   final List<ReelModel> rooms;
//   final List<ReelModel> votes;
//   final List<ReelModel> challenges;
//   final List<FriendModel> friends; // ✅ ADD THIS
//
//
//   factory SearchHomeData.fromJson(Map<String, dynamic> json) {
//     return SearchHomeData(
//       videos: _parseReelList(json['videos']),
//       live: _parseReelList(json['live']),
//       rooms: _parseReelList(json['rooms']),
//       votes: _parseReelList(json['votes']),
//       challenges: _parseReelList(json['challenges']),
//       friends: _parseFriends(json['friends']), // ✅ ADD THIS
//
//     );
//
//   }
//
//   static List<ReelModel> _parseReelList(dynamic raw) {
//     if (raw == null || raw is! List<dynamic>) return [];
//     return raw
//         .whereType<Map<String, dynamic>>()
//         .map((e) => ReelModel.fromJson(e))
//         .toList();
//   }
//   static List<FriendModel> _parseFriends(dynamic raw) {
//     if (raw == null || raw is! List<dynamic>) return [];
//     return raw
//         .whereType<Map<String, dynamic>>()
//         .map((e) => FriendModel.fromJson(e))
//         .toList();
//   }
// }
//
// // class FriendModel {
// //   final String id;
// //   final String firstName;
// //   final String lastName;
// //   final String userImage;
// //   final String bio;
// //
// //   FriendModel({
// //     required this.id,
// //     required this.firstName,
// //     required this.lastName,
// //     required this.userImage,
// //     required this.bio,
// //   });
// //
// //   factory FriendModel.fromJson(Map<String, dynamic> json) {
// //     return FriendModel(
// //       id: json['_id'] ?? '',
// //       firstName: json['firstName'] ?? '',
// //       lastName: json['lastName'] ?? '',
// //       userImage: json['user_image'] ?? '',
// //       bio: json['Bio'] ?? '',
// //     );
// //   }
// // }
// class FriendModel {
//   final String id;          // _id (mongo)
//   final int userId;         // user_id (IMPORTANT)
//   final String firstName;
//   final String lastName;
//   final String userImage;
//   final String bio;
//
//   FriendModel({
//     required this.id,
//     required this.userId,
//     required this.firstName,
//     required this.lastName,
//     required this.userImage,
//     required this.bio,
//   });
//
//   factory FriendModel.fromJson(Map<String, dynamic> json) {
//     return FriendModel(
//       id: (json['_id'] ?? '').toString(),
//
//       /// 🔥 IMPORTANT FIX
//       userId: json['user_id'] is int
//           ? json['user_id']
//           : int.tryParse(json['user_id']?.toString() ?? '') ?? 0,
//
//       firstName: (json['firstName'] ?? '').toString(),
//       lastName: (json['lastName'] ?? '').toString(),
//
//       /// 🔥 SAFE IMAGE
//       userImage: (json['user_image'] ?? '').toString(),
//
//       /// 🔥 FIXED KEY (bio not Bio)
//       bio: (json['bio'] ?? json['Bio'] ?? '').toString(),
//     );
//   }
//
//   /// 🔥 HELPER (UI SAFE)
//   String get fullName {
//     final name = "$firstName $lastName".trim();
//     return name.isEmpty ? "Unknown User" : name;
//   }
//
//   bool get hasImage => userImage.isNotEmpty;
// }

import 'reel_model.dart';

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
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? SearchHomeData.fromJson(json['data'])
          : const SearchHomeData(),
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp']) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class SearchHomeData {
  const SearchHomeData({
    this.videos = const [],
    this.live = const [],
    this.rooms = const [],
    this.votes = const [],
    this.challenges = const [],
    this.friends = const [],
    this.users = const [],
    this.sounds = const [],
    this.hashtags = const [],
    this.selectedFilter = "all",
    this.availableFilters = const [],
  });

  final List<ReelModel> videos;
  final List<ReelModel> live;
  final List<ReelModel> rooms;
  final List<ReelModel> votes;
  final List<ReelModel> challenges;

  final List<FriendModel> friends;
  final List<FriendModel> users;

  final List<SoundModel> sounds;     // ✅ NEW
  final List<HashtagModel> hashtags; // ✅ NEW

  final String selectedFilter;
  final List<String> availableFilters;

  /// 🔥 USE THIS IN UI
  List<FriendModel> get allUsers => [...friends, ...users];

  factory SearchHomeData.fromJson(Map<String, dynamic> json) {
    return SearchHomeData(
      videos: _parseReelList(json['videos']),
      live: _parseReelList(json['live']),
      rooms: _parseReelList(json['rooms']),
      votes: _parseReelList(json['votes']),
      challenges: _parseReelList(json['challenges']),

      friends: _parseFriends(json['friends']),
      users: _parseFriends(json['users']),

      sounds: _parseSounds(json['sounds']),
      hashtags: _parseHashtags(json['hashtags']),

      selectedFilter: json['selectedFilter'] ?? "all",
      availableFilters: (json['availableFilters'] as List?)
          ?.map((e) => e.toString())
          .toList() ??
          [],
    );
  }

  static List<ReelModel> _parseReelList(dynamic raw) {
    if (raw == null || raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((e) => ReelModel.fromJson(e))
        .toList();
  }

  static List<FriendModel> _parseFriends(dynamic raw) {
    if (raw == null || raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((e) => FriendModel.fromJson(e))
        .toList();
  }

  static List<SoundModel> _parseSounds(dynamic raw) {
    if (raw == null || raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((e) => SoundModel.fromJson(e))
        .toList();
  }

  static List<HashtagModel> _parseHashtags(dynamic raw) {
    if (raw == null || raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map((e) => HashtagModel.fromJson(e))
        .toList();
  }
}

class FriendModel {
  final String id;
  final int userId;
  final String firstName;
  final String lastName;
  final String userImage;
  final String bio;

  final int followerCount;
  final int followingCount;

  FriendModel({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.userImage,
    required this.bio,
    required this.followerCount,
    required this.followingCount,
  });

  factory FriendModel.fromJson(Map<String, dynamic> json) {
    return FriendModel(
      id: (json['_id'] ?? '').toString(),

      userId: json['user_id'] is int
          ? json['user_id']
          : int.tryParse(json['user_id']?.toString() ?? '') ?? 0,

      firstName: (json['firstName'] ?? '').toString(),
      lastName: (json['lastName'] ?? '').toString(),

      userImage: (json['user_image'] ?? '').toString(),

      bio: (json['bio'] ??
          json['Bio'] ??
          json['about'] ??
          '')
          .toString(),

      followerCount: json['followerCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,
    );
  }

  String get fullName {
    final name = "$firstName $lastName".trim();
    return name.isEmpty ? "Unknown User" : name;
  }

  bool get hasImage => userImage.isNotEmpty;
}

class SoundModel {
  final String name;
  final String trackId;
  final String image;
  final int count;

  SoundModel({
    required this.name,
    required this.trackId,
    required this.image,
    required this.count,
  });

  factory SoundModel.fromJson(Map<String, dynamic> json) {
    return SoundModel(
      name: (json['name'] ?? '').toString(),
      trackId: (json['trackId'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
      count: json['count'] ?? 0,
    );
  }
}

// class HashtagModel {
//   final String name;
//
//   HashtagModel({required this.name});
//
//   factory HashtagModel.fromJson(Map<String, dynamic> json) {
//     return HashtagModel(
//       name: (json['name'] ?? '').toString(),
//     );
//   }
// }

class HashtagModel {
  final String hashtag;
  final int count;

  HashtagModel({
    required this.hashtag,
    required this.count,
  });

  factory HashtagModel.fromJson(Map<String, dynamic> json) {
    return HashtagModel(
      hashtag: (json['hashtag'] ?? '').toString(),
      count: int.tryParse(json['count'].toString()) ?? 0,
    );
  }
}