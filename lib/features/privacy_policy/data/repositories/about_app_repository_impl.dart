import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/about_app.dart';
import '../../domain/repositories/about_app_repository.dart';
import '../datasources/about_app_remote_data_source.dart';

/// About App repository implementation
class AboutAppRepositoryImpl implements AboutAppRepository {
  AboutAppRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final AboutAppRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<AboutApp>>> getAboutApps({
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final aboutApps = await remoteDataSource.getAboutApps(
          page: page,
          limit: limit,
        );
        return Right(aboutApps);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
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
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
