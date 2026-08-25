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
      await _dataSource.blockUser(userId);
      _blockedUserIds.add(userId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> unblockUser(String userId) async {
    _error = null;
    try {
      await _dataSource.unblockUser(userId);
      _blockedUserIds.remove(userId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> hideUser(String userId) async {
    _error = null;
    try {
      await _dataSource.hideUser(userId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> unhideUser(String userId) async {
    _error = null;
    try {
      await _dataSource.unhideUser(userId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
