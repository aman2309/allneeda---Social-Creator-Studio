import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/social_reel_comment_repository.dart';

/// Use case for creating a social reel comment
class CreateReelComment {
  const CreateReelComment(this._repository);

  final SocialReelCommentRepository _repository;

  Future<Either<Failure, Unit>> call(CreateReelCommentParams params) {
    return _repository.createReelComment(params);
  }
}
