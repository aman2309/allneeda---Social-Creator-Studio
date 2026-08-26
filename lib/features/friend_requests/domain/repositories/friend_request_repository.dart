import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/friend_model.dart';
import '../entities/friend_request.dart';

/// Friend request repository interface
abstract class FriendRequestRepository {
  /// Get friend requests by authenticated user
  Future<Either<Failure, List<FriendRequest>>> getFriendRequestsByAuth();

  /// Send a friend request
  Future<Either<Failure, Unit>> sendFriendRequest(String receiverId);

  /// Accept a friend request
  Future<Either<Failure, Unit>> acceptFriendRequest(String id);

  /// Reject a friend request
  Future<Either<Failure, Unit>> rejectFriendRequest(String id);

  /// Get all friends of authenticated user
  Future<Either<Failure, List<Friend>>> getAllFriends({String? search});

  /// Remove/unfollow a friend
  Future<Either<Failure, Unit>> removeFriend(String userId);

  /// Follow a user
  Future<Either<Failure, Map<String, dynamic>>> followUser(String userId);

  /// Unfollow a user
  Future<Either<Failure, Map<String, dynamic>>> unfollowUser(String userId);
}
