import 'comment_user.dart';

/// Reel comment entity
class ReelComment {
  const ReelComment({
    required this.id,
    required this.realPostId,
    required this.commentBy,
    required this.commentText,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.realPostCommentId,
    this.likeCount = 0,
    this.disLikeCount = 0,
    this.commentByUser,
    this.likeUser = const [],
    this.disLikeUser = const [],
    this.commentId,
    this.reelCommentIds = const [],
    this.commentCount = 0,
    this.url = '',
    this.emozi = '',
  });

  final String id;
  final int realPostId;
  final String commentBy; // Keep for backward compatibility (user ID as string)
  final String commentText;
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? createdBy;
  final int? updatedBy;
  final int? realPostCommentId;
  final int likeCount;
  final int disLikeCount;
  final CommentUser? commentByUser; // Full user object from new API
  final List<String> likeUser; // Array of user IDs who liked
  final List<String> disLikeUser; // Array of user IDs who disliked
  final int? commentId; // For replies - ID of parent comment (Comment_id)
  final List<int>
  reelCommentIds; // Array of reply comment IDs (Reel_Comments) - IDs to fetch separately
  final int commentCount; // Total count of replies
  final String url; // Audio/image URL for media comments
  final String emozi; // GIF URL for GIF comments

  /// Get display name: prefer commentByUser fullName, fallback to commentBy string
  String get displayName {
    if (commentByUser != null) {
      return commentByUser!.fullName;
    }
    return commentBy.isNotEmpty ? commentBy : 'Unknown User';
  }

  /// Check if a user has liked this comment
  bool isLikedBy(String userId) {
    return likeUser.contains(userId);
  }

  /// Check if a user has disliked this comment
  bool isDislikedBy(String userId) {
    return disLikeUser.contains(userId);
  }

  /// Check if this comment is a reply (has a parent comment ID)
  bool get isReply => commentId != null;
}
