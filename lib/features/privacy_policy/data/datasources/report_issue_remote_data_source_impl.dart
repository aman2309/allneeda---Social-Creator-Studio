import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/report_issue_model.dart';
import 'report_issue_remote_data_source.dart';

/// Report Issue remote data source implementation
class ReportIssueRemoteDataSourceImpl implements ReportIssueRemoteDataSource {
  ReportIssueRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<ReportIssueResponseModel> reportIssue(
    ReportIssueModel reportIssue,
  ) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.reportIssue,
        data: reportIssue.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return ReportIssueResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to report issue',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Report issue endpoint not found');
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
