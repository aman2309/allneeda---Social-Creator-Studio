/// App-wide constants
class AppConstants {
  AppConstants._();

  // API Configuration
  /// When true, uses [https://api-dev.allneeda.com/](https://api-dev.allneeda.com/).
  /// Pass at build/run time: `--dart-define=IS_PROD=true`
  static const bool isProd = bool.fromEnvironment('IS_PROD', defaultValue: false);

  // static const String _legacyBaseUrl = 'https://api-dev.allneeda.com/api/';
  static const String _legacyBaseUrl = 'https://api-dev.allneeda.com/';
  static const String _prodBaseUrl = 'https://api-dev.allneeda.com/';

  static const String baseUrl = isProd
      ? _prodBaseUrl
      : String.fromEnvironment(
          'BASE_URL',
          defaultValue: _legacyBaseUrl,
        );

  /// Base for `/api/v2/...` routes.
  /// Legacy base already includes `/api`, so append one more `/api` -> `/api/api`.
  /// Prod base does not include `/api`, so append once -> `/api`.
  static String get apiV2BaseUrl {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return '$normalized/auth/api';
  }

  /// Dedicated socket origin for live streaming.
  /// Strips any trailing slashes or path segments from [baseUrl].
  static String get liveSocketOrigin {
    final uri = Uri.parse(baseUrl.trim());
    if (uri.scheme.isEmpty || uri.host.isEmpty) return baseUrl.trim();
    
    // For standard ports, return origin without explicit port to avoid library handshake mangling.
    // If a custom port is explicitly provided in baseUrl (like :3003), preserve it.
    if (uri.hasPort && uri.port != 443 && uri.port != 80) {
      return '${uri.scheme}://${uri.host}:${uri.port}';
    }
    
    return '${uri.scheme}://${uri.host}';
  }

  // Google Maps API Key
  static const String googleMapsApiKey =
      'AIzaSyD4DzY9Rd2GPbZb1WulCqRtPdI9lo2fvNM';

  /// Web OAuth client ID (client_type 3) from `android/app/google-services.json`.
  /// Required for Google Sign-In on Android (Credential Manager / serverClientId).
  static const String googleWebClientId =
      '603748810350-va8ub4arrsqp010rfg08jgjp716ii0j2.apps.googleusercontent.com';

  // Stripe Publishable Key
  static const String stripePublishableKey =
      'pk_test_51SajwUJ0lKu9cHYBFoE6gaPDQc2fgEl2sIjG6rcfmNXUWTFJrWxYZfyBwAKqXjvkOSwPEXldBp1Vy9jVX7YTAQWq00K9KfLcdB';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String mongoUserIdKey = 'mongo_user_id';
  static const String firstNameKey = "first_name";
  static const String lastNameKey = "last_name";
  static const String profileImageKey = "profile_image";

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

  /// Base URL for sharing reels (deep link). Used to build share links like https://api-dev.allneeda.com/api/post/123
  static const String shareReelBaseUrl = 'https://api-dev.allneeda.com/api/post';

  /// Profile link encoded in user QR codes, e.g. https://api-dev.allneeda.com/profile/410
  static const String shareUserProfileBaseUrl =
      'https://api-dev.allneeda.com/profile';

  static String buildUserProfileShareLink(int userId) =>
      '$shareUserProfileBaseUrl/$userId';

  /// Builds share text for a reel: intro message, optional title, and deep links.
  /// Includes HTTPS (flyweis) and custom scheme so Android 9+ can open the app either way.
  static String buildReelShareText(int postId, {String? title}) {
    final httpsLink = '$shareReelBaseUrl/$postId';
    final appSchemeLink = 'allneeda://post/$postId';
    final parts = <String>['Hey your friend shared you this post from Allneeda'];
    if (title != null && title.trim().isNotEmpty) {
      parts.add(title.trim());
    }
    parts.add(httpsLink);
    parts.add(appSchemeLink);
    return parts.join('\n\n');
  }
}
