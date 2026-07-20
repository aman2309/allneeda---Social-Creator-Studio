import 'package:dartz/dartz.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/repositories/social_reel_repository.dart';

import '../../../../core/error/failures.dart';

class UpdatePinStatus {
  const UpdatePinStatus(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, bool>> call(UpdatePinStatusParams params) {
    return _repository.updatePinStatus(params.realPostId);
  }
}

class UpdatePinStatusParams {
  final int realPostId;

  const UpdatePinStatusParams({required this.realPostId});
}
