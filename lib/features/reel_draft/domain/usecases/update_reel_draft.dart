import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/reel_draft_model.dart';
import '../repositories/reel_draft_repository.dart';

/// Use case for updating a reel draft
class UpdateReelDraft {
  const UpdateReelDraft(this._repository);

  final ReelDraftRepository _repository;

  Future<Either<Failure, Unit>> call(
    int reelDraftPostId,
    CreateReelDraftParams params,
  ) {
    return _repository.updateReelDraft(reelDraftPostId, params);
  }
}

