import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/social_reel_repository.dart';

class RecordReelView {
  const RecordReelView(this._repository);

  final SocialReelRepository _repository;

  Future<Either<Failure, int?>> call(RecordReelViewParams params) {
    return _repository.recordReelView(
      realPostId: params.realPostId,
      viewBy: params.viewBy,
      status: params.status,
    );
  }
}

class RecordReelViewParams {
  const RecordReelViewParams({
    required this.realPostId,
    required this.viewBy,
    this.status = true,
  });

  final int realPostId;
  final int viewBy;
  final bool status;
}
