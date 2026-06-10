import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/uploaded_file.dart';
import '../../domain/repositories/file_upload_repository.dart';
import '../datasources/file_upload_remote_data_source.dart';

class FileUploadRepositoryImpl implements FileUploadRepository {
  FileUploadRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final FileUploadRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, UploadedFile>> uploadFile(
    String filePath, {
    void Function(int percent)? onProgress,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.uploadFile(
          filePath,
          onProgress: onProgress,
        );
        return Right(result);
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return const Left(
        NetworkFailure(message: 'No internet connection'),
      );
    }
  }
}


