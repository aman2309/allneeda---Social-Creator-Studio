import 'package:dio/dio.dart';

import '../core/constants/app_constants.dart';

class AuthApiService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: '${AppConstants.apiV2BaseUrl}/v2/auth/',
      headers: {"Content-Type": "application/json"},
    ),
  );

  Future<Response> socialLogin(Map<String, dynamic> body) async {
    return await dio.post("socialLogin", data: body);
  }
}
