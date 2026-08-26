import 'dart:convert';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Storage service for selected interests from onboarding (interest selection page).
/// Used to pass hobby data to create user and verify OTP APIs.
class OnboardingInterestStorage {
  OnboardingInterestStorage._();

  static const String _interestsKey = 'onboarding_selected_interests';

  static const String _interestShownKey = 'interest_screen_shown';

  static Future<void> markInterestShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_interestShownKey, true);
  }

  static Future<bool> isInterestShown() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_interestShownKey) ?? false;
  }

  static Future<String> getNextRoute() async {
    final isDone = await isInterestShown();
    return isDone ? AppRoutes.login : AppRoutes.onboarding;
  }

  /// Save selected interest IDs (e.g. sport, music, gaming)
  static Future<void> saveInterests(List<String> interests) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_interestsKey, json.encode(interests));

      // mark as completed
      await markInterestShown();
    } catch (e) {
      // Handle error silently
    }
  }

  /// Get saved interest IDs
  static Future<List<String>> getInterests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_interestsKey);
      if (jsonStr != null) {
        final List<dynamic> decoded = json.decode(jsonStr);
        return decoded.map((e) => e.toString()).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Clear saved interests (e.g. after successful auth)
  static Future<void> clearInterests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_interestsKey);
    } catch (e) {
      // Handle error silently
    }
  }
}
