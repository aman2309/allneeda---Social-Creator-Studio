import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/catering_event_model.dart';
import '../models/create_catering_event_request.dart';
import 'catering_event_remote_data_source.dart';

/// Catering event remote data source implementation
class CateringEventRemoteDataSourceImpl
    implements CateringEventRemoteDataSource {
  CateringEventRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<CateringEventModel> createCateringEvent(
    CreateCateringEventRequest request,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createCateringEvent,
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          // Check if response has a 'data' field
          if (data.containsKey('data') &&
              data['data'] is Map<String, dynamic>) {
            return CateringEventModel.fromJson(
              data['data'] as Map<String, dynamic>,
            );
          }
          // Otherwise parse the response directly
          return CateringEventModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to create catering event',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException(
          'Create catering event endpoint not found',
        );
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

