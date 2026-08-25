class AppConstants {
  AppConstants._();

  static const bool useServerApi = true;

  static const String _serverBaseUrl = 'https://api-dev.allneeda.com/';

  static const String localHost = '10.10.10.181';

  static const int localAuthPort = 3001;
  static const int localSocialPort = 3003;
  static const int localUserPort = 3002;
  static const int localChatPort = 3004;

  static String get localAuthOrigin => 'http://$localHost:$localAuthPort';
  static String get localSocialOrigin => 'http://$localHost:$localSocialPort';
  static String get localUserOrigin => 'http://$localHost:$localUserPort';
  static String get localChatOrigin => 'http://$localHost:$localChatPort';

  static String get baseUrl =>
      useServerApi ? _serverBaseUrl : '$localAuthOrigin/';

  static String get normalizedBaseUrl {
    final url = baseUrl.trim();
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  static String get apiV2BaseUrl =>
      useServerApi ? '$normalizedBaseUrl/auth/api' : '$localAuthOrigin/api';

  static String get socialApiBaseUrl => useServerApi
      ? '$normalizedBaseUrl/social/api/'
      : '$localSocialOrigin/api/';

  /// Dedicated chat-service origin/namespace.
  ///
  /// Production exposes the service below `/chat`; local development talks
  /// directly to the service on port 3004.
  static String get chatServiceBaseUrl =>
      useServerApi ? '$normalizedBaseUrl/chat' : localChatOrigin;

  static String get chatApiBaseUrl => '$chatServiceBaseUrl/api/v2/chat';

  /// Socket.IO is hosted on the chat namespace and a non-default path.
  static String get chatSocketUrl =>
      useServerApi ? chatServiceBaseUrl : '$localChatOrigin/chat';
  static const String chatSocketPath = '/socket.io/chat';

  static String get liveSocketOrigin {
    if (!useServerApi) return localSocialOrigin;

    final uri = Uri.parse(baseUrl.trim());
    if (uri.scheme.isEmpty || uri.host.isEmpty) return baseUrl.trim();

    if (uri.hasPort && uri.port != 443 && uri.port != 80) {
      return '${uri.scheme}://${uri.host}:${uri.port}';
    }

    return '${uri.scheme}://${uri.host}';
  }

  static Uri? rewriteLocalUri(Uri uri) {
    if (useServerApi) return null;

    var path = uri.path;
    if (path.isEmpty) path = '/';

    late final String origin;
    if (path == '/auth' || path.startsWith('/auth/')) {
      origin = localAuthOrigin;
      path = path.substring('/auth'.length);
      if (path.isEmpty) path = '/';
    } else if (path == '/social' || path.startsWith('/social/')) {
      origin = localSocialOrigin;
      path = path.substring('/social'.length);
      if (path.isEmpty) path = '/';
    } else if (path.startsWith('/api/v2/chat') ||
        path.startsWith('/socket.io/chat')) {
      origin = localChatOrigin;
    } else if (path.startsWith('/api/v2/user') && !_isAuthOwnedUserPath(path)) {
      origin = localUserOrigin;
    } else if (_isSocialApiPath(path)) {
      origin = localSocialOrigin;
    } else if (path.startsWith('/api/')) {
      origin = localAuthOrigin;
    } else if (uri.hasPort &&
        (uri.port == localAuthPort ||
            uri.port == localSocialPort ||
            uri.port == localUserPort ||
            uri.port == localChatPort)) {
      return null;
    } else {
      origin = localAuthOrigin;
    }

    return Uri(
      scheme: 'http',
      host: localHost,
      port: Uri.parse(origin).port,
      path: path,
      query: uri.hasQuery ? uri.query : null,
    );
  }

  static bool _isAuthOwnedUserPath(String path) {
    const authUserMarkers = [
      '/api/v2/user/create',
      '/api/v2/user/getbyAuthProfile',
      '/api/v2/user/getById',
      '/api/v2/user/updateProfile',
      '/api/v2/user/update/',
      '/api/v2/user/delete/',
      '/api/v2/user/updateLocation',
      '/api/v2/user/getAllUsersOtherThanFriends',
      '/api/v2/user/blockUser',
      '/api/v2/user/unblockUser',
      '/api/v2/user/deactivate',
    ];
    return authUserMarkers.any(path.startsWith);
  }

  static bool _isSocialApiPath(String path) {
    const socialPrefixes = [
      '/api/v2/reel',
      '/api/v2/Reel',
      '/api/v2/story',
      '/api/v2/Story',
      '/api/v2/SocialMedia',
      '/api/v2/LiveGift',
      '/api/v2/challenge',
      '/api/v2/challengeGroup',
      '/api/v2/friendRequest',
      '/api/v2/profilePage',
      '/api/v2/ProfilePage',
      '/api/v2/BusinessTag',
      '/api/v2/faq',
      '/api/v2/Template',
      '/api/v2/Interest',
      '/api/v2/Agora',
      '/api/v2/ar',
      '/api/v2/arCategory',
      '/api/v2/effect',
      '/api/v2/Effects',
      '/api/v2/influencer',
      '/api/v2/Influencer',
      '/api/v2/follow',
      '/socket.io/social-media',
    ];
    return socialPrefixes.any(
      (p) => path == p || path.startsWith('$p/') || path.startsWith(p),
    );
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
  static const String pendingDeepLinkLiveIdKey = 'pending_deep_link_live_id';

  // API Timeouts
  // Keep connection timeout reasonable to fail fast on unreachable servers
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  /// Internal service key for chat notification dispatch.
  static const String chatInternalServiceKey = 'allneeda-dev-internal-key';

  /// Base URL for sharing reels (deep link). Used to build share links like https://api-dev.allneeda.com/api/post/123
  static const String shareReelBaseUrl =
      'https://api-dev.allneeda.com/api/post';

  /// Base URL for sharing live sessions.
  static const String shareLiveBaseUrl = 'https://api-dev.allneeda.com/live';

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
    final parts = <String>[
      'Hey your friend shared you this post from Allneeda',
    ];
    if (title != null && title.trim().isNotEmpty) {
      parts.add(title.trim());
    }
    parts.add(httpsLink);
    parts.add(appSchemeLink);
    return parts.join('\n\n');
  }

  /// Builds share text that opens the matching live session in Allneeda.
  static String buildLiveShareText(String liveId, {String? title}) {
    final normalizedLiveId = liveId.trim();
    if (normalizedLiveId.isEmpty) {
      throw ArgumentError.value(liveId, 'liveId', 'must not be empty');
    }
    final httpsLink = '$shareLiveBaseUrl/$normalizedLiveId';
    final appSchemeLink = 'allneeda://live/$normalizedLiveId';
    final parts = <String>['Join this live stream on Allneeda'];
    if (title != null && title.trim().isNotEmpty) {
      parts.add(title.trim());
    }
    parts.add(httpsLink);
    parts.add(appSchemeLink);
    return parts.join('\n\n');
  }
}
