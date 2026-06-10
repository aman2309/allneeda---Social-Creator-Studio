import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/reel_comment_response_model.dart';
import '../repositories/social_reel_comment_repository.dart';

/// Use case for getting all social reel comments
class GetAllReelComments {
  const GetAllReelComments(this._repository);

  final SocialReelCommentRepository _repository;

  Future<Either<Failure, ReelCommentsListResponseModel>> call(
    GetAllReelCommentsParams params,
  ) {
    return _repository.getAllReelComments(params);
  }
}
