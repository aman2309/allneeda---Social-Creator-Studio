import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/profile_setting_model.dart';
import 'profile_setting_remote_data_source.dart';

/// Profile settings remote data source implementation
class ProfileSettingRemoteDataSourceImpl
    implements ProfileSettingRemoteDataSource {
  ProfileSettingRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<ProfileSettingModel> getProfileSettingByAuth() async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getProfileSettingByAuth,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['success'] == true && data['data'] != null) {
            return ProfileSettingModel.fromJson(
              data['data'] as Map<String, dynamic>,
            );
          } else if (data['success'] == true) {
            return ProfileSettingModel.fromJson(data);
          } else {
            return ProfileSettingModel.fromJson(data);
          }
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch profile setting',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Profile setting not found');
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
  Future<ProfileSettingModel> createProfileSetting(
    ProfileSettingModel profileSetting,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createProfileSetting,
        data: profileSetting.toJson(includeUserId: true),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['success'] == true && data['data'] != null) {
            return ProfileSettingModel.fromJson(
              data['data'] as Map<String, dynamic>,
            );
          } else if (data['success'] == true) {
            return ProfileSettingModel.fromJson(data);
          } else {
            return ProfileSettingModel.fromJson(data);
          }
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to create profile setting',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Profile setting endpoint not found');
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
  Future<ProfileSettingModel> updateProfileSetting(
    int userId,
    ProfileSettingModel profileSetting,
  ) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.updateProfileSetting(userId),
        data: profileSetting.toJson(includeUserId: false),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['success'] == true && data['data'] != null) {
            return ProfileSettingModel.fromJson(
              data['data'] as Map<String, dynamic>,
            );
          } else if (data['success'] == true) {
            return ProfileSettingModel.fromJson(data);
          } else {
            return ProfileSettingModel.fromJson(data);
          }
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to update profile setting',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Profile setting not found');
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

