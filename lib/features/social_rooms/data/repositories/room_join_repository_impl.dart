import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/room_join.dart';
import '../../domain/repositories/room_join_repository.dart';
import '../datasources/room_join_remote_data_source.dart';
import '../models/room_join_model.dart';

/// Room join repository implementation
class RoomJoinRepositoryImpl implements RoomJoinRepository {
  RoomJoinRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final RoomJoinRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, RoomJoin>> createRoomJoin({
    required int roomId,
    required int joinBy,
    bool status = true,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final request = RoomJoinModel(
          roomId: roomId,
          joinBy: joinBy,
          status: status,
        );

        final result = await remoteDataSource.createRoomJoin(request);
        return Right(result);
      } on ValidationException catch (e) {
        return Left(ValidationFailure(message: e.message));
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
