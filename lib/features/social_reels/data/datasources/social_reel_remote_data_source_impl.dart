import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/ar_categories_response_model.dart';
import '../models/ar_objects_response_model.dart';
import '../models/create_reel_promote_request_model.dart';
import '../models/create_reel_report_request_model.dart';
import '../models/create_reel_report_response_model.dart';
import '../models/create_reel_request_model.dart';
import '../models/create_re_share_reel_request_model.dart';
import '../models/create_reel_why_post_request_model.dart';
import '../models/create_story_request_model.dart';
import '../models/reel_response_model.dart';
import '../models/report_reel_request_model.dart';
import '../models/search_home_data_response_model.dart';
import '../models/single_reel_response_model.dart';
import '../models/story_model.dart';
import '../models/update_reel_request_model.dart';
import 'social_reel_remote_data_source.dart';

/// Remote data source implementation for social reels
class SocialReelRemoteDataSourceImpl implements SocialReelRemoteDataSource {
  SocialReelRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<void> createReel(CreateReelRequestModel request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createReel,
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

        throw const ServerException('Invalid create reel response format');
      } else {
        throw ServerException(
          'Failed to create reel',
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
  Future<void> createReShareReel(CreateReShareReelRequestModel request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createReShareReel,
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
          'Invalid create reshare reel response format',
        );
      } else {
        throw ServerException(
          'Failed to create reshare reel',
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
  Future<void> createStory(CreateStoryRequestModel request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createStory,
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

        throw const ServerException('Invalid create story response format');
      } else {
        throw ServerException(
          'Failed to create story',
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
  Future<ReelResponseModel> getAllReels({
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int? createdBy,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        'search': search,
        'status': status,
        'sortBy': sortBy,
        'sortOrder': sortOrder,
      };
      if (createdBy != null) {
        queryParams['createdBy'] = createdBy;
      }
      final response = await _dioClient.get(
        ApiEndpoints.getAllReels,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ReelResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid getAllReels response format');
      } else {
        throw ServerException(
          'Failed to fetch reels',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reels not found');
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
  Future<ReelResponseModel> getAllExploreReels({
    int page = 1,
    int limit = 10,
    String search = '', // ✅ ADD THIS
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getAllExploreReels,
        queryParameters: {
          'page': page, 'limit': limit,
          'search': search, // ✅ ADD THIS
          // 'status': true,
          // 'sortBy': 'created_at',
          // 'sortOrder': 'desc',
          // 'service_id': '',
          // 'trendingNow': true,
          // 'flashDeal': true,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ReelResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getAllExploreReels response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch explore reels',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Explore reels not found');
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
  Future<Map<String, dynamic>> updatePinStatus(int realPostId) async {
    try {
      debugPrint(
        'SocialReelRemoteDataSource.updatePinStatus: Calling API for postId: $realPostId',
      );

      final response = await _dioClient.put(
        'https://api-dev.allneeda.com/api/api/v2/Reel/updatePinVideoReelStatus/$realPostId',
      );

      debugPrint(
        'SocialReelRemoteDataSource.updatePinStatus: Status: ${response.statusCode}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.updatePinStatus: Response: ${response.data}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          if (data['success'] == true) {
            return data;
          }
        }

        throw const ServerException('Invalid pin/unpin response format');
      } else {
        throw ServerException(
          'Failed to update pin status',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        'SocialReelRemoteDataSource.updatePinStatus: DioException: ${e.message}',
      );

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
      debugPrint('SocialReelRemoteDataSource.updatePinStatus: Exception: $e');

      if (e is ServerException || e is NetworkException) {
        rethrow;
      }

      throw ServerException(e.toString());
    }
  }

  @override
  Future<int?> recordReelView({
    required int realPostId,
    required int viewBy,
    required bool status,
  }) async {
    try {
      debugPrint(
        'SocialReelRemoteDataSource.recordReelView: '
        'realPostId=$realPostId, viewBy=$viewBy, status=$status',
      );

      final requestData = <String, dynamic>{
        'Real_Post_id': realPostId,
        'View_by': viewBy,
        'Status': status,
      };

      final response = await _dioClient.post(
        ApiEndpoints.createReelView,
        data: requestData,
      );

      debugPrint(
        'SocialReelRemoteDataSource.recordReelView: '
        'status=${response.statusCode}',
      );

      debugPrint(
        'SocialReelRemoteDataSource.recordReelView: '
        'response=${response.data}',
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          'Failed to record reel view',
          statusCode: response.statusCode,
        );
      }

      final data = response.data;

      if (data is! Map<String, dynamic>) {
        throw const ServerException('Invalid reel view response format');
      }

      if (data['success'] == false) {
        throw ServerException(
          data['message']?.toString() ?? 'Failed to record reel view',
          statusCode: response.statusCode,
        );
      }

      // The create API shown in your screenshot does not return
      // the total reel view count. So return null safely.
      // Provider will calculate local count as current + 1.
      return _extractViewCount(data);
    } on DioException catch (e) {
      debugPrint(
        'SocialReelRemoteDataSource.recordReelView DioException: '
        '${e.message}',
      );

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }

      final responseData = e.response?.data;

      String message = 'Server error occurred';

      if (responseData is Map<String, dynamic>) {
        final apiMessage = responseData['message'];
        if (apiMessage != null) {
          message = apiMessage.toString();
        }
      }

      throw ServerException(message, statusCode: e.response?.statusCode);
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  int? _extractViewCount(Map<String, dynamic> json) {
    int? parse(dynamic value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    int? parseFrom(Map<String, dynamic> source) {
      final counts = <int>[];
      for (final key in [
        'TotalView',
        'totalView',
        'TotalViews',
        'totalViews',
        'total_view',
        'viewCount',
        'ViewCount',
        'view_count',
        'views',
      ]) {
        final count = parse(source[key]);
        if (count != null) counts.add(count);
      }
      if (counts.isEmpty) return null;
      return counts.reduce((a, b) => a > b ? a : b);
    }

    final direct = parseFrom(json);
    if (direct != null) return direct;

    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return parseFrom(data);
    }
    return null;
  }

  @override
  Future<ReelResponseModel> getReelsByAuth({
    int page = 1,
    int limit = 10,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getReelsByAuth,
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
          return ReelResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid getReelsByAuth response format');
      } else {
        throw ServerException(
          'Failed to fetch reels by auth',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reels not found');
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
  Future<ReelResponseModel> getLocalReelsByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getLocalReelsByAuth,
        queryParameters: {'page': page, 'limit': limit},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ReelResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getLocalReelsByAuth response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch local reels by auth',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Local reels not found');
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
  Future<ReelResponseModel> getGlobalReelsByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getGlobalReelsByAuth,
        queryParameters: {'page': page, 'limit': limit},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ReelResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getGlobalReelsByAuth response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch global reels by auth',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Global reels not found');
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
  Future<ReelResponseModel> getSavedReelsByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getSavedReelsByAuth,
        queryParameters: <String, dynamic>{'page': page, 'limit': limit},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ReelResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getSavedReelsByAuth response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch saved reels by auth',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Saved reels not found');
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

  // @override
  // Future<SearchHomeDataResponseModel> searchHomeData(String search) async {
  //   try {
  //     final response = await _dioClient.get(
  //       ApiEndpoints.searchHomeData,
  //       queryParameters: {'search': search},
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final data = response.data;
  //       if (data is Map<String, dynamic> && data['success'] == true) {
  //         return SearchHomeDataResponseModel.fromJson(data);
  //       }
  //       throw const ServerException('Invalid searchHomeData response format');
  //     } else {
  //       throw ServerException(
  //         'Failed to fetch search home data',
  //         statusCode: response.statusCode,
  //       );
  //     }
  //   } on DioException catch (e) {
  //     if (e.response?.statusCode == 404) {
  //       throw const NotFoundException('Search results not found');
  //     } else if (e.type == DioExceptionType.connectionTimeout ||
  //         e.type == DioExceptionType.sendTimeout ||
  //         e.type == DioExceptionType.receiveTimeout ||
  //         e.type == DioExceptionType.connectionError) {
  //       throw NetworkException(e.message ?? 'Network error occurred');
  //     } else {
  //       throw ServerException(
  //         e.response?.data?['message'] as String? ??
  //             e.message ??
  //             'Server error occurred',
  //         statusCode: e.response?.statusCode,
  //       );
  //     }
  //   } catch (e) {
  //     if (e is ServerException ||
  //         e is NotFoundException ||
  //         e is NetworkException) {
  //       rethrow;
  //     }
  //     throw ServerException(e.toString());
  //   }
  // }

  @override
  Future<SearchHomeDataResponseModel> searchHomeData(
    String search, {
    String filter = "all", // ✅ default safe
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.searchHomeData,
        queryParameters: {
          'search': search,
          'filter': filter, // ✅ MAIN FIX
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic> && data['success'] == true) {
          return SearchHomeDataResponseModel.fromJson(data);
        }

        throw const ServerException('Invalid searchHomeData response format');
      } else {
        throw ServerException(
          'Failed to fetch search home data',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Search results not found');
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
  Future<SingleReelResponseModel> getReelById(int realPostId) async {
    return getReelByIdentifier('$realPostId');
  }

  @override
  Future<SingleReelResponseModel> getReelByIdentifier(String reelId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getReelByIdentifier(reelId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return SingleReelResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid getReelById response format');
      } else {
        throw ServerException(
          'Failed to fetch reel by id',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel not found');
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
  Future<void> updateReel(String id, UpdateReelRequestModel request) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.updateReel(id),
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

        throw const ServerException('Invalid update reel response format');
      } else {
        throw ServerException(
          'Failed to update reel',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel not found');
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
  Future<void> deleteReel(String id) async {
    try {
      final response = await _dioClient.delete(ApiEndpoints.deleteReel(id));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return;
          }
        }

        throw const ServerException('Invalid delete reel response format');
      } else {
        throw ServerException(
          'Failed to delete reel',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel not found');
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
  Future<void> markNotInterestedPost(int realPostId) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.markNotInterestedPost(realPostId),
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
          'Invalid mark not interested post response format',
        );
      } else {
        throw ServerException(
          'Failed to mark post as not interested',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel not found');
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

  // @override
  // Future<void> saveOrUnsaveUserPost(int realPostId) async {
  //   try {
  //     final response = await _dioClient.put(
  //       ApiEndpoints.saveOrUnsaveUserPost(realPostId),
  //     );
  //
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       final data = response.data;
  //
  //       // Expecting standard backend format: { success, message, data, ... }
  //       if (data is Map<String, dynamic>) {
  //         final success = data['success'];
  //         if (success is bool && success) {
  //           return;
  //         }
  //       }
  //
  //       throw const ServerException(
  //         'Invalid save or unsave user post response format',
  //       );
  //     } else {
  //       throw ServerException(
  //         'Failed to save or unsave post',
  //         statusCode: response.statusCode,
  //       );
  //     }
  //   } on DioException catch (e) {
  //     if (e.response?.statusCode == 404) {
  //       throw const NotFoundException('Reel not found');
  //     } else if (e.type == DioExceptionType.connectionTimeout ||
  //         e.type == DioExceptionType.sendTimeout ||
  //         e.type == DioExceptionType.receiveTimeout ||
  //         e.type == DioExceptionType.connectionError) {
  //       throw NetworkException(e.message ?? 'Network error occurred');
  //     } else {
  //       throw ServerException(
  //         e.response?.data?['message'] as String? ??
  //             e.message ??
  //             'Server error occurred',
  //         statusCode: e.response?.statusCode,
  //       );
  //     }
  //   } catch (e) {
  //     if (e is ServerException ||
  //         e is NotFoundException ||
  //         e is NetworkException) {
  //       rethrow;
  //     }
  //     throw ServerException(e.toString());
  //   }
  // }

  @override
  Future<String> saveOrUnsaveUserPost(int realPostId) async {
    final response = await _dioClient.put(
      ApiEndpoints.saveOrUnsaveUserPost(realPostId),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data;

      if (data is Map<String, dynamic>) {
        if (data['success'] == true) {
          return data['message']?.toString() ?? 'Success';
        }
      }

      throw const ServerException('Invalid response format');
    } else {
      throw ServerException(
        'Failed to save/unsave post',
        statusCode: response.statusCode,
      );
    }
  }

  @override
  Future<int?> likeReel({
    required int realPostId,
    required int likeBy,
    required bool status,
  }) async {
    try {
      debugPrint(
        'SocialReelRemoteDataSource.likeReel: Making API call to ${ApiEndpoints.createReelLike}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.likeReel: Request data: Real_Post_id: $realPostId, Like_by: $likeBy, Status: $status',
      );

      final response = await _dioClient.post(
        ApiEndpoints.createReelLike,
        data: {'Real_Post_id': realPostId, 'Like_by': likeBy, 'Status': status},
      );

      debugPrint(
        'SocialReelRemoteDataSource.likeReel: Response status: ${response.statusCode}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.likeReel: Response data: ${response.data}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            // Extract Real_Post_Like_id from response
            final responseData = data['data'];
            if (responseData is Map<String, dynamic>) {
              final realPostLikeId = responseData['Real_Post_Like_id'];
              if (realPostLikeId is int) {
                debugPrint(
                  'SocialReelRemoteDataSource.likeReel: Success response received with Real_Post_Like_id: $realPostLikeId',
                );
                return realPostLikeId;
              }
            }
            debugPrint(
              'SocialReelRemoteDataSource.likeReel: Success response received but Real_Post_Like_id not found',
            );
            return null;
          }
        }

        debugPrint(
          'SocialReelRemoteDataSource.likeReel: Invalid response format: $data',
        );
        throw const ServerException('Invalid like reel response format');
      } else {
        debugPrint(
          'SocialReelRemoteDataSource.likeReel: Non-success status code: ${response.statusCode}',
        );
        throw ServerException(
          'Failed to like reel',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        'SocialReelRemoteDataSource.likeReel: DioException caught: ${e.type}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.likeReel: DioException message: ${e.message}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.likeReel: DioException response: ${e.response?.data}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.likeReel: DioException statusCode: ${e.response?.statusCode}',
      );

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        debugPrint(
          'SocialReelRemoteDataSource.likeReel: Throwing NetworkException',
        );
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        debugPrint(
          'SocialReelRemoteDataSource.likeReel: Throwing ServerException',
        );
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelRemoteDataSource.likeReel: Generic exception caught: $e',
      );
      debugPrint(
        'SocialReelRemoteDataSource.likeReel: StackTrace: $stackTrace',
      );
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteLike(int realPostId) async {
    try {
      debugPrint(
        'SocialReelRemoteDataSource.deleteLike: Making API call to delete Real_Post_id: $realPostId',
      );

      final response = await _dioClient.delete(
        ApiEndpoints.deleteReelLike(realPostId),
      );

      debugPrint(
        'SocialReelRemoteDataSource.deleteLike: Response status: ${response.statusCode}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.deleteLike: Response data: ${response.data}',
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        debugPrint(
          'SocialReelRemoteDataSource.deleteLike: Success response received',
        );
        return;
      } else {
        debugPrint(
          'SocialReelRemoteDataSource.deleteLike: Non-success status code: ${response.statusCode}',
        );
        throw ServerException(
          'Failed to delete like',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        'SocialReelRemoteDataSource.deleteLike: DioException caught: ${e.type}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.deleteLike: DioException message: ${e.message}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.deleteLike: DioException response: ${e.response?.data}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.deleteLike: DioException statusCode: ${e.response?.statusCode}',
      );

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        debugPrint(
          'SocialReelRemoteDataSource.deleteLike: Throwing NetworkException',
        );
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        debugPrint(
          'SocialReelRemoteDataSource.deleteLike: Throwing ServerException',
        );
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelRemoteDataSource.deleteLike: Generic exception caught: $e',
      );
      debugPrint(
        'SocialReelRemoteDataSource.deleteLike: StackTrace: $stackTrace',
      );
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> shareReel({
    required int realPostId,
    required int shareBy,
    required bool status,
    int? shareTo,
  }) async {
    try {
      debugPrint(
        'SocialReelRemoteDataSource.shareReel: Making API call to ${ApiEndpoints.createReelShare}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.shareReel: Request data: Real_Post_id: $realPostId, Share_by: $shareBy, Share_to: $shareTo, Status: $status',
      );

      final requestData = <String, dynamic>{
        'Real_Post_id': realPostId,
        'Share_by': shareBy,
        'Status': status,
      };
      if (shareTo != null) {
        requestData['Share_to'] = shareTo;
      }

      final response = await _dioClient.post(
        ApiEndpoints.createReelShare,
        data: requestData,
      );

      debugPrint(
        'SocialReelRemoteDataSource.shareReel: Response status: ${response.statusCode}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.shareReel: Response data: ${response.data}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            debugPrint(
              'SocialReelRemoteDataSource.shareReel: Success response received',
            );
            return;
          }
        }

        debugPrint(
          'SocialReelRemoteDataSource.shareReel: Invalid response format: $data',
        );
        throw const ServerException('Invalid share reel response format');
      } else {
        debugPrint(
          'SocialReelRemoteDataSource.shareReel: Non-success status code: ${response.statusCode}',
        );
        throw ServerException(
          'Failed to share reel',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        'SocialReelRemoteDataSource.shareReel: DioException caught: ${e.type}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.shareReel: DioException message: ${e.message}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.shareReel: DioException response: ${e.response?.data}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.shareReel: DioException statusCode: ${e.response?.statusCode}',
      );

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        debugPrint(
          'SocialReelRemoteDataSource.shareReel: Throwing NetworkException',
        );
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        debugPrint(
          'SocialReelRemoteDataSource.shareReel: Throwing ServerException',
        );
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelRemoteDataSource.shareReel: Generic exception caught: $e',
      );
      debugPrint(
        'SocialReelRemoteDataSource.shareReel: StackTrace: $stackTrace',
      );
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<CreateReelReportResponseModel> getReelReportById(
    int reelReportsId,
  ) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getReelReportById(reelReportsId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return CreateReelReportResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getReelReportById response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch report status',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel report not found');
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
  Future<void> reportReel(
    int realPostId,
    ReportReelRequestModel request,
  ) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.reportReel(realPostId),
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return;
          }
        }
        return;
      }

      throw ServerException(
        'Failed to report reel',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }
      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<CreateReelReportResponseModel> createReelReport(
    CreateReelReportRequestModel request,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createReelReport,
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return CreateReelReportResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid createReelReport response format',
        );
      }

      throw ServerException(
        'Failed to create reel report',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }
      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> createReelWhyPost(CreateReelWhyPostRequestModel request) async {
    try {
      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: Making API call to ${ApiEndpoints.createReelWhyPost}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: Request data: ${request.toJson()}',
      );

      final response = await _dioClient.post(
        ApiEndpoints.createReelWhyPost,
        data: request.toJson(),
      );

      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: Response status: ${response.statusCode}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: Response data: ${response.data}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            debugPrint(
              'SocialReelRemoteDataSource.createReelWhyPost: Success response received',
            );
            return;
          }
        }

        debugPrint(
          'SocialReelRemoteDataSource.createReelWhyPost: Invalid response format: $data',
        );
        throw const ServerException(
          'Invalid create reel why post response format',
        );
      } else {
        debugPrint(
          'SocialReelRemoteDataSource.createReelWhyPost: Non-success status code: ${response.statusCode}',
        );
        throw ServerException(
          'Failed to create reel why post',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: DioException caught: ${e.type}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: DioException message: ${e.message}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: DioException response: ${e.response?.data}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: DioException statusCode: ${e.response?.statusCode}',
      );

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        debugPrint(
          'SocialReelRemoteDataSource.createReelWhyPost: Throwing NetworkException',
        );
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        debugPrint(
          'SocialReelRemoteDataSource.createReelWhyPost: Throwing ServerException',
        );
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: Generic exception caught: $e',
      );
      debugPrint(
        'SocialReelRemoteDataSource.createReelWhyPost: StackTrace: $stackTrace',
      );
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> createPostToPromote(
    int reelId,
    CreateReelPromoteRequestModel request,
  ) async {
    try {
      final endpoint = ApiEndpoints.createPostToPromote(reelId);
      debugPrint(
        'SocialReelRemoteDataSource.createPostToPromote: Making API call to $endpoint',
      );
      debugPrint(
        'SocialReelRemoteDataSource.createPostToPromote: Request data: ${request.toJson()}',
      );

      final response = await _dioClient.post(endpoint, data: request.toJson());

      debugPrint(
        'SocialReelRemoteDataSource.createPostToPromote: Response status: ${response.statusCode}',
      );
      debugPrint(
        'SocialReelRemoteDataSource.createPostToPromote: Response data: ${response.data}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            debugPrint(
              'SocialReelRemoteDataSource.createPostToPromote: Success response received',
            );
            return;
          }
        }
        throw const ServerException(
          'Invalid create post to promote response format',
        );
      } else {
        throw ServerException(
          'Failed to promote reel',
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
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelRemoteDataSource.createPostToPromote: Exception: $e',
      );
      debugPrint('StackTrace: $stackTrace');
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<StoryResponseModel> getStoriesByAuth() async {
    try {
      debugPrint(
        'SocialReelRemoteDataSource.getStoriesByAuth: Making API call to ${ApiEndpoints.getStoriesByAuth}',
      );

      final response = await _dioClient.get(ApiEndpoints.getStoriesByAuth);

      debugPrint(
        'SocialReelRemoteDataSource.getStoriesByAuth: Response status: ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          debugPrint(
            'SocialReelRemoteDataSource.getStoriesByAuth: Success - found ${(data['data'] as List?)?.length ?? 0} stories',
          );
          return StoryResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid getStoriesByAuth response format');
      } else {
        throw ServerException(
          'Failed to fetch stories by auth',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        'SocialReelRemoteDataSource.getStoriesByAuth: DioException caught: ${e.type}',
      );
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Stories not found');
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
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelRemoteDataSource.getStoriesByAuth: Generic exception caught: $e',
      );
      debugPrint(
        'SocialReelRemoteDataSource.getStoriesByAuth: StackTrace: $stackTrace',
      );
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<StoryResponseModel> getAllStories({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      debugPrint(
        'SocialReelRemoteDataSource.getAllStories: Making API call to ${ApiEndpoints.getAllStories}',
      );

      // GET request with pagination: /api/v2/Story/getAll?page=1&limit=10
      // Authorization header is automatically added by AuthInterceptor
      final response = await _dioClient.get(
        ApiEndpoints.getAllStories,
        queryParameters: {'page': page, 'limit': limit},
      );

      debugPrint(
        'SocialReelRemoteDataSource.getAllStories: Response status: ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          debugPrint(
            'SocialReelRemoteDataSource.getAllStories: Success - found ${(data['data'] as List?)?.length ?? 0} stories',
          );
          return StoryResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid getAllStories response format');
      } else {
        throw ServerException(
          'Failed to fetch all stories',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        'SocialReelRemoteDataSource.getAllStories: DioException caught: ${e.type}',
      );
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Stories not found');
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
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelRemoteDataSource.getAllStories: Generic exception caught: $e',
      );
      debugPrint(
        'SocialReelRemoteDataSource.getAllStories: StackTrace: $stackTrace',
      );
      if (e is ServerException ||
          e is NotFoundException ||
          e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteStory(String id) async {
    try {
      final response = await _dioClient.delete(ApiEndpoints.deleteStory(id));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return;
          }
        }

        throw const ServerException('Invalid delete story response format');
      } else {
        throw ServerException(
          'Failed to delete story',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Story not found');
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
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> giveReelDiamondCountLike(int realPostId) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.giveReelDiamondCountLike(realPostId),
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
          'Invalid give reel diamond count like response format',
        );
      } else {
        throw ServerException(
          'Failed to give reel diamond count like',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel not found');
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
  Future<void> giveReelRoseCountLike(int realPostId) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.giveReelRoseCountLike(realPostId),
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
          'Invalid give reel rose count like response format',
        );
      } else {
        throw ServerException(
          'Failed to give reel rose count like',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel not found');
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
  Future<void> voteOnReel({
    required int realPostId,
    required String option,
    required bool status,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createReelVote,
        data: {
          'Real_Post_id': realPostId,
          'VoteOption': option,
          'Status': status,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else {
        throw ServerException(
          'Failed to vote on post',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reel not found');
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
  Future<ArCategoriesResponseModel> getArCategories({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        '${ApiEndpoints.getArCategories}?page=$page&limit=$limit',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return ArCategoriesResponseModel.fromJson(data);
          }
        }

        throw const ServerException('Invalid AR categories response format');
      } else {
        throw ServerException(
          'Failed to get AR categories',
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
  Future<ArObjectsResponseModel> getArObjectsByCategory(
    int categoryId, {
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getArObjectsByCategory(categoryId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return ArObjectsResponseModel.fromJson(data);
          }
        }

        throw const ServerException('Invalid AR objects response format');
      } else {
        throw ServerException(
          'Failed to get AR objects',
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
  Future<ArObjectsResponseModel> getAllArObjects({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getAllArObjects,
        queryParameters: {'page': page, 'limit': limit},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // Expecting standard backend format: { success, message, data, ... }
        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            return ArObjectsResponseModel.fromJson(data);
          }
        }

        throw const ServerException('Invalid all AR objects response format');
      } else {
        throw ServerException(
          'Failed to get all AR objects',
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
}
