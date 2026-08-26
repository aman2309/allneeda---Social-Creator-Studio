import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import 'user_block_remote_data_source.dart';

/// User block remote data source implementation
class UserBlockRemoteDataSourceImpl implements UserBlockRemoteDataSource {
  UserBlockRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<void> blockUser(String userId) async {
    try {
      final response = await _dioClient.post(ApiEndpoints.blockUser(userId));
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          'Failed to block user',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleDioError(e, 'block user');
    }
  }

  @override
  Future<void> unblockUser(String userId) async {
    try {
      final response = await _dioClient.post(ApiEndpoints.unblockUser(userId));
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          'Failed to unblock user',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleDioError(e, 'unblock user');
    }
  }

  @override
  Future<void> hideUser(String userId) async {
    try {
      final response = await _dioClient.post(ApiEndpoints.hideUser(userId));
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          'Failed to hide user',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleDioError(e, 'hide user');
    }
  }

  @override
  Future<void> unhideUser(String userId) async {
    try {
      final response = await _dioClient.post(ApiEndpoints.unhideUser(userId));
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          'Failed to unhide user',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleDioError(e, 'unhide user');
    }
  }

  @override
  Future<List<String>> getBlockedUsers() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.getBlockedUsers);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final list = data['data'] as List<dynamic>?;
          if (list == null) return [];
          return list
              .map((e) {
                if (e is Map<String, dynamic>) {
                  final id = e['user_id'] ?? e['userId'] ?? e['_id'] ?? e['id'];
                  return id?.toString() ?? '';
                }
                return e.toString();
              })
              .where((s) => s.isNotEmpty)
              .toList();
        }
        return [];
      }
      throw ServerException(
        'Failed to get blocked users',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      _handleDioError(e, 'get blocked users');
    }
  }

  Never _handleDioError(DioException e, String operation) {
    if (e.response?.statusCode == 404) {
      throw NotFoundException('$operation endpoint not found');
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      throw NetworkException(e.message ?? 'Network error occurred');
    }
    final responseData = e.response?.data;
    final message = responseData is Map<String, dynamic>
        ? responseData['message'] as String?
        : responseData?.toString();
    throw ServerException(
      message ?? 'Server error occurred',
      statusCode: e.response?.statusCode,
    );
  }
}
