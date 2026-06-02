import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/social_profile_model.dart';
import 'social_profile_remote_data_source.dart';

/// Social profile remote data source implementation
class SocialProfileRemoteDataSourceImpl
    implements SocialProfileRemoteDataSource {
  SocialProfileRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<SocialProfileResponseModel> createProfile(
    SocialProfileModel profile,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createProfile,
        data: profile.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          return SocialProfileResponseModel.fromJson(data);
        }

        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to create social profile',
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
  Future<ProfilePageListResultModel> getAllProfilePages({
    required int userId,
    int page = 1,
    int limit = 50,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    String? pageType,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
        'search': search,
        'status': status,
        'user_id': userId,
        'sortBy': sortBy,
        'sortOrder': sortOrder,
      };
      if (pageType != null && pageType.isNotEmpty) {
        queryParameters['PageType'] = pageType;
      }

      final response = await _dioClient.get(
        ApiEndpoints.getAllProfilePages,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return ProfilePageListResultModel.fromJson(
          response.data as Map<String, dynamic>,
        );
      }

      throw ServerException(
        'Failed to load profile pages',
        statusCode: response.statusCode,
      );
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

