import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/reel_draft_model.dart';
import '../../data/models/reel_draft_response_model.dart';

/// Parameters required to get reel drafts by auth
class GetReelDraftsByAuthParams {
  const GetReelDraftsByAuthParams({
    this.page = 1,
    this.limit = 10,
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
  });

  final int page;
  final int limit;
  final bool status;
  final String sortBy;
  final String sortOrder;
}

/// Repository contract for reel drafts
abstract class ReelDraftRepository {
  /// Creates a new reel draft
  Future<Either<Failure, Unit>> createReelDraft(CreateReelDraftParams params);

  /// Gets reel drafts created by the authenticated user
  Future<Either<Failure, ReelDraftResponseModel>> getReelDraftsByAuth(
    GetReelDraftsByAuthParams params,
  );

  /// Deletes a reel draft by its ReelDraft_Post_id
  Future<Either<Failure, Unit>> deleteReelDraft(int reelDraftPostId);

  /// Updates a reel draft by its ReelDraft_Post_id
  Future<Either<Failure, Unit>> updateReelDraft(
    int reelDraftPostId,
    CreateReelDraftParams params,
  );
}
