import '../../domain/entities/reel_comment.dart';
import 'comment_user_model.dart';

/// Reel comment data model
class ReelCommentModel extends ReelComment {
  const ReelCommentModel({
    required super.id,
    required super.realPostId,
    required super.commentBy,
    required super.commentText,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.createdBy,
    super.updatedBy,
    super.realPostCommentId,
    super.likeCount,
    super.disLikeCount,
    super.commentByUser,
    super.likeUser = const [],
    super.disLikeUser = const [],
    super.commentId,
    super.reelCommentIds = const [],
    super.commentCount = 0,
    super.url = '',
    super.emozi = '',
  });

  factory ReelCommentModel.fromJson(Map<String, dynamic> json) {
    // Handle Comment_by which can be:
    // 1. Object (from new API: getByReelId) - full user object
    // 2. String (from old API: getAll) - MongoDB ObjectId
    // 3. int - user ID
    String commentByValue = '';
    CommentUserModel? commentByUserObject;

    if (json['Comment_by'] != null) {
      if (json['Comment_by'] is Map<String, dynamic>) {
        // New API returns full user object
        commentByUserObject = CommentUserModel.fromJson(
          json['Comment_by'] as Map<String, dynamic>,
        );
        commentByValue = commentByUserObject.id;
      } else if (json['Comment_by'] is String) {
        commentByValue = json['Comment_by'] as String;
      } else if (json['Comment_by'] is int) {
        commentByValue = (json['Comment_by'] as int).toString();
      }
    }

    return ReelCommentModel(
      id: json['_id'] as String? ?? '',
      realPostId: json['Real_Post_id'] as int? ?? 0,
      commentBy: commentByValue,
      commentText: json['commentText'] as String? ?? '',
      status: json['Status'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      createdBy: json['created_by'] != null
          ? (json['created_by'] is String
                ? int.tryParse(json['created_by'] as String)
                : json['created_by'] as int?)
          : null,
      updatedBy: json['updated_by'] != null
          ? (json['updated_by'] is String
                ? int.tryParse(json['updated_by'] as String)
                : json['updated_by'] as int?)
          : null,
      realPostCommentId: json['Real_Post_Comment_id'] as int?,
      likeCount: json['likeCount'] as int? ?? 0,
      disLikeCount: json['disLikeCount'] as int? ?? 0,
      commentByUser: commentByUserObject,
      likeUser: _parseUserArray(json['likeUser']),
      disLikeUser: _parseUserArray(json['disLikeUser']),
      commentId: json['Comment_id'] as int?,
      reelCommentIds: json['Reel_Comments'] != null
          ? (json['Reel_Comments'] as List<dynamic>)
                .map((e) => e is int ? e : int.tryParse(e.toString()) ?? 0)
                .where((id) => id > 0)
                .toList()
          : const [],
      commentCount: json['commentCount'] as int? ?? 0,
      url: json['url'] as String? ?? '',
      emozi: json['emozi'] as String? ?? '',
    );
  }

  /// Parse user array from JSON - handles both string arrays and mixed types
  static List<String> _parseUserArray(dynamic jsonValue) {
    if (jsonValue == null) return [];
    if (jsonValue is List) {
      return jsonValue.map((e) => e.toString()).toList();
    }
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'Real_Post_id': realPostId,
      'Comment_by': commentBy,
      'commentText': commentText,
      'Status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (realPostCommentId != null) 'Real_Post_Comment_id': realPostCommentId,
    };
  }
}
