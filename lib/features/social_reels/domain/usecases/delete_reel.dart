import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/social_reel_repository.dart';

/// Use case for deleting a social reel/post
class DeleteReel {
  const DeleteReel(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, Unit>> call(String id) {
    return _repository.deleteReel(id);
  }
}

