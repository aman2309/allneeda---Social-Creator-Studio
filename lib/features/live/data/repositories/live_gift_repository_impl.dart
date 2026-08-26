import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../datasources/live_gift_remote_datasource.dart';
import '../models/live_goal_request.dart';
import '../../domain/repositories/live_gift_repository.dart';
import '../../domain/entities/live_gift.dart';
import '../../domain/entities/live_goal.dart';

class LiveGiftRepositoryImpl implements LiveGiftRepository {
  LiveGiftRepositoryImpl(this.remote);

  final LiveGiftRemoteDataSource remote;

  @override
  Future<Either<Failure, List<LiveGift>>> getAllGifts(
    GetAllLiveGiftsParams params,
  ) async {
    try {
      final result = await remote.getAllGifts(
        page: params.page,
        limit: params.limit,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, LiveGoal?>> getGoal(String liveId) async {
    try {
      final result = await remote.getGoal(liveId);

      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, LiveGoal>> createGoal(
    CreateLiveGoalParams params,
  ) async {
    try {
      final result = await remote.createGoal(
        liveId: params.liveId,
        request: LiveGoalRequest(
          giftId: params.giftId,
          description: params.description,
          targetQuantity: params.targetQuantity,
          autoAddToFutureLives: params.autoAddToFutureLives,
        ),
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, LiveGoal>> updateGoal(
    UpdateLiveGoalParams params,
  ) async {
    try {
      final result = await remote.updateGoal(
        liveId: params.liveId,
        request: LiveGoalRequest(
          giftId: params.giftId,
          description: params.description,
          targetQuantity: params.targetQuantity,
          autoAddToFutureLives: params.autoAddToFutureLives,
        ),
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteGoal(String liveId) async {
    try {
      await remote.deleteGoal(liveId);

      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    }
  }
}
