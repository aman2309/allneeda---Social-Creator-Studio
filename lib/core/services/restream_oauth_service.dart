import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

/// Service for handling Restream OAuth authentication and API access
class RestreamOAuthService {
  static final RestreamOAuthService instance = RestreamOAuthService._();
  RestreamOAuthService._();

  // Restream OAuth credentials
  static const String clientId = '2a87c24d-21e9-4145-a02f-064da485be8c';
  static const String clientSecret = 'fbf26bd8-43c1-4bf4-91e8-0109b23e9991';
  static const String redirectUri = 'amani://oauth/callback';

  // Dio instance for API calls
  final Dio _dio = Dio();

  bool _isInitialized = false;
  bool _isRefreshing = false;
  String? _accessToken;

  bool get isAuthenticated => _isInitialized && _accessToken != null;

  /// Start OAuth flow to authenticate with Restream
  Future<bool> authenticate() async {
    try {
      // Build authorization URL manually for better control
      final scopes = [
        'profile.default.read',
        'channels.default.read',
        'stream.default.read',
      ];
      final authUrl = Uri.https('api.restream.io', '/login', {
        'response_type': 'code',
        'client_id': clientId,
        'redirect_uri': redirectUri,
        'scope': scopes.join(' '),
      }).toString();

      debugPrint('RestreamOAuth: Starting authentication...');
      debugPrint('  - Auth URL: $authUrl');

      // Open web browser for user to authorize
      final result = await FlutterWebAuth2.authenticate(
        url: authUrl,
        callbackUrlScheme: 'amani',
      );

      debugPrint('RestreamOAuth: Received callback: $result');

      // Extract authorization code from callback
      final uri = Uri.parse(result);
      final code = uri.queryParameters['code'];

      if (code == null) {
        debugPrint('RestreamOAuth: No authorization code received');
        return false;
      }

      debugPrint(
        'RestreamOAuth: Got authorization code, exchanging for token...',
      );

      // Exchange code for access token using Dio
      final tokenResponse = await _dio.post(
        'https://api.restream.io/oauth/token',
        options: Options(contentType: Headers.formUrlEncodedContentType),
        data: {
          'grant_type': 'authorization_code',
          'code': code,
          'redirect_uri': redirectUri,
          'client_id': clientId,
          'client_secret': clientSecret,
        },
      );

      if (tokenResponse.statusCode != 200) {
        debugPrint(
          'RestreamOAuth: Token exchange failed - ${tokenResponse.data}',
        );
        return false;
      }

      final tokenData = tokenResponse.data as Map<String, dynamic>;
      debugPrint('RestreamOAuth: ===== TOKEN RESPONSE FULL DATA =====');
      debugPrint('RestreamOAuth: $tokenData');
      debugPrint('RestreamOAuth: ===================================');

      _accessToken = tokenData['access_token'] as String?;

      if (_accessToken == null) {
        debugPrint('RestreamOAuth: No access token in response');
        return false;
      }

      debugPrint('RestreamOAuth: Got access token');
      debugPrint('RestreamOAuth: Token type: ${tokenData['token_type']}');
      debugPrint('RestreamOAuth: Expires in: ${tokenData['expires_in']}');
      debugPrint('RestreamOAuth: Scope: ${tokenData['scope']}');
      _isInitialized = true;

      debugPrint('RestreamOAuth: Authentication successful');
      return true;
    } catch (e) {
      debugPrint('RestreamOAuth: Authentication error - $e');
      return false;
    }
  }

