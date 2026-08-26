import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/live_gift_model.dart';
import '../models/live_goal_model.dart';
import '../models/live_goal_request.dart';

class LiveGiftRemoteDataSource {
  static final LiveGiftRemoteDataSource instance =
      LiveGiftRemoteDataSource._internal();
  factory LiveGiftRemoteDataSource() => instance;
  LiveGiftRemoteDataSource._internal();

  final Dio _dio = ApiClient.instance;

  Future<List<LiveGiftModel>> getAllGifts({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getAllLiveGifts,
        queryParameters: {"page": page, "limit": limit},
      );

      if (response.statusCode == 200) {
        final data = response.data["data"];
        if (data is List) {
          return data.map((e) => LiveGiftModel.fromJson(e)).toList();
        }
      }
      throw const ServerException("Failed to load gifts");
    } on DioException catch (e) {
      throw ServerException(e.message ?? "Failed to load gifts");
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<LiveGoalModel?> getGoal(String liveId) async {
    try {
      final response = await _dio.get(ApiEndpoints.getLiveGoal(liveId));

      if (response.statusCode == 200) {
        final data = response.data["data"];
        if (data != null) {
          return LiveGoalModel.fromJson(data);
        }
      }
      return null;
    } on DioException catch (e) {
      throw ServerException(e.message ?? "Failed to load goal");
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<LiveGoalModel> createGoal({
    required String liveId,
    required LiveGoalRequest request,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.createLiveGoal(liveId),
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data["data"];
        return LiveGoalModel.fromJson(data);
      }
      throw const ServerException("Failed to create goal");
    } on DioException catch (e) {
      throw ServerException(e.message ?? "Failed to create goal");
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<LiveGoalModel> updateGoal({
    required String liveId,
    required LiveGoalRequest request,
  }) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.updateLiveGoal(liveId),
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final data = response.data["data"];
        return LiveGoalModel.fromJson(data);
      }
      throw const ServerException("Failed to update goal");
    } on DioException catch (e) {
      throw ServerException(e.message ?? "Failed to update goal");
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<void> deleteGoal(String liveId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.deleteLiveGoal(liveId));

      if (response.statusCode != 200) {
        throw const ServerException("Failed to delete goal");
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? "Failed to delete goal");
    } catch (e) {
      throw ServerException(e.toString());
    }
  }
}
