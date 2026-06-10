import '../models/reel_draft_model.dart';
import '../models/reel_draft_response_model.dart';

/// Remote data source contract for reel drafts
abstract class ReelDraftRemoteDataSource {
  /// Creates a new reel draft
  Future<void> createReelDraft(CreateReelDraftParams params);

  /// Gets reel drafts created by the authenticated user
  Future<ReelDraftResponseModel> getReelDraftsByAuth({
    int page = 1,
    int limit = 10,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  });

  /// Deletes a reel draft by its ReelDraft_Post_id
  Future<void> deleteReelDraft(int reelDraftPostId);

  /// Updates a reel draft by its ReelDraft_Post_id
  Future<void> updateReelDraft(
    int reelDraftPostId,
    CreateReelDraftParams params,
  );
}
