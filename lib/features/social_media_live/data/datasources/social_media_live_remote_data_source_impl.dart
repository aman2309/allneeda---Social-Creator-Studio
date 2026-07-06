import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/invite_live_guest_request.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/invite_live_guest_response.dart';
import 'package:mr_amani_customer_app/features/social_media_live/data/models/live_stats_model.dart';
import 'package:mr_amani_customer_app/features/social_media_live/data/models/live_viewer_model.dart';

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

  @override
  Future<InviteLiveGuestResponseModel> inviteLiveGuests({
    required String liveId,
    required InviteLiveGuestRequestModel request,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.inviteLiveGuests(liveId),
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return InviteLiveGuestResponseModel.fromJson(response.data);
      }

      throw ServerException(
        'Failed to invite guests',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(
          e.message ?? "Network error",
        );
      }

      throw ServerException(
        e.response?.data?['message'] ??
            e.message ??
            "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<LiveViewerResponseModel> getLiveAudience(
      String liveId,
      ) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getLiveAudience(liveId),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          return LiveViewerResponseModel.fromJson(data);
        }

        throw const ServerException(
          'Invalid response format',
        );
      }

      throw ServerException(
        'Failed to fetch viewers',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException(
          'Audience endpoint not found',
        );
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(
          e.message ?? 'Network error occurred',
        );
      } else {
        throw ServerException(
          e.response?.data?['message'] ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException ||
          e is NetworkException) {
        rethrow;
      }

      throw ServerException(
        'Unexpected error: ${e.toString()}',
      );
    }
  }

  @override
  Future<void> removeLiveAudience({
    required String liveId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.removeLiveAudience(liveId),
        data: {
          "userId": userId,
        },
      );

      if (response.statusCode != 200 &&
          response.statusCode != 201) {
        throw ServerException(
          'Failed to remove viewer',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException(
          'Remove viewer endpoint not found',
        );
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(
          e.message ?? 'Network error occurred',
        );
      } else {
        throw ServerException(
          e.response?.data?['message'] ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException ||
          e is NetworkException) {
        rethrow;
      }

      throw ServerException(
        'Unexpected error: ${e.toString()}',
      );
    }
  }

  @override
  Future<LiveStatsResponseModel> getLiveStats(
      String liveId,
      ) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getLiveStats(liveId),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          return LiveStatsResponseModel.fromJson(data);
        }

        throw const ServerException(
          'Invalid response format',
        );
      }

      throw ServerException(
        'Failed to fetch live stats',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {

      if (e.response?.statusCode == 404) {
        throw const NotFoundException(
          'Live stats endpoint not found',
        );
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(
          e.message ?? 'Network error occurred',
        );
      }

      throw ServerException(
        e.response?.data?['message'] ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );

    } catch (e) {

      if (e is ServerException ||
          e is NetworkException) {
        rethrow;
      }

      throw ServerException(
        'Unexpected error: ${e.toString()}',
      );
    }
  }
}
