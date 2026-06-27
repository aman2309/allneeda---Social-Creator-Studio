import 'package:dartz/dartz.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_gift_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_goal_model.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';


import '../../../../core/data/remote/live/live_gift_remote_datasource.dart';

import '../../domain/repositories/live_gift_repository.dart';

class LiveGiftRepositoryImpl
    implements LiveGiftRepository {
  LiveGiftRepositoryImpl(
      this.remote,
      );

  final LiveGiftRemoteDataSource remote;

  @override
  Future<Either<Failure, List<LiveGiftModel>>> getAllGifts(
      GetAllLiveGiftsParams params,
      ) async {
    try {
      final result = await remote.getAllGifts(
        page: params.page,
        limit: params.limit,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on NetworkException catch (e) {
      return Left(
        NetworkFailure(
          message: e.message,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, LiveGoalModel?>>
  getGoal(
      String liveId,
      ) async {
    try {
      final result = await remote.getGoal(liveId);

      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(message:e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message:e.message));
    }
  }

  @override
  Future<Either<Failure, LiveGoalModel>> createGoal(
      CreateLiveGoalParams params,
      ) async {
    try {
      final result = await remote.createGoal(
        liveId: params.liveId,
        request: params.request,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on NetworkException catch (e) {
      return Left(
        NetworkFailure(
          message: e.message,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, LiveGoalModel>> updateGoal(
      UpdateLiveGoalParams params,
      ) async {
    try {
      final result = await remote.updateGoal(
        liveId: params.liveId,
        request: params.request,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(
        ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ),
      );
    } on NetworkException catch (e) {
      return Left(
        NetworkFailure(
          message: e.message,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>>
  deleteGoal(
      String liveId,
      ) async {
    try {
      await remote.deleteGoal(liveId);

      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message:e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message:e.message));
    }
  }
}