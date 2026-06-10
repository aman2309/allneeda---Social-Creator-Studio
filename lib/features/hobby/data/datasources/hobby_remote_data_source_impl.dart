import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/hobby_model.dart';
import 'hobby_remote_data_source.dart';

/// Hobby remote data source implementation
class HobbyRemoteDataSourceImpl implements HobbyRemoteDataSource {
  HobbyRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<HobbyModel>> getAllHobbies() async {
    try {
      final response = await _dioClient.get(ApiEndpoints.getAllHobbies);

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>?;
        if (data == null) return [];
        final list = data['data'] as List<dynamic>?;
        if (list == null) return [];
        return list
            .map((e) => HobbyModel.fromJson(e as Map<String, dynamic>))
            .where((h) => h.status && h.name.isNotEmpty)
            .toList();
      }
      throw ServerException(
        'Failed to get hobbies',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Hobbies endpoint not found');
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }
      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
