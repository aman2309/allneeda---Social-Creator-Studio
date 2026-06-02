import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/token_storage.dart';

/// Centralized logout service that clears all local storage, caches, and tokens.
// class LogoutService {
//   LogoutService._();
//
//   /// Clears all local storage: tokens, SharedPreferences, image cache.
//   /// Call this on logout to ensure no user data or cached responses persist.
//   static Future<void> clearAllOnLogout() async {
//     // 1. Clear secure storage (tokens, userId)
//     await TokenStorage.clearAll();
//
//     // 2. Clear SharedPreferences (cached reels, stories, profile, search keywords, etc.)
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//
//     // 3. Clear image cache (cached_network_image / flutter_cache_manager)
//     await DefaultCacheManager().emptyCache();
//
//     // 4. Clear Flutter's in-memory image cache
//     try {
//       PaintingBinding.instance.imageCache.clear();
//       PaintingBinding.instance.imageCache.clearLiveImages();
//     } catch (_) {}
//   }
//
// }

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/token_storage.dart';
import '../constants/app_constants.dart';

class LogoutService {
  LogoutService._();

  static Future<void> clearAllOnLogout() async {
    // 1. Clear secure storage (tokens, userId)
    await TokenStorage.clearAll();

    // 2. Clear SharedPreferences (BUT KEEP onboarding flags)
    final prefs = await SharedPreferences.getInstance();

    final keys = prefs.getKeys();

    // for (final key in keys) {
    //   // 🔥 VERY IMPORTANT: DO NOT DELETE THESE
    //   if (key == 'interest_screen_shown' ||
    //       key == AppConstants.socialIntroShownKey) {
    //     continue;
    //   }
    //
    //   await prefs.remove(key);
    // }
    print("🔥 ALL PREF KEYS BEFORE LOGOUT => $keys");

    for (final key in keys) {
      if (key == 'interest_screen_shown' ||
          key == AppConstants.socialIntroShownKey) {
        print("✅ SKIPPING KEY => $key");
        continue;
      }

      print("❌ REMOVING KEY => $key");
      await prefs.remove(key);
    }

    print("🔥 LOGOUT DONE");
    // 3. Clear image cache
    await DefaultCacheManager().emptyCache();

    // 4. Clear in-memory image cache
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {}
  }
}