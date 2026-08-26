import '../../domain/entities/live_comment.dart';
import '../../domain/repositories/live_comment_repository.dart';
import '../datasources/firebase_comment_service.dart';

class LiveCommentRepositoryImpl implements LiveCommentRepository {
  final FirebaseCommentService _firebaseCommentService;

  LiveCommentRepositoryImpl(this._firebaseCommentService);

  @override
  Future<void> initialize() => _firebaseCommentService.initialize();

  @override
  Stream<List<LiveComment>> getCommentsStream(String liveId) =>
      _firebaseCommentService.getCommentsStream(liveId);

  @override
  Future<void> deleteComment(String liveId, String commentId) =>
      _firebaseCommentService.deleteComment(liveId, commentId);

  @override
  Future<void> clearComments(String liveId) =>
      _firebaseCommentService.clearComments(liveId);

  @override
  void dispose() => _firebaseCommentService.dispose();
}
