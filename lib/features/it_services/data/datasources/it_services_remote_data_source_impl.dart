import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/it_service_model.dart';
import 'it_services_remote_data_source.dart';

/// IT services remote data source implementation
class ItServicesRemoteDataSourceImpl implements ItServicesRemoteDataSource {
  ItServicesRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<ItServiceModel>> getItServices() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.itServices);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? [];
          return items.map((item) => ItServiceModel.fromJson(item as Map<String, dynamic>)).toList();
        } else if (data is List) {
          return data.map((item) => ItServiceModel.fromJson(item as Map<String, dynamic>)).toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException('Failed to fetch IT services', statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('IT services not found');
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
  Future<ItServiceModel> getItServiceById(String id) async {
    try {
      final response = await _dioClient.get(ApiEndpoints.itServiceById(id));
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return ItServiceModel.fromJson(data['data'] as Map<String, dynamic>);
        } else if (data is Map<String, dynamic>) {
          return ItServiceModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException('Failed to fetch IT service', statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('IT service not found');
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
  Future<List<ItServiceModel>> getItServicesByCategory(String category) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.itServices,
        queryParameters: {'category': category},
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          final items = data['data'] as List<dynamic>? ?? data['items'] as List<dynamic>? ?? [];
          return items.map((item) => ItServiceModel.fromJson(item as Map<String, dynamic>)).toList();
        } else if (data is List) {
          return data.map((item) => ItServiceModel.fromJson(item as Map<String, dynamic>)).toList();
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException('Failed to fetch IT services by category', statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('IT services not found');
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

