import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/social_reel_comment_repository.dart';

/// Use case for disliking a reel comment
class DislikeReelComment {
  DislikeReelComment(this._repository);

  final SocialReelCommentRepository _repository;

  Future<Either<Failure, Unit>> call(int realPostCommentId) async {
    return await _repository.dislikeReelComment(realPostCommentId);
  }
}
