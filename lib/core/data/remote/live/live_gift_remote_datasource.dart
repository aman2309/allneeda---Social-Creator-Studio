import 'package:dio/dio.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_gift_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_goal_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_goal_request.dart';

class LiveGiftRemoteDataSource {
LiveGiftRemoteDataSource._();

static final LiveGiftRemoteDataSource instance =
LiveGiftRemoteDataSource._();

final Dio _dio = ApiClient.instance;


Future<List<LiveGiftModel>> getAllGifts({
  int page = 1,
  int limit = 20,
}) async {
  final response = await _dio.get(
    ApiEndpoints.getAllLiveGifts,
    queryParameters: {
      "page": page,
      "limit": limit,
    },
  );

  final List list = response.data["data"] ?? [];

  return list
      .map((e) => LiveGiftModel.fromJson(e))
      .toList();
}

Future<LiveGoalModel> createGoal({
  required String liveId,
  required LiveGoalRequest request,
}) async {
  final response = await _dio.post(
    ApiEndpoints.createLiveGoal(liveId),
    data: request.toJson(),
  );

  return LiveGoalModel.fromJson(
    response.data["data"],
  );
}

Future<LiveGoalModel?> getGoal(
    String liveId,
    ) async {
  try {
    final response = await _dio.get(
      ApiEndpoints.getLiveGoal(liveId),
    );

    if (response.data["data"] == null) {
      return null;
    }

    return LiveGoalModel.fromJson(
      response.data["data"],
    );
  } on DioException catch (e) {
    if (e.response?.statusCode == 404) {
      return null;
    }

    rethrow;
  }
}


Future<LiveGoalModel> updateGoal({
  required String liveId,
  required LiveGoalRequest request,
}) async {
  final response = await _dio.put(
    ApiEndpoints.updateLiveGoal(liveId),
    data: request.toJson(),
  );

  return LiveGoalModel.fromJson(
    response.data["data"],
  );
}

Future<void> deleteGoal(
    String liveId,
    ) async {
  await _dio.delete(
    ApiEndpoints.deleteLiveGoal(liveId),
  );
}

}