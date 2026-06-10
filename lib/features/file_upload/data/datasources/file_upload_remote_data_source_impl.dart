import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/uploaded_file_model.dart';
import 'file_upload_remote_data_source.dart';

class FileUploadRemoteDataSourceImpl implements FileUploadRemoteDataSource {
  FileUploadRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<UploadedFileModel> uploadFile(
    String filePath, {
    void Function(int percent)? onProgress,
  }) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw const ServerException('Selected file does not exist');
      }

      final fileName = file.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await _dioClient.post(
        ApiEndpoints.uploadFile,
        data: formData,
        onSendProgress: onProgress != null
            ? (sent, total) {
                if (total > 0) {
                  onProgress(((sent / total) * 100).round().clamp(0, 100));
                }
              }
            : null,
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          'Failed to upload file',
          statusCode: response.statusCode,
        );
      }

      final responseData = response.data;
      if (responseData is! Map<String, dynamic>) {
        throw const ServerException('Invalid upload response format');
      }

      final data = responseData['data'];
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Upload response data is missing');
      }

      return UploadedFileModel.fromJson(data);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }

      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Failed to upload file',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }
}
