import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/uploaded_file.dart';
import '../repositories/file_upload_repository.dart';

/// Use case for uploading a file and getting its remote URL
class UploadFile {
  const UploadFile(this._repository);

  final FileUploadRepository _repository;

  Future<Either<Failure, UploadedFile>> call(
    String filePath, {
    void Function(int percent)? onProgress,
  }) {
    return _repository.uploadFile(filePath, onProgress: onProgress);
  }
}


