import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/dashboard_service_model.dart';
import 'services_remote_data_source.dart';

/// Remote data source implementation for dashboard services
class ServicesRemoteDataSourceImpl implements ServicesRemoteDataSource {
  ServicesRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<DashboardServiceModel>> getServices() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.services);

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? [];
          return items
              .map(
                (item) =>
                    DashboardServiceModel.fromJson(item as Map<String, dynamic>),
              )
              .toList();
        } else if (data is List) {
          return data
              .map(
                (item) =>
                    DashboardServiceModel.fromJson(item as Map<String, dynamic>),
              )
              .toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch services',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Services not found');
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


