import '../entities/live_comment.dart';

abstract class LiveCommentRepository {
  Future<void> initialize();
  Stream<List<LiveComment>> getCommentsStream(String liveId);
  Future<void> deleteComment(String liveId, String commentId);
  Future<void> clearComments(String liveId);
  void dispose();
}
