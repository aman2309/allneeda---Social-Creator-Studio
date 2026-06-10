import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/reel_draft_repository.dart';

/// Use case for deleting a reel draft
class DeleteReelDraft {
  const DeleteReelDraft(this._repository);

  final ReelDraftRepository _repository;

  Future<Either<Failure, Unit>> call(int reelDraftPostId) {
    return _repository.deleteReelDraft(reelDraftPostId);
  }
}

