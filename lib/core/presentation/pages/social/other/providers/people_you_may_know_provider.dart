import 'package:flutter/foundation.dart';

import '../../../../../../features/user_profile/domain/entities/user_profile.dart';
import '../../../../../../features/user_profile/data/datasources/user_profile_remote_data_source.dart';

/// Provider for loading "people you may know" (friends of a specific user)
class PeopleYouMayKnowProvider extends ChangeNotifier {
  PeopleYouMayKnowProvider(this._dataSource);

  final UserProfileRemoteDataSource _dataSource;

  List<UserProfile> _friendsOfUser = [];
  String? _sourceUserName;
  String? _sourceUserId;
  bool _isLoading = false;
  String? _error;

  List<UserProfile> get friendsOfUser => List.unmodifiable(_friendsOfUser);
  String? get sourceUserName => _sourceUserName;
  String? get sourceUserId => _sourceUserId;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasFriendsOfUser => _friendsOfUser.isNotEmpty;

  /// Load friends of a specific user (to show after follow/follow back)
  Future<void> loadFriendsOfUser(String userId, {String? userName}) async {
    _sourceUserId = userId;
    _sourceUserName = userName;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dataSource.getPeopleYouMayKnow(userId);
      _friendsOfUser = response.data;
    } catch (e) {
      _error = e.toString();
      _friendsOfUser = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear the friends of user list
  void clear() {
    _friendsOfUser = [];
    _sourceUserName = null;
    _sourceUserId = null;
    _error = null;
    notifyListeners();
  }

  /// Remove a user from the list (e.g. after they follow)
  void removeUser(String userId) {
    _friendsOfUser.removeWhere((u) => u.id == userId);
    notifyListeners();
  }
}
