import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import 'user_password_remote_data_source.dart';

/// User password remote data source implementation
class UserPasswordRemoteDataSourceImpl implements UserPasswordRemoteDataSource {
  UserPasswordRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.changePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          response.data?['message'] as String? ?? 'Failed to change password',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400 || e.response?.statusCode == 401) {
        final message = e.response?.data?['message'] as String?;
        throw ServerException(
          message ?? 'Invalid current password',
          statusCode: e.response?.statusCode,
        );
      }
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
    }
  }
}
