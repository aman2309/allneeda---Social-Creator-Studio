import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/restaurant_item_category_model.dart';
import 'restaurant_item_category_remote_data_source.dart';

/// Restaurant item category remote data source implementation
class RestaurantItemCategoryRemoteDataSourceImpl
    implements RestaurantItemCategoryRemoteDataSource {
  RestaurantItemCategoryRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<RestaurantItemCategoryModel>> getAllRestaurantItemCategories({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getAllRestaurantItemCategories,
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
              .map((item) => RestaurantItemCategoryModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          return data
              .map((item) => RestaurantItemCategoryModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch restaurant item categories',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException(
            'Restaurant item categories not found');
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<RestaurantItemCategoryModel> getRestaurantItemCategoryById(
    int categoryId,
  ) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getRestaurantItemCategoryById(categoryId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final categoryData = data['data'] as Map<String, dynamic>;
          return RestaurantItemCategoryModel.fromJson(categoryData);
        } else if (data is Map<String, dynamic>) {
          return RestaurantItemCategoryModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch restaurant item category',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Restaurant item category not found');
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }
}

