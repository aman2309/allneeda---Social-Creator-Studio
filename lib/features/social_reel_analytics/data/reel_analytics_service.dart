import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/reel_analytics_model.dart';

class ReelAnalyticsService {

  Future<ReelAnalyticsModel> getAnalytics({
    required int realPostId,
    required int period,
  }) async {
    try {

      final url = ApiEndpoints.getReelAnalytics(
        realPostId,
        period,
      );

      debugPrint("URL : $url");

      final Response response = await ApiClient.instance.get(
        url,
      );

      debugPrint("STATUS CODE : ${response.statusCode}");
      debugPrint("RESPONSE : ${response.data}");

      final model = ReelAnalyticsModel.fromJson(response.data);

      debugPrint("SUCCESS : ${model.success}");
      debugPrint("MESSAGE : ${model.message}");

      if (model.data != null) {
        debugPrint("Views : ${model.data!.stats.views.count}");
        debugPrint("Likes : ${model.data!.stats.likes.count}");
        debugPrint("Comments : ${model.data!.stats.comments.count}");
        debugPrint("Shares : ${model.data!.stats.shares.count}");
        debugPrint("Saved : ${model.data!.stats.saved.count}");
        debugPrint(
          "Insights Count : ${model.data!.viewsInsights.length}",
        );
      }

      return model;
    } on DioException catch (e) {
      rethrow;
    } catch (e, stackTrace) {
      rethrow;
    }
  }
}