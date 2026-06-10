import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/reel_draft_model.dart';
import '../repositories/reel_draft_repository.dart';

/// Use case for creating a reel draft
class CreateReelDraft {
  const CreateReelDraft(this._repository);

  final ReelDraftRepository _repository;

  Future<Either<Failure, Unit>> call(CreateReelDraftParams params) {
    return _repository.createReelDraft(params);
  }
}
