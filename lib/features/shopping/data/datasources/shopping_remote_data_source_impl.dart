import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/shopping_item_model.dart';
import 'shopping_remote_data_source.dart';

/// Shopping remote data source implementation
class ShoppingRemoteDataSourceImpl implements ShoppingRemoteDataSource {
  ShoppingRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<ShoppingItemModel>> getShoppingItems() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.shoppingItems);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? [];
          return items.map((item) => ShoppingItemModel.fromJson(item as Map<String, dynamic>)).toList();
        } else if (data is List) {
          return data.map((item) => ShoppingItemModel.fromJson(item as Map<String, dynamic>)).toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException('Failed to fetch shopping items', statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Shopping items not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ?? e.message ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException || e is NotFoundException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<ShoppingItemModel> getShoppingItemById(String id) async {
    try {
      final response = await _dioClient.get(ApiEndpoints.shoppingItemById(id));
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ShoppingItemModel.fromJson(data['data'] as Map<String, dynamic>);
        } else if (data is Map<String, dynamic>) {
          return ShoppingItemModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException('Failed to fetch shopping item', statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Shopping item not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ?? e.message ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException || e is NotFoundException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<ShoppingItemModel>> getShoppingItemsByCategory(String category) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.shoppingItems,
        queryParameters: {'category': category},
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? [];
          return items.map((item) => ShoppingItemModel.fromJson(item as Map<String, dynamic>)).toList();
        } else if (data is List) {
          return data.map((item) => ShoppingItemModel.fromJson(item as Map<String, dynamic>)).toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException('Failed to fetch shopping items by category', statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Shopping items not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ?? e.message ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException || e is NotFoundException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<ShoppingItemModel>> getItemsByCategoryId({
    int categoryId = 0,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
        'item_Category_id': categoryId,
      };

      final response = await _dioClient.get(
        ApiEndpoints.getAllItems,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? [];
          return items
              .map((item) => ShoppingItemModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch items by category',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Items not found');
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
  Future<List<ShoppingItemModel>> getTodayDealsItems({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      final response = await _dioClient.get(
        ApiEndpoints.getAllTodayDealsItems,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? [];
          return items
              .map((item) => ShoppingItemModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch today deals items',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Today deals items not found');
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
  Future<List<ShoppingItemModel>> getHotDealsItems({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      final response = await _dioClient.get(
        ApiEndpoints.getAllHotDealsItems,
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? [];
          return items
              .map((item) => ShoppingItemModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch hot deals items',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Hot deals items not found');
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

