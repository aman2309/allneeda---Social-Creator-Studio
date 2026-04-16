import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/token_storage.dart';

/// Centralized logout service that clears all local storage, caches, and tokens.
class LogoutService {
  LogoutService._();

  /// Clears all local storage: tokens, SharedPreferences, image cache.
  /// Call this on logout to ensure no user data or cached responses persist.
  static Future<void> clearAllOnLogout() async {
    // 1. Clear secure storage (tokens, userId)
    await TokenStorage.clearAll();

    // 2. Clear SharedPreferences (cached reels, stories, profile, search keywords, etc.)
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    // 3. Clear image cache (cached_network_image / flutter_cache_manager)
    await DefaultCacheManager().emptyCache();

    // 4. Clear Flutter's in-memory image cache
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {}
  }
}
