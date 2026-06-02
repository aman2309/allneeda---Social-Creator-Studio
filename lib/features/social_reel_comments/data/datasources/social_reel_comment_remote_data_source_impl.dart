import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/create_reel_comment_request_model.dart';
import '../models/reel_comment_response_model.dart';
import 'social_reel_comment_remote_data_source.dart';

/// Remote data source implementation for social reel comments
class SocialReelCommentRemoteDataSourceImpl
    implements SocialReelCommentRemoteDataSource {
  SocialReelCommentRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<void> createReelComment(CreateReelCommentRequestModel request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createReelComment,
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return;
          }
        }

        throw const ServerException(
          'Invalid create reel comment response format',
        );
      } else {
        throw ServerException(
          'Failed to create reel comment',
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
  Future<ReelCommentResponseModel> getReelCommentById(String id) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getReelCommentById(id),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ReelCommentResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getReelCommentById response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch reel comment',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel comment not found');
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
  Future<ReelCommentsListResponseModel> getAllReelComments({
    int? realPostId,
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      // Use new endpoint if realPostId is provided (returns Comment_by as object)
      // Otherwise use old endpoint (returns Comment_by as string ID)
      final String endpoint;
      final Map<String, dynamic> queryParams;

      if (realPostId != null) {
        // Use new endpoint: /api/v2/Reel_Comment/getByReelId/{reelId}
        endpoint = ApiEndpoints.getReelCommentsByReelId(realPostId);
        queryParams = {
          'page': page,
          'limit': limit,
        };
      } else {
        // Use old endpoint: /api/v2/Reel_Comment/getAll
        endpoint = ApiEndpoints.getAllReelComments;
        queryParams = {
          'page': page,
          'limit': limit,
          'search': search,
          'status': status,
          'sortBy': sortBy,
          'sortOrder': sortOrder,
        };
      }

      final response = await _dioClient.get(
        endpoint,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ReelCommentsListResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getAllReelComments response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch reel comments',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel comments not found');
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
  Future<void> likeReelComment(int realPostCommentId) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.likeReelComment(realPostCommentId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return;
          }
        }

        throw const ServerException(
          'Invalid like reel comment response format',
        );
      } else {
        throw ServerException(
          'Failed to like reel comment',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel comment not found');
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
  Future<void> dislikeReelComment(int realPostCommentId) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.dislikeReelComment(realPostCommentId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return;
          }
        }

        throw const ServerException(
          'Invalid dislike reel comment response format',
        );
      } else {
        throw ServerException(
          'Failed to dislike reel comment',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel comment not found');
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
  Future<ReelCommentsListResponseModel> getRepliesByCommentId(int commentId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getRepliesByCommentId(commentId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ReelCommentsListResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getRepliesByCommentId response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch replies',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Replies not found');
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
