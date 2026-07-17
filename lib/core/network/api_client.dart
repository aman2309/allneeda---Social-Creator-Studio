import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../constants/app_constants.dart';
import 'api_interceptors.dart';
import 'auth_interceptor.dart';
import 'local_api_router_interceptor.dart';

/// Centralized API client using Dio
class ApiClient {
  ApiClient._();

  static Dio? _dio;

  static Dio get instance {
    _dio ??= _createDio();
    return _dio!;
  }

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    final interceptors = <Interceptor>[];

    // Route /auth and /social to local service ports before auth/logging.
    interceptors.add(LocalApiRouterInterceptor());

    // Pretty Dio Logger for request/response logging (only in debug mode)
    if (kDebugMode) {
      interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 90,
        ),
      );
    }

    // Auth interceptor for adding tokens
    interceptors.add(AuthInterceptor());

    // Error interceptor for handling errors and showing snackbars
    interceptors.add(ApiInterceptors.errorInterceptor());

    dio.interceptors.addAll(interceptors);

    return dio;
  }

  static void reset() {
    _dio = null;
  }
}
