import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/grocery_item_model.dart';
import 'grocery_item_remote_data_source.dart';

/// Grocery item remote data source implementation
class GroceryItemRemoteDataSourceImpl implements GroceryItemRemoteDataSource {
  GroceryItemRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<GroceryItemModel>> getGroceryItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getGroceryItemsByCategory(categoryId),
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
              .map((item) => GroceryItemModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          return data
              .map((item) => GroceryItemModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch grocery items',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Grocery items not found');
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

