import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import '../../features/social_reels/presentation/providers/social_reel_provider.dart';
import '../../features/social_reels/presentation/providers/story_provider.dart';

/// Coordinates in-memory session state when a new user signs in.
class AppSession {
  AppSession._();

  /// Clears stale profile/reel caches and loads the signed-in user's profile.
  static void onLoginSuccess(BuildContext context) {
    try {
      context.read<SocialReelProvider>().clearCacheOnLogout();
      context.read<StoryProvider>().clearCacheOnLogout();
      final profileProvider = context.read<ProfileProvider>();
      profileProvider.beginNewUserSession();
      unawaited(profileProvider.loadProfileForNewSession());
    } catch (_) {}
  }
}
