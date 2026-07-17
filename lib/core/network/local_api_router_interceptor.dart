import 'package:dio/dio.dart';

import '../constants/app_constants.dart';

/// When [AppConstants.useServerApi] is false, rewrites gateway-style paths
/// (`/auth/...`, `/social/...`) onto the local microservice ports.
class LocalApiRouterInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (AppConstants.useServerApi) {
      handler.next(options);
      return;
    }

    final rewritten = AppConstants.rewriteLocalUri(options.uri);
    if (rewritten != null) {
      // Absolute URL so Dio ignores the previous baseUrl.
      options.baseUrl = '';
      options.path = rewritten.toString();
      options.queryParameters.clear();
    }

    handler.next(options);
  }
}
