import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/uploaded_file.dart';

/// Repository contract for file uploads
abstract class FileUploadRepository {
  Future<Either<Failure, UploadedFile>> uploadFile(
    String filePath, {
    void Function(int percent)? onProgress,
  });
}


