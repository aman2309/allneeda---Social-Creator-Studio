import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/create_room_request_model.dart';
import '../models/create_room_response_model.dart';
import '../models/room_response_model.dart';
import 'room_remote_data_source.dart';

/// Remote data source implementation for rooms
class RoomRemoteDataSourceImpl implements RoomRemoteDataSource {
  RoomRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<RoomResponseModel> getRoomsByCategoryId({
    required int categoryId,
    int page = 1,
    int limit = 10,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getRoomsByCategoryId(categoryId),
        queryParameters: {
          'page': page,
          'limit': limit,
          'status': status,
          'sortBy': sortBy,
          'sortOrder': sortOrder,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return RoomResponseModel.fromJson(data);
        }
        throw const ServerException(
          'Invalid getRoomsByCategoryId response format',
        );
      } else {
        throw ServerException(
          'Failed to fetch rooms',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Rooms not found');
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
  Future<RoomResponseModel> getRoomsByAuth({
    int page = 1,
    int limit = 10,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getRoomsByAuth,
        queryParameters: {
          'page': page,
          'limit': limit,
          'status': status,
          'sortBy': sortBy,
          'sortOrder': sortOrder,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return RoomResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid getRoomsByAuth response format');
      } else {
        throw ServerException(
          'Failed to fetch rooms by auth',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Rooms not found');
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
  Future<RoomResponseModel> getAllRooms({
    int page = 1,
    int limit = 10,
    String? search,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int? createdBy,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        'status': status,
        'sortBy': sortBy,
        'sortOrder': sortOrder,
      };
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (createdBy != null) {
        queryParams['createdBy'] = createdBy;
      }

      final response = await _dioClient.get(
        ApiEndpoints.getAllRooms,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return RoomResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid getAllRooms response format');
      } else {
        throw ServerException(
          'Failed to fetch all rooms',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Rooms not found');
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
  Future<CreateRoomResponseModel> createRoom(
    CreateRoomRequestModel request,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createRoom,
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return CreateRoomResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid createRoom response format');
      } else {
        throw ServerException(
          'Failed to create room',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Failed to create room');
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
