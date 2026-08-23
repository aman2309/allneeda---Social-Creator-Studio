import 'package:dartz/dartz.dart';
import '../entities/live_gift.dart';
import '../entities/live_goal.dart';

import '../../../../core/error/failures.dart';

class GetAllLiveGiftsParams {
  const GetAllLiveGiftsParams({this.page = 1, this.limit = 20});

  final int page;
  final int limit;
}

class CreateLiveGoalParams {
  const CreateLiveGoalParams({
    required this.liveId,
    required this.giftId,
    required this.description,
    required this.targetQuantity,
    required this.autoAddToFutureLives,
  });

  final String liveId;
  final String giftId;
  final String description;
  final int targetQuantity;
  final bool autoAddToFutureLives;
}

class UpdateLiveGoalParams {
  const UpdateLiveGoalParams({
    required this.liveId,
    required this.giftId,
    required this.description,
    required this.targetQuantity,
    required this.autoAddToFutureLives,
  });

  final String liveId;
  final String giftId;
  final String description;
  final int targetQuantity;
  final bool autoAddToFutureLives;
}

abstract class LiveGiftRepository {
  Future<Either<Failure, List<LiveGift>>> getAllGifts(
    GetAllLiveGiftsParams params,
  );

  Future<Either<Failure, LiveGoal?>> getGoal(String liveId);

  Future<Either<Failure, LiveGoal>> createGoal(CreateLiveGoalParams params);

  Future<Either<Failure, LiveGoal>> updateGoal(UpdateLiveGoalParams params);

  Future<Either<Failure, Unit>> deleteGoal(String liveId);
}
