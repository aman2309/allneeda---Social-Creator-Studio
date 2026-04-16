import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Utility class for managing influencer status in local storage
class InfluencerStorage {
  InfluencerStorage._();

  /// Check if user is an influencer
  static Future<bool> isInfluencer() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.isInfluencerKey) ?? false;
  }

  /// Set influencer status
  static Future<void> setInfluencerStatus(bool isInfluencer) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.isInfluencerKey, isInfluencer);
  }
}

