import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/favorite_model.dart';
import 'favorite_remote_data_source.dart';

class FavoriteRemoteDataSourceImpl implements FavoriteRemoteDataSource {
  FavoriteRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<FavoriteModel> createFavorite({
    required String itemId,
    required bool status,
  }) async {
    try {
      final requestBody = {
        'Item_id': itemId,
        'Status': status,
      };

      final response = await _dioClient.post(
        ApiEndpoints.createFavorite,
        data: requestBody,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          // Handle different response formats
          if (data['success'] == true && data['data'] != null) {
            return FavoriteModel.fromJson(data);
          } else if (data['Item_id'] != null || data['itemId'] != null) {
            // Direct response format
            return FavoriteModel.fromJson(data);
          } else {
            throw const ServerException('Invalid favorite response format');
          }
        }

        throw const ServerException('Invalid favorite response format');
      } else {
        throw ServerException(
          'Failed to create favorite',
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
              e.response?.data?['error'] as String? ??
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
  Future<List<FavoriteModel>> getFavoritesByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getFavoritesByAuth,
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
                  FavoriteModel.fromJson(item as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          return data
              .map((item) =>
                  FavoriteModel.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        throw const ServerException('Invalid favorites response format');
      } else {
        throw ServerException(
          'Failed to fetch favorites',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Favorites not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.response?.data?['error'] as String? ??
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
  Future<void> deleteFavorite(String favoriteId) async {
    try {
      final response = await _dioClient.delete(
        ApiEndpoints.deleteFavorite(favoriteId),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      } else {
        throw ServerException(
          'Failed to delete favorite',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Favorite not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.response?.data?['error'] as String? ??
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

