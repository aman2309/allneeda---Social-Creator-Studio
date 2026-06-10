import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Handles deep-link post navigation (one-time open, not persisted across restarts).
class DeepLinkService {
  DeepLinkService._();

  /// Post ID from a real deep-link launch (icon tap must NOT set this).
  static int? _launchPostId;

  static int? _lastOpenedPostId;
  static DateTime? _lastOpenedAt;

  static void setLaunchPostId(int postId) {
    _launchPostId = postId;
  }

  /// Returns launch post id once, then clears it.
  static int? takeLaunchPostId() {
    final id = _launchPostId;
    _launchPostId = null;
    return id;
  }

  /// Clears every stored/in-memory deep-link value (normal app icon launch).
  static Future<void> clearAll() async {
    _launchPostId = null;
    _lastOpenedPostId = null;
    _lastOpenedAt = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.pendingDeepLinkPostIdKey);
  }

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

  /// Prevents duplicate opens when platform replays the same link.
  static bool shouldOpenPost(int postId) {
    final now = DateTime.now();
    if (_lastOpenedPostId == postId &&
        _lastOpenedAt != null &&
        now.difference(_lastOpenedAt!) < const Duration(seconds: 2)) {
      return false;
    }
    _lastOpenedPostId = postId;
    _lastOpenedAt = now;
    return true;
  }

  /// Parses post ID from a deep link URL.
  static int? parsePostIdFromUri(Uri uri) {
    if (uri.scheme == 'allneeda' && uri.host == 'post') {
      if (uri.pathSegments.isNotEmpty) {
        return int.tryParse(uri.pathSegments.first);
      }
      final path = uri.path;
      if (path.length > 1) {
        return int.tryParse(path.replaceFirst('/', ''));
      }
      return null;
    }

    final pathSegments = uri.pathSegments;
    if (pathSegments.isEmpty) return null;

    if (pathSegments.length >= 2 && pathSegments[0] == 'post') {
      return int.tryParse(pathSegments[1]);
    }

    if (pathSegments.length >= 3 &&
        pathSegments[0] == 'api' &&
        pathSegments[1] == 'post') {
      return int.tryParse(pathSegments[2]);
    }

    return null;
  }

  /// Parses referral code from web or app deep link.
  static String? parseReferralCodeFromUri(Uri uri) {
    if (uri.scheme == 'allneeda' && uri.host == 'refer') {
      if (uri.pathSegments.isNotEmpty) {
        return uri.pathSegments.first.trim();
      }
      final path = uri.path;
      if (path.length > 1) {
        return path.replaceFirst('/', '').trim();
      }
    }

    final path = uri.path;
    final referMatch = RegExp(r'/refer/([^/]+)').firstMatch(path);
    if (referMatch != null) {
      return referMatch.group(1)?.trim();
    }
    return null;
  }
}
