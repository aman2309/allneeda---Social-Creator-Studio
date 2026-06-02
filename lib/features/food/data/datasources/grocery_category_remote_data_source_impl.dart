import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/grocery_category_model.dart';
import 'grocery_category_remote_data_source.dart';

/// Grocery category remote data source implementation
class GroceryCategoryRemoteDataSourceImpl
    implements GroceryCategoryRemoteDataSource {
  GroceryCategoryRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<GroceryCategoryModel>> getGroceryCategories({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getGroceryCategories,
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
              .map((item) => GroceryCategoryModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
        } else if (data is List) {
          return data
              .map((item) => GroceryCategoryModel.fromJson(
                  item as Map<String, dynamic>))
              .toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch grocery categories',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Grocery categories not found');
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

