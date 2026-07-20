import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/help_feedback_model.dart';
import 'help_feedback_remote_data_source.dart';

/// Help feedback remote data source implementation
class HelpFeedbackRemoteDataSourceImpl implements HelpFeedbackRemoteDataSource {
  HelpFeedbackRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<HelpFeedbackModel> submitFeedback({
    required String title,
    required String description,
    String? screenshotsOrRecording,
    bool status = true,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createHelpFeedback,
        data: {
          'title': title,
          'Description': description,
          if (screenshotsOrRecording != null)
            'ScreenshotsorRecording': screenshotsOrRecording,
          'Status': status,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          // Check if response has a 'data' field
          if (data.containsKey('data') &&
              data['data'] is Map<String, dynamic>) {
            return HelpFeedbackModel.fromJson(
              data['data'] as Map<String, dynamic>,
            );
          }
          // Otherwise parse the response directly
          return HelpFeedbackModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to submit feedback',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Submit feedback endpoint not found');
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
