class SendLiveCommentRequest {
  final int socialMediaLiveId;
  final int commentId;
  final int commentBy;
  final String commentText;
  final bool status;

  SendLiveCommentRequest({
    required this.socialMediaLiveId,
    this.commentId = 0,
    this.commentBy = 0,
    required this.commentText,
    this.status = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'SocialMedia_Live_id': socialMediaLiveId,
      'Comment_id': commentId,
      'Comment_by': commentBy,
      'commentText': commentText,
      'Status': status,
    };
  }
}
