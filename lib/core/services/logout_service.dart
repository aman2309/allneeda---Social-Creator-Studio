import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import 'firebase_push_notification_service.dart';
import '../navigation/app_routes.dart';
import '../utils/profile_storage.dart';
import '../utils/token_storage.dart';

/// Centralized logout service that clears all local storage, caches, and tokens.
class LogoutService {
  LogoutService._();

  /// Clears in-memory provider caches, navigates to login immediately, then
  /// clears local storage in the background (no await on cleanup).
  static void logoutAndNavigate(
    BuildContext context, {
    VoidCallback? clearProviderCaches,
    VoidCallback? beforeNavigate,
  }) {
    clearProviderCaches?.call();
    beforeNavigate?.call();
    if (context.mounted) {
      context.go(AppRoutes.login);
    }
    unawaited(clearAllOnLogout());
  }

  /// Clears all local storage: tokens, SharedPreferences, image cache.
  static Future<void> clearAllOnLogout() async {
    // Backend unregister requires the bearer token, so this must happen before
    // secure authentication storage is cleared.
    await FirebasePushNotificationService.instance.unregisterCurrentToken();
    await ProfileStorage.clearSelectedProfile();
    await TokenStorage.clearAll();

    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();

    for (final key in keys) {
      if (key == 'interest_screen_shown' ||
          key == AppConstants.socialIntroShownKey) {
        continue;
      }
      await prefs.remove(key);
    }

    await DefaultCacheManager().emptyCache();

    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {}
  }
}
