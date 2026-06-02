import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/food_item_model.dart';
import 'food_remote_data_source.dart';

/// Food remote data source implementation
class FoodRemoteDataSourceImpl implements FoodRemoteDataSource {
  FoodRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<FoodItemModel>> getFoodItems() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.foodItems);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? [];
          return items.map((item) => FoodItemModel.fromJson(item as Map<String, dynamic>)).toList();
        } else if (data is List) {
          return data.map((item) => FoodItemModel.fromJson(item as Map<String, dynamic>)).toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException('Failed to fetch food items', statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Food items not found');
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
  Future<FoodItemModel> getFoodItemById(String id) async {
    try {
      final response = await _dioClient.get(ApiEndpoints.foodItemById(id));
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return FoodItemModel.fromJson(data['data'] as Map<String, dynamic>);
        } else if (data is Map<String, dynamic>) {
          return FoodItemModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException('Failed to fetch food item', statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Food item not found');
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
  Future<List<FoodItemModel>> getFoodItemsByCategory(String category) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.foodItems,
        queryParameters: {'category': category},
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? [];
          return items.map((item) => FoodItemModel.fromJson(item as Map<String, dynamic>)).toList();
        } else if (data is List) {
          return data.map((item) => FoodItemModel.fromJson(item as Map<String, dynamic>)).toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException('Failed to fetch food items by category', statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Food items not found');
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
}

