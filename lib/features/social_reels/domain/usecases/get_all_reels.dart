import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/reel_response_model.dart';
import '../repositories/social_reel_repository.dart';

/// Use case for getting all social reels
class GetAllReels {
  const GetAllReels(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, ReelResponseModel>> call(GetAllReelsParams params) {
    return _repository.getAllReels(params);
  }
}
