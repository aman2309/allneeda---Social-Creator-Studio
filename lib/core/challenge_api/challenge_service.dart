import 'dart:io';

import 'package:dio/dio.dart';
import 'package:mr_amani_customer_app/core/challenge_api/challenge_constant.dart';
import 'package:mr_amani_customer_app/core/challenge_api/challenge_model.dart';
import 'package:mr_amani_customer_app/core/challenge_api/create_challenge_request.dart';

class ChallengeService {
  final Dio dio = Dio();

  /// CREATE CHALLENGE
  Future<ChallengeResponse> createChallenge({
    required CreateChallengeRequest request,
    required String? token,
  }) async {
    try {
      final url =
          "${ChallengeApiConstants.baseUrl}${ChallengeApiConstants.createChallenge}";

      final response = await dio.post(
        url,
        data: request.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
        ),
      );

      return ChallengeResponse.fromJson(response.data);
    } on DioException catch (e) {

      rethrow;
    } catch (e, stack) {

      rethrow;
    }
  }

  Future<String?> uploadImage({
    required File file,
    required String? token,
  }) async {
    try {
      final url =
          "${ChallengeApiConstants.uploadBaseUrl}${ChallengeApiConstants.uploadImage}";

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          file.path,
          filename: file.path.split("/").last,
        ),
      });

      final response = await dio.post(
        url,
        data: formData,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "multipart/form-data",
          },
        ),
      );

      print("✅ Upload Response");
      print(response.data);

      if (response.data["success"] == true) {
        return response.data["data"]["url"];
      }

      return null;
    } on DioException catch (e) {
      print("❌ Upload Error");
      print(e.response?.data);
      return null;
    } catch (e) {
      print("❌ Upload Exception");
      print(e);
      return null;
    }
  }
}