import 'package:flutter/foundation.dart';

import '../../data/datasources/user_block_remote_data_source.dart';

class UserBlockProvider extends ChangeNotifier {
  UserBlockProvider(this._dataSource);

  final UserBlockRemoteDataSource _dataSource;

  List<String> _blockedUserIds = [];
  String? _error;

  List<String> get blockedUserIds => List.unmodifiable(_blockedUserIds);
  String? get error => _error;

  Future<bool> isUserBlocked(String userId) async {
    await loadBlockedUsers();
    return _blockedUserIds.contains(userId);
  }

  Future<void> loadBlockedUsers() async {
    _error = null;
    try {
      _blockedUserIds = await _dataSource.getBlockedUsers();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _blockedUserIds = [];
      notifyListeners();
    }
  }

  Future<bool> blockUser(String userId) async {
    _error = null;
    try {
      print('[UserBlockProvider] blockUser: calling API for $userId');
      await _dataSource.blockUser(userId);
      print('[UserBlockProvider] blockUser: success');
      _blockedUserIds.add(userId);
      notifyListeners();
      return true;
    } catch (e) {
      print('[UserBlockProvider] blockUser ERROR: $e');
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> unblockUser(String userId) async {
    _error = null;
    try {
      print('[UserBlockProvider] unblockUser: calling API for $userId');
      await _dataSource.unblockUser(userId);
      print('[UserBlockProvider] unblockUser: success');
      _blockedUserIds.remove(userId);
      notifyListeners();
      return true;
    } catch (e) {
      print('[UserBlockProvider] unblockUser ERROR: $e');
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> hideUser(String userId) async {
    _error = null;
    try {
      print('[UserBlockProvider] hideUser: calling API for $userId');
      await _dataSource.hideUser(userId);
      print('[UserBlockProvider] hideUser: success');
      return true;
    } catch (e) {
      print('[UserBlockProvider] hideUser ERROR: $e');
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> unhideUser(String userId) async {
    _error = null;
    try {
      print('[UserBlockProvider] unhideUser: calling API for $userId');
      await _dataSource.unhideUser(userId);
      print('[UserBlockProvider] unhideUser: success');
      return true;
    } catch (e) {
      print('[UserBlockProvider] unhideUser ERROR: $e');
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
