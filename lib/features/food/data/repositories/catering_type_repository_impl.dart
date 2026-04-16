import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/catering_type.dart';
import '../../domain/repositories/catering_type_repository.dart';
import '../datasources/catering_type_remote_data_source.dart';

/// Catering type repository implementation
class CateringTypeRepositoryImpl implements CateringTypeRepository {
  CateringTypeRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final CateringTypeRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<CateringType>>> getCateringTypes({
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final cateringTypes = await remoteDataSource.getCateringTypes(
          page: page,
          limit: limit,
        );
        return Right(cateringTypes);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
            ServerFailure(message: e.message, statusCode: e.statusCode));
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

