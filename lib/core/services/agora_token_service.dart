import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';

/// Response model for Agora token
class AgoraTokenResponse {
  final String channelName;
  final String token;
  final int uid;
  final String appId;

  AgoraTokenResponse({
    required this.channelName,
    required this.token,
    required this.uid,
    required this.appId,
  });

  factory AgoraTokenResponse.fromJson(Map<String, dynamic> json) {
    // New backend format: {success, token, channelName, uid, appId, expiresAt}
    return AgoraTokenResponse(
      token: (json['token'] as String).trim(),
      channelName: (json['channelName'] as String).trim(),
      uid: json['uid'] as int,
      appId: (json['appId'] as String).trim(),
    );
  }
}

/// Service for fetching Agora access tokens from the backend
class AgoraTokenService {
  static final AgoraTokenService instance = AgoraTokenService._();
  AgoraTokenService._();

  final Dio _dio = ApiClient.instance;

  /// Fetch Agora access token from the backend (GET request)
  /// Use this for viewers/subscribers
  Future<AgoraTokenResponse?> generateAccessToken() async {
    try {
      debugPrint('AgoraTokenService: Requesting access token...');

      final response = await _dio.get(ApiEndpoints.generateAgoraToken);

      if (response.statusCode == 200 && response.data != null) {
        final tokenResponse = AgoraTokenResponse.fromJson(response.data);
        debugPrint('AgoraTokenService: Token received successfully');
        debugPrint('  - Channel: ${tokenResponse.channelName}');
        debugPrint('  - UID: ${tokenResponse.uid}');
        debugPrint('  - AppId: ${tokenResponse.appId}');
        return tokenResponse;
      } else {
        debugPrint(
          'AgoraTokenService: Failed to get token - Status: ${response.statusCode}',
        );
        return null;
      }
    } on DioException catch (e) {
      debugPrint('AgoraTokenService: DioException - ${e.message}');
      debugPrint('  - Status Code: ${e.response?.statusCode}');
      debugPrint('  - Response: ${e.response?.data}');
      return null;
    } catch (e) {
      debugPrint('AgoraTokenService: Error - $e');
      return null;
    }
  }

  /// Fetch Agora broadcast token from the backend (POST request)
  /// Use this for broadcasters/publishers who need RTMP streaming
  Future<AgoraTokenResponse?> generateBroadcastToken({
    String? channelName,
  }) async {
    try {
      debugPrint('AgoraTokenService: Requesting broadcast token...');

      final response = await _dio.post(
        ApiEndpoints.generateBroadcastToken,
        data: {if (channelName != null) 'channelName': channelName},
      );

      if (response.statusCode == 200 && response.data != null) {
        final tokenResponse = AgoraTokenResponse.fromJson(response.data);
        debugPrint('AgoraTokenService: Broadcast token received successfully');
        debugPrint('  - Channel: ${tokenResponse.channelName}');
        debugPrint('  - UID: ${tokenResponse.uid}');
        debugPrint('  - AppId: ${tokenResponse.appId}');
        return tokenResponse;
      } else {
        debugPrint(
          'AgoraTokenService: Failed to get broadcast token - Status: ${response.statusCode}',
        );
        return null;
      }
    } on DioException catch (e) {
      debugPrint('AgoraTokenService: DioException - ${e.message}');
      debugPrint('  - Status Code: ${e.response?.statusCode}');
      debugPrint('  - Response: ${e.response?.data}');
      return null;
    } catch (e) {
      debugPrint('AgoraTokenService: Error - $e');
      return null;
    }
  }
}
