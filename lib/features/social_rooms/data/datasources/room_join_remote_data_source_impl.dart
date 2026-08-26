import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/room_join_model.dart';
import 'room_join_remote_data_source.dart';

/// Room join remote data source implementation
class RoomJoinRemoteDataSourceImpl implements RoomJoinRemoteDataSource {
  RoomJoinRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<RoomJoinModel> createRoomJoin(RoomJoinModel request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createRoomJoin,
        data: request.toCreateRequest(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          // Handle both direct data and nested data structure
          if (data['success'] == true && data['data'] != null) {
            return RoomJoinModel.fromJson(data['data'] as Map<String, dynamic>);
          }
          return RoomJoinModel.fromJson(data);
        }
        throw const ServerException('Invalid createRoomJoin response format');
      } else {
        throw ServerException(
          'Failed to create room join',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Failed to create room join');
      } else if (e.response?.statusCode == 400 ||
          e.response?.statusCode == 422) {
        // Handle validation errors
        final errorMessage =
            e.response?.data?['message'] as String? ??
            e.response?.data?['error'] as String? ??
            'Validation error occurred';
        throw ValidationException(errorMessage);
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
          e is NetworkException ||
          e is ValidationException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }
}
