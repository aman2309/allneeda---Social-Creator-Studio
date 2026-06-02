import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_address_model.dart';
import 'user_address_remote_data_source.dart';

/// User addresses remote data source implementation
class UserAddressRemoteDataSourceImpl
    implements UserAddressRemoteDataSource {
  UserAddressRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<UserAddressModel>> getUserAddressesByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getUserAddressesByAuth,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? [];
          return items
              .map((item) =>
                  UserAddressModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch user addresses',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User addresses not found');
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
  Future<UserAddressModel> createUserAddress(Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createUserAddress,
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data;
        if (responseData is Map<String, dynamic> &&
            responseData['success'] == true) {
          final addressData = responseData['data'] as Map<String, dynamic>;
          return UserAddressModel.fromJson(addressData);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to create user address',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User address not found');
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
  Future<UserAddressModel> updateUserAddress({
    required int addressId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.updateUserAddress(addressId),
        data: data,
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData is Map<String, dynamic> &&
            responseData['success'] == true) {
          final addressData = responseData['data'] as Map<String, dynamic>;
          return UserAddressModel.fromJson(addressData);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to update user address',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User address not found');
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
  Future<void> deleteUserAddress(int addressId) async {
    try {
      final response = await _dioClient.delete(
        ApiEndpoints.deleteUserAddress(addressId),
      );

      if (response.statusCode != 200) {
        throw ServerException(
          'Failed to delete user address',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('User address not found');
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



