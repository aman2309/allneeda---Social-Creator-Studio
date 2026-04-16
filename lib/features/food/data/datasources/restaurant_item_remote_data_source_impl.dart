import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/restaurant_item_model.dart';
import 'restaurant_item_remote_data_source.dart';

/// Restaurant item remote data source implementation
class RestaurantItemRemoteDataSourceImpl
    implements RestaurantItemRemoteDataSource {
  RestaurantItemRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<RestaurantItemModel>> getRestaurantItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
    int? rating,
    String? deliveryTime,
    double? unitPrice,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      
      if (rating != null) queryParameters['rating'] = rating;
      if (deliveryTime != null && deliveryTime.isNotEmpty) {
        queryParameters['DeliveryTime'] = deliveryTime;
      }
      if (unitPrice != null) queryParameters['unitPrice'] = unitPrice;
      
      final response = await _dioClient.get(
        ApiEndpoints.getRestaurantItemsByCategory(categoryId),
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? [];
          try {
            return items
                .map((item) {
                  if (item is Map<String, dynamic>) {
                    return RestaurantItemModel.fromJson(item);
                  }
                  throw const ServerException('Invalid item format in response');
                })
                .toList();
          } catch (e) {
            throw ServerException(
              'Error parsing restaurant items: ${e.toString()}',
            );
          }
        } else if (data is List) {
          try {
            return data
                .map((item) {
                  if (item is Map<String, dynamic>) {
                    return RestaurantItemModel.fromJson(item);
                  }
                  throw const ServerException('Invalid item format in response');
                })
                .toList();
          } catch (e) {
            throw ServerException(
              'Error parsing restaurant items: ${e.toString()}',
            );
          }
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch restaurant items',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Restaurant items not found');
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
  Future<List<RestaurantItemModel>> searchRestaurantItems({
    required String searchQuery,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.searchRestaurantItems,
        queryParameters: {
          'search': searchQuery,
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? [];
          try {
            return items
                .map((item) {
                  if (item is Map<String, dynamic>) {
                    return RestaurantItemModel.fromJson(item);
                  }
                  throw const ServerException('Invalid item format in response');
                })
                .toList();
          } catch (e) {
            throw ServerException(
              'Error parsing restaurant items: ${e.toString()}',
            );
          }
        } else if (data is List) {
          try {
            return data
                .map((item) {
                  if (item is Map<String, dynamic>) {
                    return RestaurantItemModel.fromJson(item);
                  }
                  throw const ServerException('Invalid item format in response');
                })
                .toList();
          } catch (e) {
            throw ServerException(
              'Error parsing restaurant items: ${e.toString()}',
            );
          }
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to search restaurant items',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Restaurant items not found');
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
  Future<List<RestaurantItemModel>> getRestaurantItemsWithFilters({
    int? minRating,
    int? maxPrice,
    bool? deliveryUnder30,
    String? sortOrder,
    String? itemType,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (minRating != null) queryParameters['minRating'] = minRating;
      if (maxPrice != null) queryParameters['maxPrice'] = maxPrice;
      if (deliveryUnder30 != null) {
        queryParameters['deliveryUnder30'] = deliveryUnder30;
      }
      if (sortOrder != null) queryParameters['sortOrder'] = sortOrder;
      if (itemType != null) queryParameters['item_type_id'] = itemType;

      final response = await _dioClient.get(
        ApiEndpoints.getAllRestaurantItems,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? [];
          try {
            return items
                .map((item) {
                  if (item is Map<String, dynamic>) {
                    return RestaurantItemModel.fromJson(item);
                  }
                  throw const ServerException('Invalid item format in response');
                })
                .toList();
          } catch (e) {
            throw ServerException(
              'Error parsing restaurant items: ${e.toString()}',
            );
          }
        } else if (data is List) {
          try {
            return data
                .map((item) {
                  if (item is Map<String, dynamic>) {
                    return RestaurantItemModel.fromJson(item);
                  }
                  throw const ServerException('Invalid item format in response');
                })
                .toList();
          } catch (e) {
            throw ServerException(
              'Error parsing restaurant items: ${e.toString()}',
            );
          }
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch filtered restaurant items',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Restaurant items not found');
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

