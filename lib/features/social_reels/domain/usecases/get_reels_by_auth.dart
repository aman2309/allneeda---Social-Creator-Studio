import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/reel_response_model.dart';
import '../repositories/social_reel_repository.dart';

/// Use case for getting reels by authenticated user
class GetReelsByAuth {
  const GetReelsByAuth(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, ReelResponseModel>> call(GetReelsByAuthParams params) {
    return _repository.getReelsByAuth(params);
  }
}
