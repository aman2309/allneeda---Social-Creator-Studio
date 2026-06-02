import 'package:dio/dio.dart';

class AuthApiService {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: "https://flyweistechnologies.com/api/api/v2/user/",
      headers: {"Content-Type": "application/json"},
    ),
  );

  Future<Response> socialLogin(Map<String, dynamic> body) async {
    return await dio.post("socialLogin", data: body);
  }
}