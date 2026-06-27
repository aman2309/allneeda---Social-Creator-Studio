import 'package:dartz/dartz.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_gift_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_goal_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_goal_request.dart';

import '../../../../core/error/failures.dart';

class GetAllLiveGiftsParams {
  const GetAllLiveGiftsParams({
    this.page = 1,
    this.limit = 20,
  });

  final int page;
  final int limit;
}

class CreateLiveGoalParams {
  const CreateLiveGoalParams({
    required this.liveId,
    required this.request,
  });

  final String liveId;
  final LiveGoalRequest request;
}

class UpdateLiveGoalParams {
  const UpdateLiveGoalParams({
    required this.liveId,
    required this.request,
  });

  final String liveId;
  final LiveGoalRequest request;
}

abstract class LiveGiftRepository {
  Future<Either<Failure, List<LiveGiftModel>>> getAllGifts(
      GetAllLiveGiftsParams params,
      );

  Future<Either<Failure, LiveGoalModel?>> getGoal(
      String liveId,
      );

  Future<Either<Failure, LiveGoalModel>> createGoal(
      CreateLiveGoalParams params,
      );

  Future<Either<Failure, LiveGoalModel>> updateGoal(
      UpdateLiveGoalParams params,
      );

  Future<Either<Failure, Unit>> deleteGoal(
      String liveId,
      );
}