/// Request model for creating a social reel comment
class CreateReelCommentRequestModel {
  const CreateReelCommentRequestModel({
    required this.realPostId,
    required this.commentBy,
    required this.commentText,
    required this.status,
    this.commentId,
    this.url = '',
    this.emozi = '',
  });

  final int realPostId;
  final String commentBy;
  final String commentText;
  final bool status;
  final int? commentId; // For replies - ID of parent comment
  final String url;
  final String emozi;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'Real_Post_id': realPostId,
      'Comment_by':
          int.tryParse(commentBy) ??
          1, // Convert to int, default to 1 if parsing fails
      'Status': status,
    };

    // Only include commentText if it has a non-empty value.
    // Backend validation expects either a non-empty string or the field omitted.
    if (commentText.isNotEmpty) {
      json['commentText'] = commentText;
    }

    // Only include Comment_id if it's a reply
    if (commentId != null) {
      json['Comment_id'] = commentId;
    }

    // Only include url and emozi if they have non-empty values
    // (API doesn't allow empty strings for these fields)
    if (url.isNotEmpty) {
      json['url'] = url;
    }
    if (emozi.isNotEmpty) {
      json['emozi'] = emozi;
    }

    return json;
  }
}
