import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Service for handling deep link state (e.g. pending reel to open after login).
class DeepLinkService {
  DeepLinkService._();

  /// Post ID captured at app cold start (from getInitialLink in main).
  /// Used when platform doesn't pass /post/123 to router but intent has the URL.
  static int? coldStartPostId;

  /// Saves a pending post ID to open after the user logs in.
  static Future<void> setPendingPostId(int postId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.pendingDeepLinkPostIdKey, postId);
  }

  /// Gets and clears the pending post ID if any.
  static Future<int?> consumePendingPostId() async {
    final prefs = await SharedPreferences.getInstance();
    final postId = prefs.getInt(AppConstants.pendingDeepLinkPostIdKey);
    if (postId != null) {
      await prefs.remove(AppConstants.pendingDeepLinkPostIdKey);
    }
    return postId;
  }

  /// Parses post ID from a deep link URL.
  /// Expects format: https://flyweistechnologies.com/post/123 or /post/123
  static int? parsePostIdFromUri(Uri uri) {
    final path = uri.path;
    // Match /post/123 or post/123
    final postMatch = RegExp(r'/post/(\d+)').firstMatch(path);
    if (postMatch != null) {
      return int.tryParse(postMatch.group(1)!);
    }
    return null;
  }
}
