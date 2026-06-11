import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/social_reel_repository.dart';

/// Use case for recording a view on a reel/post.
class RecordReelView {
  const RecordReelView(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, int?>> call(RecordReelViewParams params) {
    return _repository.recordReelView(params.realPostId);
  }
}

class RecordReelViewParams {
  const RecordReelViewParams({required this.realPostId});

  final int realPostId;
}
