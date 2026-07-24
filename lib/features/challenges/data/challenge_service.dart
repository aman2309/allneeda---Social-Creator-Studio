import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:mr_amani_customer_app/features/challenges/models/challenge_model.dart';
import 'package:mr_amani_customer_app/features/challenges/models/create_group_request.dart';
import 'package:mr_amani_customer_app/features/challenges/models/group_response.dart';

import 'challenge_constant.dart';
import '../models/create_challenge_request.dart';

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

  Future<GroupResponse> createGroup({
    required CreateGroupRequest request,
    required String? token,
  }) async {
    try {
      final url =
          "${ChallengeApiConstants.baseUrl}${ChallengeApiConstants.createGroup}";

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

      return GroupResponse.fromJson(response.data);
    } on DioException {
      rethrow;
    } catch (_) {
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

  Future<Response> getMyChallenges({
    required int page,
    required int limit,
    required String? token,
  }) async {
    try {
      final url =
          "${ChallengeApiConstants.baseUrl}"
          "${ChallengeApiConstants.getMyChallenges}"
          "?page=$page&limit=$limit";

      final response = await dio.get(
        url,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
        ),
      );

      return response;
    } on DioException {
      rethrow;
    } catch (_) {
      rethrow;
    }
  }


  Future<Response> voteChallenge({
    required int challengeId,
    required int optionIndex,
    required String? token,
  }) async {
    try {
      final url =
          "${ChallengeApiConstants.baseUrl}"
          "${ChallengeApiConstants.voteChallenge}/$challengeId";

      final response = await dio.post(
        url,
        data: {
          "optionIndex": optionIndex,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      debugPrint("Status : ${response.statusCode}");
      debugPrint("Response : ${response.data}");

      return response;
    } on DioException catch (e) {
      rethrow;
    }
  }
  Future<Response> voteVsChallenge({
    required int challengeId,
    required String vsChoice,
    required String? token,
  }) async {
    try {
      debugPrint("========== VS Vote ==========");
      debugPrint("ChallengeId : $challengeId");
      debugPrint("vsChoice : $vsChoice");
      debugPrint("Token : $token");

      final url =
          "${ChallengeApiConstants.baseUrl}"
          "${ChallengeApiConstants.voteChallenge}/$challengeId";

      final response = await dio.post(
        url,
        data: {
          "vsChoice": vsChoice,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      debugPrint("Status Code : ${response.statusCode}");
      debugPrint("Response : ${response.data}");

      return response;
    } on DioException catch (e) {
      debugPrint("Status Code : ${e.response?.statusCode}");
      debugPrint("Response : ${e.response?.data}");
      rethrow;
    } catch (e) {
      debugPrint("Vote Error : $e");
      rethrow;
    }
  }

  Future<Response> voteRatingChallenge({
    required int challengeId,
    required int starRating,
    required String? token,
  }) async {
    try {
      final url =
          "${ChallengeApiConstants.baseUrl}"
          "${ChallengeApiConstants.voteChallenge}/$challengeId";

      final response = await dio.post(
        url,
        data: {
          "starRating": starRating,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return response;
    } on DioException {
      rethrow;
    } catch (_) {
      rethrow;
    }
  }

  Future<Response> replyChallenge({
    required int challengeId,
    required String replyType,
    String? textContent,
    String? mediaUrl,
    required String? token,
  }) async {
    try {
      final url =
          "${ChallengeApiConstants.baseUrl}"
          "${ChallengeApiConstants.replyChallenge}/$challengeId";

      final response = await dio.post(
        url,
        data: {
          "replyType": replyType,
          if (textContent != null)
            "textContent": textContent,
          if (mediaUrl != null)
            "mediaUrl": mediaUrl,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
          validateStatus: (status) =>
          status != null && status < 500,
        ),
      );

      return response;
    } on DioException {
      rethrow;
    } catch (_) {
      rethrow;
    }
  }


  Future<Response> submitChallenge({
    required int challengeId,
    required String mediaUrl,
    required String contentType,
    required String remarks,
    required String? token,
  }) async {
    try {
      final url =
          "${ChallengeApiConstants.baseUrl}"
          "${ChallengeApiConstants.submitChallenge}/$challengeId";

      final response = await dio.post(
        url,
        data: {
          "mediaUrl": mediaUrl,
          "contentType": contentType,
          "remarks": remarks,
        },
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return response;
    } on DioException {
      rethrow;
    } catch (_) {
      rethrow;
    }
  }
}
