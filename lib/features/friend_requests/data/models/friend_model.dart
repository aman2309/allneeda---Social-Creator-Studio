/// Friend model for getAllFriends API response
class Friend {
  const Friend({
    required this.id,
    required this.userMongoId,
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.userId,
    this.email,
    this.userImage,
    this.currentLocation,
    this.bio,
    this.diamondCount,
    this.roseCount,
    this.followerCount,
    this.followingCount,
  });

  factory Friend.fromJson(Map<String, dynamic> json) {
    // Safe cast: API may return user/created_by as int (user_id) instead of map
    final userObj = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : null;
    final createdByObj = json['created_by'] is Map<String, dynamic>
        ? json['created_by'] as Map<String, dynamic>
        : null;
    final userMongoId = (userObj?['_id'] ?? createdByObj?['_id'] ?? json['_id'])
        ?.toString()
        .trim();
    final userId =
        _parseInt(json['user_id']) ??
        _parseInt(userObj?['user_id']) ??
        _parseInt(createdByObj?['user_id']) ??
        _parseInt(userObj?['userId']) ??
        _parseInt(createdByObj?['userId']) ??
        0;
    return Friend(
      id: json['_id']?.toString() ?? '',
      userMongoId: userMongoId ?? json['_id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      phoneNo: json['phoneNo']?.toString() ?? '',
      userId: userId,
      email: json['Email']?.toString(),
      userImage: json['user_image']?.toString(),
      currentLocation: json['currentLocation'] is Map<String, dynamic>
          ? LocationData.fromJson(
              json['currentLocation'] as Map<String, dynamic>,
            )
          : null,
      bio: json['Bio']?.toString(),
      diamondCount: _parseInt(json['diamondCount']),
      roseCount: _parseInt(json['roseCount']),
      followerCount: _parseInt(json['followerCount']),
      followingCount: _parseInt(json['followingCount']),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  final String id;

  /// User's MongoDB _id for API calls (addUser, etc). From user._id, created_by._id, or _id.
  final String userMongoId;
  final String firstName;
  final String lastName;
  final String phoneNo;
  final int userId;
  final String? email;
  final String? userImage;
  final LocationData? currentLocation;
  final String? bio;
  final int? diamondCount;
  final int? roseCount;
  final int? followerCount;
  final int? followingCount;

  String get fullName => '$firstName $lastName'.trim();
}

class LocationData {
  const LocationData({required this.type, required this.coordinates});

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      type: json['type'] as String? ?? '',
      coordinates:
          (json['coordinates'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          [],
    );
  }

  final String type;
  final List<double> coordinates;

  double get longitude => coordinates.isNotEmpty ? coordinates[0] : 0.0;
  double get latitude => coordinates.length > 1 ? coordinates[1] : 0.0;

  bool get isValid =>
      coordinates.length >= 2 &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;
}

/// Response model for getAllFriends API
class FriendsResponseModel {
  const FriendsResponseModel({
    required this.success,
    required this.friends,
    this.message,
  });

  factory FriendsResponseModel.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List<dynamic>? ?? [];
    final friends = <Friend>[];
    for (final e in dataList) {
      if (e is Map<String, dynamic>) {
        try {
          friends.add(Friend.fromJson(e));
        } catch (_) {
          // Skip malformed items
        }
      }
    }
    return FriendsResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      friends: friends,
    );
  }

  final bool success;
  final String? message;
  final List<Friend> friends;
}
