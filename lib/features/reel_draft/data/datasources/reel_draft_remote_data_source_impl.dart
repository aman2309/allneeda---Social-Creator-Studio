import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/reel_draft_model.dart';
import '../models/reel_draft_response_model.dart';
import 'reel_draft_remote_data_source.dart';

/// Remote data source implementation for reel drafts
class ReelDraftRemoteDataSourceImpl implements ReelDraftRemoteDataSource {
  ReelDraftRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<void> createReelDraft(CreateReelDraftParams params) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createReelDraft,
        data: params.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return;
          }
        }

        throw const ServerException(
          'Invalid create reel draft response format',
        );
      } else {
        throw ServerException(
          'Failed to create reel draft',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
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
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<ReelDraftResponseModel> getReelDraftsByAuth({
    int page = 1,
    int limit = 10,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getReelDraftsByAuth,
        queryParameters: {
          'page': page,
          'limit': limit,
          'status': status,
          'sortBy': sortBy,
          'sortOrder': sortOrder,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ReelDraftResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getReelDraftsByAuth response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch reel drafts by auth',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel drafts not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteReelDraft(int reelDraftPostId) async {
    try {
      final response = await _dioClient.delete(
        ApiEndpoints.deleteReelDraft(reelDraftPostId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return;
          }
        }

        throw const ServerException(
          'Invalid delete reel draft response format',
        );
      } else {
        throw ServerException(
          'Failed to delete reel draft',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel draft not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> updateReelDraft(
    int reelDraftPostId,
    CreateReelDraftParams params,
  ) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.updateReelDraft(reelDraftPostId),
        data: params.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return;
          }
        }

        throw const ServerException(
          'Invalid update reel draft response format',
        );
      } else {
        throw ServerException(
          'Failed to update reel draft',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel draft not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }
}
