import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/catering_event.dart';
import '../../domain/repositories/catering_event_repository.dart';
import '../datasources/catering_event_remote_data_source.dart';
import '../models/create_catering_event_request.dart';

/// Catering event repository implementation
class CateringEventRepositoryImpl implements CateringEventRepository {
  CateringEventRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final CateringEventRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, CateringEvent>> createCateringEvent(
    CreateCateringEventRequest request,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final event = await remoteDataSource.createCateringEvent(request);
        return Right(event.toEntity());
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: 'Unexpected error: ${e.toString()}'));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}

