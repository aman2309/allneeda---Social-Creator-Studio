import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether the first-run home feed coach-mark tour has been shown.
class HomeTourStorage {
  HomeTourStorage._();

  static const String _homeTourShownKey = 'home_tour_shown';

  static Future<bool> hasSeenHomeTour() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_homeTourShownKey) ?? false;
  }

  static Future<void> markHomeTourSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_homeTourShownKey, true);
  }
}
