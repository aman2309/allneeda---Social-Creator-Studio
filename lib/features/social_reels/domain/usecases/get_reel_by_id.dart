import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/single_reel_response_model.dart';
import '../repositories/social_reel_repository.dart';

/// Use case to get a single reel by its Real_Post_id
class GetReelById {
  const GetReelById(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, SingleReelResponseModel>> call(int realPostId) {
    return _repository.getReelById(realPostId);
  }
}
