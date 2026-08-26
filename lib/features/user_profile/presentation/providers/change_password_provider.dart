import 'package:flutter/foundation.dart';

import '../../data/datasources/user_password_remote_data_source.dart';

/// Provider for change password operations
class ChangePasswordProvider extends ChangeNotifier {
  ChangePasswordProvider(this._dataSource);

  final UserPasswordRemoteDataSource _dataSource;

  String? _error;

  String? get error => _error;

  /// Change user password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _error = null;
    notifyListeners();

    try {
      await _dataSource.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
