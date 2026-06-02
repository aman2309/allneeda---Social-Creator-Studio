/// App-wide constants
class AppConstants {
  AppConstants._();

  // API Configuration
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    // defaultValue: 'https://amani-backend.vercel.app',//old
    //defaultValue: 'https://amani-backend-zeta.vercel.app/',//new
    defaultValue: 'https://flyweistechnologies.com/api/', //new aws
    // defaultValue: 'https://api-dev.allneeda.com/', //
  );

  // Google Maps API Key
  static const String googleMapsApiKey =
      'AIzaSyAg8y5vBeNfHiLpGTVl_k64oUJQWQfvvgw';

  // Stripe Publishable Key
  static const String stripePublishableKey =
      'pk_test_51SajwUJ0lKu9cHYBFoE6gaPDQc2fgEl2sIjG6rcfmNXUWTFJrWxYZfyBwAKqXjvkOSwPEXldBp1Vy9jVX7YTAQWq00K9KfLcdB';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String mongoUserIdKey = 'mongo_user_id';

  static const String languageKey = 'language';
  static const String themeKey = 'theme';
  static const String isInfluencerKey = 'is_influencer';
  static const String selectedProfileNameKey = 'selected_profile_name';
  static const String selectedProfileImagePathKey =
      'selected_profile_image_path';
  static const String selectedProfilePageIdKey = 'selected_profile_page_id';
  static const String socialRoomsDialogShownKey = 'social_rooms_dialog_shown';
  static const String pendingDeepLinkPostIdKey = 'pending_deep_link_post_id';
  static const String socialIntroShownKey = 'social_intro_shown';

  // API Timeouts
  // Keep connection timeout reasonable to fail fast on unreachable servers
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  /// Base URL for sharing reels (deep link). Used to build share links like https://flyweistechnologies.com/post/123
  static const String shareReelBaseUrl = 'https://flyweistechnologies.com/post';

  /// Builds share text for a reel: intro message, optional title, and deep link.
  static String buildReelShareText(int postId, {String? title}) {
    final link = '$shareReelBaseUrl/$postId';
    final parts = <String>['Hey your friend shared you this post from Allneeda'];
    if (title != null && title.trim().isNotEmpty) {
      parts.add(title.trim());
    }
    parts.add(link);
    return parts.join('\n\n');
  }
}
