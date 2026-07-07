import '../models/friend_model.dart';
import '../models/friend_request_model.dart';

/// Friend request remote data source interface
abstract class FriendRequestRemoteDataSource {
  /// Get friend requests by authenticated user
  Future<FriendRequestResponseModel> getFriendRequestsByAuth();

  /// Send a friend request
  Future<void> sendFriendRequest(String receiverId);

  /// Accept a friend request
  Future<void> acceptFriendRequest(String id);

  /// Reject a friend request
  Future<void> rejectFriendRequest(String id);

  /// Get all friends of authenticated user
  Future<FriendsResponseModel> getAllFriends({String? search});

  /// Remove/unfollow a friend
  Future<void> removeFriend(String userId);

  /// Follow a user
  Future<Map<String, dynamic>> followUser(String userId);

  /// Unfollow a user
  Future<Map<String, dynamic>> unfollowUser(String userId);
}
