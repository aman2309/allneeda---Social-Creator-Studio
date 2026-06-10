import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/reel_draft_response_model.dart';
import '../repositories/reel_draft_repository.dart';

/// Use case for getting reel drafts by authenticated user
class GetReelDraftsByAuth {
  const GetReelDraftsByAuth(this._repository);

  final ReelDraftRepository _repository;

  Future<Either<Failure, ReelDraftResponseModel>> call(
    GetReelDraftsByAuthParams params,
  ) {
    return _repository.getReelDraftsByAuth(params);
  }
}

