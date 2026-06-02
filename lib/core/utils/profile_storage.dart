import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Utility class for managing selected profile in local storage
class ProfileStorage {
  ProfileStorage._();

  // Default profile
  static const String _defaultProfileName = 'Jenny Wilson';
  static const String _defaultProfileImagePath =
      'assets/images/profile/profile_abhishek_raj.png';

  /// Get selected profile name (returns default if none selected)
  static Future<String> getSelectedProfileName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.selectedProfileNameKey) ??
        _defaultProfileName;
  }

  /// Get selected profile image path (returns default if none selected)
  static Future<String> getSelectedProfileImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.selectedProfileImagePathKey) ??
        _defaultProfileImagePath;
  }

  /// Check if a profile has been explicitly selected (not default)
  static Future<bool> hasExplicitSelection() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(AppConstants.selectedProfileNameKey);
  }

  /// Set selected profile
  static Future<void> setSelectedProfile({
    required String name,
    required String imagePath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.selectedProfileNameKey, name);
    await prefs.setString(AppConstants.selectedProfileImagePathKey, imagePath);
  }

  /// Numeric id from `ProfilePage_id` when switching profile/page in-app.
  static Future<int?> getSelectedProfilePageId() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.selectedProfilePageIdKey);
    if (raw == null || raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  static Future<void> setSelectedProfilePageId(int? profilePageId) async {
    final prefs = await SharedPreferences.getInstance();
    if (profilePageId == null) {
      await prefs.remove(AppConstants.selectedProfilePageIdKey);
    } else {
      await prefs.setString(
        AppConstants.selectedProfilePageIdKey,
        '$profilePageId',
      );
    }
  }

  /// Clear selected profile
  static Future<void> clearSelectedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.selectedProfileNameKey);
    await prefs.remove(AppConstants.selectedProfileImagePathKey);
    await prefs.remove(AppConstants.selectedProfilePageIdKey);
  }
}

