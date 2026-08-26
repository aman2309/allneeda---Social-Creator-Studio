import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/services/logout_service.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/story_provider.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

/// Watches [ProfileProvider] and returns `"first last"` (trimmed), or an
/// empty string while the profile hasn't loaded yet.
String watchFullName(BuildContext context) {
  final userProfile = context.watch<ProfileProvider>().userProfile;
  if (userProfile == null) return '';
  return '${userProfile.firstName} ${userProfile.lastName}'.trim();
}

/// Clears the cross-feature provider caches and local session state that
/// must be wiped when an account is deactivated or deleted, ahead of
/// navigating back to login.
Future<void> clearProviderCachesAndLogout(BuildContext context) async {
  context.read<SocialReelProvider>().clearCacheOnLogout();
  context.read<StoryProvider>().clearCacheOnLogout();
  context.read<ProfileProvider>().clearCacheOnLogout();
  await LogoutService.clearAllOnLogout();
}

/// Fetches a list of items via [fetch], parses it with [parse], and falls
/// back to [defaults] when the response is missing, malformed, or the
/// request throws. Shared by the delete/deactivate account info loaders.
Future<List<T>> loadListWithFallback<T>({
  required Future<Map<String, dynamic>> Function() fetch,
  required List<T>? Function(Map<String, dynamic> json) parse,
  required List<T> defaults,
}) async {
  try {
    final raw = await fetch();
    return parse(raw) ?? List.of(defaults);
  } catch (_) {
    return List.of(defaults);
  }
}
