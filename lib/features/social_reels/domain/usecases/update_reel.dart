import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/social_reel_repository.dart';

/// Use case for updating a social reel/post
class UpdateReel {
  const UpdateReel(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, Unit>> call(UpdateReelParams params) {
    return _repository.updateReel(params);
  }
}

