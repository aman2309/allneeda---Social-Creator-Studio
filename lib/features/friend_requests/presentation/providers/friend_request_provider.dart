import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/friend_model.dart';
import '../../domain/entities/friend_request.dart';
import '../../domain/usecases/get_all_friends.dart';
import '../../domain/usecases/get_friend_requests_by_auth.dart';
import '../../domain/usecases/send_friend_request.dart';
import '../../domain/usecases/accept_friend_request.dart';
import '../../domain/usecases/reject_friend_request.dart';
import '../../domain/usecases/remove_friend.dart';
import '../../domain/usecases/follow_user.dart';
import '../../domain/usecases/unfollow_user.dart';

/// Provider for friend request operations
class FriendRequestProvider extends ChangeNotifier {
  FriendRequestProvider(
    this._getFriendRequestsByAuth,
    this._sendFriendRequest,
    this._acceptFriendRequest,
    this._rejectFriendRequest,
    this._removeFriend,
    this._getAllFriends,
    this._followUser,
    this._unfollowUser,
  );

  final GetFriendRequestsByAuth _getFriendRequestsByAuth;
  final SendFriendRequest _sendFriendRequest;
  final AcceptFriendRequest _acceptFriendRequest;
  final RejectFriendRequest _rejectFriendRequest;
  final RemoveFriend _removeFriend;
  final GetAllFriends _getAllFriends;
  final FollowUser _followUser;
  final UnfollowUser _unfollowUser;

  bool _isLoading = false;
  bool _isLoadingFriends = false;
  Failure? _error;
  List<FriendRequest> _friendRequests = [];
  List<Friend> _friends = [];

  bool get isLoading => _isLoading;
  bool get isLoadingFriends => _isLoadingFriends;
  Failure? get error => _error;
  List<FriendRequest> get friendRequests => _friendRequests;
  List<Friend> get friends => _friends;
  bool get isFriendRequestAlreadySent =>
      _isFriendRequestAlreadySentMessage(_error?.message);
  String get sendRequestFailureMessage {
    final message = _error?.message?.trim();
    return message != null && message.isNotEmpty
        ? message
        : 'Failed to send friend request';
  }

  static bool _isFriendRequestAlreadySentMessage(String? message) {
    final msg = message?.trim().toLowerCase() ?? '';
    return msg == 'friend request already sent' ||
        msg == 'you are already following this user';
  }

  /// Get pending friend requests
  List<FriendRequest> get pendingFriendRequests {
    return _friendRequests.where((r) => r.status == 'pending').toList();
  }

  /// Load friend requests
  Future<void> loadFriendRequests() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getFriendRequestsByAuth();

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (requests) {
        _friendRequests = requests;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  /// Refresh friend requests
  Future<void> refreshFriendRequests() async {
    await loadFriendRequests();
  }

  /// Send a friend request (now using Follow API)
  Future<bool> sendRequest(String receiverId) async {
    _error = null;
    final result = await _followUser(receiverId);

    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        _error = null;
        notifyListeners();
        return true;
      },
    );
  }

  /// Accept a friend request
  Future<bool> acceptRequest(String id) async {
    final result = await _acceptFriendRequest(id);

    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        // Remove accepted request from local list
        _friendRequests.removeWhere((r) => r.id == id);
        notifyListeners();
        return true;
      },
    );
  }

  /// Reject a friend request
  Future<bool> rejectRequest(String id) async {
    final result = await _rejectFriendRequest(id);

    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        // Remove rejected request from local list
        _friendRequests.removeWhere((r) => r.id == id);
        notifyListeners();
        return true;
      },
    );
  }

  /// Load friends list
  Future<void> loadFriends({String? search}) async {
    _isLoadingFriends = true;
    _error = null;
    notifyListeners();

    final result = await _getAllFriends(search: search);

    result.fold(
      (failure) {
        _error = failure;
        _isLoadingFriends = false;
      },
      (friends) {
        _friends = friends;
        _isLoadingFriends = false;
      },
    );

    notifyListeners();
  }

  /// Refresh friends list
  Future<void> refreshFriends() async {
    await loadFriends();
  }

  /// Instantly remove a friend from the local list (optimistic UI).
  void markFriendUnfollowed({String? mongoId, String? numericUserId}) {
    final mongo = mongoId?.trim() ?? '';
    final numeric = numericUserId?.trim() ?? '';
    if (mongo.isEmpty && numeric.isEmpty) return;

    _friends.removeWhere((f) {
      if (mongo.isNotEmpty && (f.userMongoId == mongo || f.id == mongo)) {
        return true;
      }
      if (numeric.isNotEmpty && f.userId.toString() == numeric) {
        return true;
      }
      return false;
    });
    notifyListeners();
  }

  /// Remove/unfollow a friend. Set [updateLocalList] to false when the list
  /// was already updated via [markFriendUnfollowed].
  /// (Now using Unfollow API)
  Future<bool> removeFriend(
    String userId, {
    bool updateLocalList = true,
  }) async {
    final result = await _unfollowUser(userId);

    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        if (updateLocalList) {
          markFriendUnfollowed(mongoId: userId, numericUserId: userId);
        }
        return true;
      },
    );
  }

  /// Follow a user using the new follow API
  Future<bool> followUser(String userId) async {
    _error = null;
    final result = await _followUser(userId);

    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (data) {
        _error = null;
        notifyListeners();
        return true;
      },
    );
  }

  /// Unfollow a user using the new unfollow API
  Future<bool> unfollowUser(
    String userId, {
    bool updateLocalList = true,
  }) async {
    _error = null;
    final result = await _unfollowUser(userId);

    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (data) {
        if (updateLocalList) {
          markFriendUnfollowed(mongoId: userId, numericUserId: userId);
        }
        _error = null;
        notifyListeners();
        return true;
      },
    );
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
