import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/social_reel_repository.dart';

/// Use case for creating a social reel/post
class CreateReel {
  const CreateReel(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, Unit>> call(CreateReelParams params) {
    return _repository.createReel(params);
  }
}


