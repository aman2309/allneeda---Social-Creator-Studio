import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../utils/token_storage.dart';

/// Auth interceptor for adding authentication tokens to requests
class AuthInterceptor extends Interceptor {
  AuthInterceptor();

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add token from secure storage
    final token = await TokenStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      if (kDebugMode) {
        debugPrint('🔑 [USER_TOKEN_TRACK]: $token');
        debugPrint('🔑 AuthInterceptor: Adding token to request');
        final suffix = token.length > 6
            ? token.substring(token.length - 6)
            : '***';
        debugPrint('🔑 Access Token: ***$suffix');
        debugPrint('🔑 Request URL: ${options.uri}');
        debugPrint('🔑 Request Method: ${options.method}');
      }
    } else {
      if (kDebugMode) {
        debugPrint(
          '⚠️ AuthInterceptor: No token found, request will be unauthenticated',
        );
        debugPrint('⚠️ Request URL: ${options.uri}');
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Handle token refresh or logout
      // TODO: Implement token refresh logic
    }
    handler.next(err);
  }
}
