import '../../domain/entities/friend_request.dart';
import '../../../../features/user_profile/data/models/user_profile_model.dart';

/// Friend request model for JSON serialization
class FriendRequestModel extends FriendRequest {
  const FriendRequestModel({
    required super.id,
    required super.sender,
    required super.receiver,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
  });

  /// Create model from JSON
  factory FriendRequestModel.fromJson(Map<String, dynamic> json) {
    return FriendRequestModel(
      id: json['_id']?.toString() ?? '',
      sender: UserProfileModel.fromJson(json['sender'] as Map<String, dynamic>),
      receiver: UserProfileModel.fromJson(
        json['receiver'] as Map<String, dynamic>,
      ),
      status: json['status']?.toString() ?? 'pending',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  /// Convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'sender': (sender as UserProfileModel).toJson(),
      'receiver': (receiver as UserProfileModel).toJson(),
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

/// Friend request response model
class FriendRequestResponseModel {
  const FriendRequestResponseModel({
    required this.total,
    required this.msg,
  });

  final int total;
  final List<FriendRequestModel> msg;

  factory FriendRequestResponseModel.fromJson(Map<String, dynamic> json) {
    return FriendRequestResponseModel(
      total: json['total'] as int? ?? 0,
      msg: (json['msg'] as List<dynamic>?)
              ?.map(
                (item) => FriendRequestModel.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
    );
  }
}
