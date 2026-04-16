import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Utility class for managing social rooms dialog state
class SocialRoomsStorage {
  SocialRoomsStorage._();

  /// Check if the first-time dialog has been shown
  static Future<bool> hasDialogBeenShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.socialRoomsDialogShownKey) ?? false;
  }

  /// Mark the first-time dialog as shown
  static Future<void> setDialogShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.socialRoomsDialogShownKey, true);
  }

  /// Reset the dialog state (for testing purposes)
  static Future<void> resetDialogState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.socialRoomsDialogShownKey);
  }
}