  /// Get user profile from Restream
  Future<Map<String, dynamic>?> getUserProfile({bool isRetry = false}) async {
    if (!isAuthenticated) {
      debugPrint('RestreamOAuth: Not authenticated');
      return null;
    }

    try {
      final response = await _dio.get(
        'https://api.restream.io/v2/user/profile',
        options: Options(headers: {'Authorization': 'Bearer $_accessToken'}),
      );

      if (response.statusCode == 401) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Token expired',
        );
      }

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        debugPrint('RestreamOAuth: ===== USER PROFILE FULL DATA =====');
        debugPrint('RestreamOAuth: $data');
        debugPrint('RestreamOAuth: ==================================');
        return {
          'id': data['id'],
          'username': data['username'],
          'email': data['email'],
        };
      }
      return null;
    } catch (e) {
      debugPrint('RestreamOAuth: Get profile error - $e');

      // Handle token expiration - retry once after re-authentication
      if (!isRetry && _isTokenExpiredError(e)) {
        debugPrint(
          'RestreamOAuth: Token expired, attempting re-authentication...',
        );
        final refreshSuccess = await _refreshAuthentication();
        if (refreshSuccess) {
          return getUserProfile(isRetry: true);
        }
      }

      return null;
    }
  }

  /// Check if error is a token expiration error
  bool _isTokenExpiredError(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    return errorStr.contains('401') ||
        errorStr.contains('expired') ||
        errorStr.contains('invalid_token') ||
        errorStr.contains('unauthorized');
  }

  /// Force re-authentication by clearing state and triggering OAuth flow
  Future<bool> _refreshAuthentication() async {
    if (_isRefreshing) {
      debugPrint('RestreamOAuth: Already refreshing, waiting...');
      // Wait for ongoing refresh to complete
      await Future.delayed(const Duration(milliseconds: 500));
      return isAuthenticated;
    }

    _isRefreshing = true;
    debugPrint('RestreamOAuth: Token expired, re-authenticating...');

    try {
      // Clear current state
      _isInitialized = false;
      _accessToken = null;
      _cachedStreamKey = null;
      _cachedRtmpUrl = null;

      // Re-authenticate
      final success = await authenticate();
      return success;
    } finally {
      _isRefreshing = false;
    }
  }

  /// Cached stream key data to avoid multiple API calls
  String? _cachedStreamKey;
  String? _cachedRtmpUrl;

  /// Fetch stream key info from Restream API (direct call)
  Future<bool> _fetchStreamKeyInfo({bool isRetry = false}) async {
    if (_accessToken == null) {
      debugPrint('RestreamOAuth: No access token available');
      return false;
    }

    try {
      debugPrint('RestreamOAuth: Fetching stream key from API...');

      final response = await _dio.get(
        'https://api.restream.io/v2/user/streamKey',
        options: Options(headers: {'Authorization': 'Bearer $_accessToken'}),
      );

      debugPrint(
        'RestreamOAuth: Stream key response status: ${response.statusCode}',
      );
      debugPrint('RestreamOAuth: ===== STREAM KEY FULL RESPONSE =====');
      debugPrint('RestreamOAuth: ${response.data}');
      debugPrint('RestreamOAuth: ====================================');

      if (response.statusCode == 401) {
        // Token expired
        if (!isRetry) {
          debugPrint(
            'RestreamOAuth: Token expired, attempting re-authentication...',
          );
          final refreshSuccess = await _refreshAuthentication();
          if (refreshSuccess) {
            return _fetchStreamKeyInfo(isRetry: true);
          }
        }
        return false;
      }

      if (response.statusCode != 200) {
        debugPrint(
          'RestreamOAuth: Failed to get stream key - ${response.statusCode}',
        );
        return false;
      }

      final data = response.data as Map<String, dynamic>;

      // Extract stream key and RTMP URL from response
      _cachedStreamKey = data['streamKey'] as String?;
      _cachedRtmpUrl = data['serverUrl'] as String?;

      // Fallback to default RTMP URL if not provided
      _cachedRtmpUrl ??= 'rtmp://live.restream.io/live';

      debugPrint('RestreamOAuth: Got stream key successfully');
      debugPrint('  - RTMP URL: $_cachedRtmpUrl');
      debugPrint(
        '  - Has stream key: ${_cachedStreamKey?.isNotEmpty ?? false}',
      );

      return _cachedStreamKey != null && _cachedStreamKey!.isNotEmpty;
    } catch (e) {
      debugPrint('RestreamOAuth: Fetch stream key error - $e');

      // Handle token expiration
      if (!isRetry && _isTokenExpiredError(e)) {
        debugPrint(
          'RestreamOAuth: Token expired, attempting re-authentication...',
        );
        final refreshSuccess = await _refreshAuthentication();
        if (refreshSuccess) {
          return _fetchStreamKeyInfo(isRetry: true);
        }
      }

      return false;
    }
  }

  /// Get RTMP stream key for Restream
  Future<String?> getStreamKey({bool isRetry = false}) async {
    if (!isAuthenticated) {
      debugPrint('RestreamOAuth: Not authenticated');
      return null;
    }

    // Return cached value if available
    if (_cachedStreamKey != null && _cachedStreamKey!.isNotEmpty) {
      return _cachedStreamKey;
    }

    // Fetch from API
    final success = await _fetchStreamKeyInfo(isRetry: isRetry);
    return success ? _cachedStreamKey : null;
  }

  /// Get RTMP URL for streaming
  Future<String?> getRtmpUrl({bool isRetry = false}) async {
    if (!isAuthenticated) {
      debugPrint('RestreamOAuth: Not authenticated');
      return null;
    }

    // Return cached value if available
    if (_cachedRtmpUrl != null && _cachedRtmpUrl!.isNotEmpty) {
      return _cachedRtmpUrl;
    }

    // Fetch from API
    final success = await _fetchStreamKeyInfo(isRetry: isRetry);
    return success ? _cachedRtmpUrl : null;
  }

  /// Get connected channels/platforms from Restream
  /// Returns a list of connected platforms like YouTube, Facebook, Twitch, etc.
  Future<List<Map<String, dynamic>>> getConnectedChannels({
    bool isRetry = false,
  }) async {
    if (!isAuthenticated) {
      debugPrint('RestreamOAuth: Not authenticated');
      return [];
    }

    try {
      debugPrint('RestreamOAuth: Fetching connected channels...');

      final response = await _dio.get(
        'https://api.restream.io/v2/user/channel/all',
        options: Options(headers: {'Authorization': 'Bearer $_accessToken'}),
      );

      debugPrint(
        'RestreamOAuth: Channels response status: ${response.statusCode}',
      );
      debugPrint('RestreamOAuth: ===== CHANNELS FULL RESPONSE =====');
      debugPrint('RestreamOAuth: ${response.data}');
      debugPrint('RestreamOAuth: ==================================');

      if (response.statusCode == 401) {
        if (!isRetry) {
          final refreshSuccess = await _refreshAuthentication();
          if (refreshSuccess) {
            return getConnectedChannels(isRetry: true);
          }
        }
        return [];
      }

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> channels = response.data is List
            ? response.data
            : [];

        debugPrint(
          'RestreamOAuth: Raw channels data: ${channels.length} items',
        );
        if (channels.isNotEmpty) {
          debugPrint(
            'RestreamOAuth: Sample channel structure: ${channels.first}',
          );
        }

        final result = channels.map((channel) {
          // Try multiple possible field names for platform
          var platform =
              channel['platform'] ??
              channel['platformType'] ??
              channel['type'] ??
              channel['channelType'] ??
              channel['service'] ??
              channel['serviceType'];

          // If platform not found, try to extract from URL
          if (platform == null || platform == 'Unknown') {
            final url = channel['url'] ?? channel['channelUrl'] ?? '';
            if (url.isNotEmpty) {
              try {
                final uri = Uri.parse(url);
                final host = uri.host.toLowerCase();
                // Extract platform name from common domains
                if (host.contains('instagram.com') ||
                    host.contains('instagram')) {
                  platform = 'Instagram';
                } else if (host.contains('youtube.com') ||
                    host.contains('youtube') ||
                    host.contains('youtu.be')) {
                  platform = 'YouTube';
                } else if (host.contains('facebook.com') ||
                    host.contains('facebook')) {
                  platform = 'Facebook';
                } else if (host.contains('twitch.tv') ||
                    host.contains('twitch')) {
                  platform = 'Twitch';
                } else if (host.contains('twitter.com') ||
                    host.contains('twitter') ||
                    host.contains('x.com')) {
                  platform = 'Twitter/X';
                } else if (host.contains('tiktok.com') ||
                    host.contains('tiktok')) {
                  platform = 'TikTok';
                } else if (host.contains('linkedin.com') ||
                    host.contains('linkedin')) {
                  platform = 'LinkedIn';
                } else {
                  // Extract domain name and capitalize
                  final parts = host.split('.');
                  if (parts.isNotEmpty && parts[0] != 'www') {
                    platform =
                        parts[0].substring(0, 1).toUpperCase() +
                        parts[0].substring(1);
                  }
                }
              } catch (e) {
                // If URL parsing fails, keep platform as null/Unknown
              }
            }
          }

          // Fallback to Unknown if still not found
          platform ??= 'Unknown';

          // Try multiple possible field names for name
          final name =
              channel['name'] ??
              channel['displayName'] ??
              channel['identifier'] ??
              channel['title'] ??
              channel['channelName'] ??
              'Unknown';

          // Try multiple possible field names for enabled/active status
          final enabled =
              channel['active'] ??
              channel['enabled'] ??
              channel['isActive'] ??
              channel['isEnabled'] ??
              false;

          return {
            'id': channel['id'],
            'name': name,
            'platform': platform,
            'enabled': enabled,
            'url': channel['url'] ?? channel['channelUrl'] ?? '',
            'streamingPlatformId': channel['streamingPlatformId'],
          };
        }).toList();

        debugPrint('RestreamOAuth: Found ${result.length} connected channels');
        for (final ch in result) {
          debugPrint(
            '  - ${ch['platform']}: ${ch['name']} (enabled: ${ch['enabled']})',
          );
        }

        return result;
      }

      return [];
    } catch (e) {
      debugPrint('RestreamOAuth: Get channels error - $e');

      if (!isRetry && _isTokenExpiredError(e)) {
        final refreshSuccess = await _refreshAuthentication();
        if (refreshSuccess) {
          return getConnectedChannels(isRetry: true);
        }
      }

      return [];
    }
  }

  /// Logout and clear tokens
  void logout() {
    _isInitialized = false;
    _accessToken = null;
    _cachedStreamKey = null;
    _cachedRtmpUrl = null;
    debugPrint('RestreamOAuth: Logged out');
  }
}
