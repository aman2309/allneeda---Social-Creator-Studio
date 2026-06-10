import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/reel_comment_response_model.dart';
import '../entities/reel_comment.dart';

/// Parameters required to create a reel comment
class CreateReelCommentParams {
  const CreateReelCommentParams({
    required this.realPostId,
    required this.commentBy,
    required this.commentText,
    this.status = true,
    this.commentId, // For replies - ID of parent comment
    this.url = '', // Optional URL
    this.emozi = '', // Optional emoji
  });

  final int realPostId;
  final String commentBy;
  final String commentText;
  final bool status;
  final int? commentId; // For replies
  final String url;
  final String emozi;
}

/// Parameters required to get all reel comments
class GetAllReelCommentsParams {
  const GetAllReelCommentsParams({
    this.realPostId,
    this.page = 1,
    this.limit = 10,
    this.search = '',
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
  });

  final int? realPostId;
  final int page;
  final int limit;
  final String search;
  final bool status;
  final String sortBy;
  final String sortOrder;
}

/// Repository contract for social reel comments
abstract class SocialReelCommentRepository {
  Future<Either<Failure, Unit>> createReelComment(
    CreateReelCommentParams params,
  );
  Future<Either<Failure, ReelComment>> getReelCommentById(String id);
  Future<Either<Failure, ReelCommentsListResponseModel>> getAllReelComments(
    GetAllReelCommentsParams params,
  );
  Future<Either<Failure, Unit>> likeReelComment(int realPostCommentId);
  Future<Either<Failure, Unit>> dislikeReelComment(int realPostCommentId);
  Future<Either<Failure, ReelCommentsListResponseModel>> getRepliesByCommentId(
    int commentId,
  );
}
