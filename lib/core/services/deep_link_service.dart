import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Handles deep-link post navigation (one-time open, not persisted across restarts).
class DeepLinkService {
  DeepLinkService._();

  /// Post ID from a real deep-link launch (icon tap must NOT set this).
  static int? _launchPostId;
  static String? _launchLiveId;

  static int? _lastOpenedPostId;
  static DateTime? _lastOpenedAt;
  static String? _lastOpenedLiveId;
  static DateTime? _lastLiveOpenedAt;

  static void setLaunchPostId(int postId) {
    _launchPostId = postId;
  }

  /// Returns launch post id once, then clears it.
  static int? takeLaunchPostId() {
    final id = _launchPostId;
    _launchPostId = null;
    return id;
  }

  static void setLaunchLiveId(String liveId) {
    final normalized = liveId.trim();
    if (normalized.isNotEmpty) _launchLiveId = normalized;
  }

  static String? takeLaunchLiveId() {
    final id = _launchLiveId;
    _launchLiveId = null;
    return id;
  }

  /// Clears every stored/in-memory deep-link value (normal app icon launch).
  static Future<void> clearAll() async {
    _launchPostId = null;
    _launchLiveId = null;
    _lastOpenedPostId = null;
    _lastOpenedAt = null;
    _lastOpenedLiveId = null;
    _lastLiveOpenedAt = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.pendingDeepLinkPostIdKey);
    await prefs.remove(AppConstants.pendingDeepLinkLiveIdKey);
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

  static Future<void> setPendingLiveId(String liveId) async {
    final normalized = liveId.trim();
    if (normalized.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.pendingDeepLinkLiveIdKey, normalized);
  }

  static Future<String?> consumePendingLiveId() async {
    final prefs = await SharedPreferences.getInstance();
    final liveId = prefs.getString(AppConstants.pendingDeepLinkLiveIdKey);
    if (liveId != null) {
      await prefs.remove(AppConstants.pendingDeepLinkLiveIdKey);
    }
    return liveId;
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

  static bool shouldOpenLive(String liveId) {
    final normalized = liveId.trim();
    if (normalized.isEmpty) return false;
    final now = DateTime.now();
    if (_lastOpenedLiveId == normalized &&
        _lastLiveOpenedAt != null &&
        now.difference(_lastLiveOpenedAt!) < const Duration(seconds: 2)) {
      return false;
    }
    _lastOpenedLiveId = normalized;
    _lastLiveOpenedAt = now;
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

  /// Parses the Mongo live-session ID from HTTPS or custom-scheme links.
  static String? parseLiveIdFromUri(Uri uri) {
    if (uri.scheme == 'allneeda' && uri.host.toLowerCase() == 'live') {
      if (uri.pathSegments.isEmpty) return null;
      final id = uri.pathSegments.first.trim();
      return id.isEmpty ? null : id;
    }

    final pathSegments = uri.pathSegments;
    if (pathSegments.length < 2 || pathSegments.first.toLowerCase() != 'live') {
      return null;
    }
    final id = pathSegments[1].trim();
    return id.isEmpty ? null : id;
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
