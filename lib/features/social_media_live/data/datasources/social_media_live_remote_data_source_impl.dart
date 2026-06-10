import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import 'social_media_live_remote_data_source.dart';

/// Remote data source implementation for social media live
class SocialMediaLiveRemoteDataSourceImpl
    implements SocialMediaLiveRemoteDataSource {
  SocialMediaLiveRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<SocialMediaLiveResponseModel> getAllSocialMediaLives({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      debugPrint('SocialMediaLiveRemoteDataSource: Fetching live streams');
      debugPrint('  - Page: $page, Limit: $limit');

      final response = await _dioClient.get(
        ApiEndpoints.getAllSocialMediaLives,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      debugPrint('SocialMediaLiveRemoteDataSource: Response received');
      debugPrint('  - Status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            final result = SocialMediaLiveResponseModel.fromJson(data);
            debugPrint(
              'SocialMediaLiveRemoteDataSource: Parsed ${result.data.length} live streams',
            );
            return result;
          }
        }

        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch live streams',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint('SocialMediaLiveRemoteDataSource: DioException - ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      debugPrint('SocialMediaLiveRemoteDataSource: Exception - $e');
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }
}
