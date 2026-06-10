import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/room_sub_category_response_model.dart';
import 'room_sub_category_remote_data_source.dart';

/// Remote data source implementation for room sub categories
class RoomSubCategoryRemoteDataSourceImpl
    implements RoomSubCategoryRemoteDataSource {
  RoomSubCategoryRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<RoomSubCategoryResponseModel> getAllRoomSubCategories({
    required int roomCategoriesId,
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'Room_Categories_id': roomCategoriesId,
        'page': page,
        'limit': limit,
        'search': search,
        'status': status,
        'sortBy': sortBy,
        'sortOrder': sortOrder,
      };

      final response = await _dioClient.get(
        ApiEndpoints.getAllRoomSubCategories(roomCategoriesId),
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return RoomSubCategoryResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getAllRoomSubCategories response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch room sub categories',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Room sub categories not found');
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
