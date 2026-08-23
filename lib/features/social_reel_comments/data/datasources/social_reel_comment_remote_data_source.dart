import '../models/create_reel_comment_request_model.dart';
import '../models/reel_comment_response_model.dart';

/// Remote data source contract for social reel comments
abstract class SocialReelCommentRemoteDataSource {
  Future<void> createReelComment(CreateReelCommentRequestModel request);
  Future<ReelCommentResponseModel> getReelCommentById(String id);
  Future<ReelCommentsListResponseModel> getAllReelComments({
    int? realPostId,
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  });
  Future<void> likeReelComment(int realPostCommentId);
  Future<void> dislikeReelComment(int realPostCommentId);
  Future<ReelCommentsListResponseModel> getRepliesByCommentId(int commentId);
}
