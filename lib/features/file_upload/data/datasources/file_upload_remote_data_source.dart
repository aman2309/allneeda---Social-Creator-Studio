import '../models/uploaded_file_model.dart';

/// Remote data source contract for file uploads
abstract class FileUploadRemoteDataSource {
  Future<UploadedFileModel> uploadFile(
    String filePath, {
    void Function(int percent)? onProgress,
  });
}


