import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/it_service.dart';
import '../../domain/repositories/it_services_repository.dart';
import '../datasources/it_services_remote_data_source.dart';
import '../datasources/it_services_local_data_source.dart';

/// IT services repository implementation
class ItServicesRepositoryImpl implements ItServicesRepository {
  ItServicesRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  final ItServicesRemoteDataSource remoteDataSource;
  final ItServicesLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<ItService>>> getItServices() async {
    if (await networkInfo.isConnected) {
      try {
        final services = await remoteDataSource.getItServices();
        await localDataSource.cacheItServices(services);
        return Right(services);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      try {
        final cachedServices = await localDataSource.getCachedItServices();
        return Right(cachedServices);
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      } catch (e) {
        return Left(NetworkFailure(message: 'No internet connection and no cached data available'));
      }
    }
  }

  @override
  Future<Either<Failure, ItService>> getItServiceById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final service = await remoteDataSource.getItServiceById(id);
        return Right(service);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<ItService>>> getItServicesByCategory(
    String category,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final services = await remoteDataSource.getItServicesByCategory(category);
        return Right(services);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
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

