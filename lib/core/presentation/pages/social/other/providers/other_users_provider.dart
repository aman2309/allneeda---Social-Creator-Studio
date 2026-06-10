import 'package:flutter/foundation.dart';

import '../../../../../../core/error/failures.dart';
import '../../../../../../features/user_profile/domain/entities/user_profile.dart';
import '../../../../../../features/user_profile/domain/usecases/get_all_users_other_than_friends.dart';

/// Provider for managing other users (users who are not friends)
class OtherUsersProvider extends ChangeNotifier {
  OtherUsersProvider(this._getAllUsersOtherThanFriends);

  final GetAllUsersOtherThanFriends _getAllUsersOtherThanFriends;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  Failure? _error;
  List<UserProfile> _otherUsers = [];
  Pagination? _pagination;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  Failure? get error => _error;
  List<UserProfile> get otherUsers => _otherUsers;
  Pagination? get pagination => _pagination;

  bool get hasNextPage => _pagination?.hasNextPage ?? false;

  /// Load other users (users who are not friends)
  Future<void> loadOtherUsers({int page = 1, int limit = 100}) async {
    _isLoading = page == 1;
    _isLoadingMore = page > 1;
    _error = null;
    notifyListeners();

    final params = GetAllUsersOtherThanFriendsParams(
      page: page,
      limit: limit,
    );

    final result = await _getAllUsersOtherThanFriends(params);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
        _isLoadingMore = false;
      },
      (response) {
        if (page == 1) {
          _otherUsers = response.data;
        } else {
          _otherUsers.addAll(response.data);
        }
        _pagination = response.pagination;
        _isLoading = false;
        _isLoadingMore = false;
      },
    );

    notifyListeners();
  }

  /// Load next page of other users (pagination)
  Future<void> loadMoreOtherUsers() async {
    if (_isLoadingMore || !hasNextPage) return;
    final nextPage = (_pagination?.currentPage ?? 1) + 1;
    await loadOtherUsers(page: nextPage);
  }

  /// Refresh other users
  Future<void> refreshOtherUsers() async {
    await loadOtherUsers();
  }

  /// Remove a user from the list (when user clicks "Remove")
  void removeUser(String userId) {
    _otherUsers.removeWhere((user) => user.id == userId);
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
