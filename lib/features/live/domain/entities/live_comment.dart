/// Type of live interaction (comment, heart, gift)
enum LiveInteractionType { comment, heart, gift }

/// Simple comment/reaction data model for live stream
class LiveComment {
  const LiveComment({
    required this.id,
    required this.userName,
    required this.message,
    this.userAvatarUrl,
    this.userId,
    this.type = LiveInteractionType.comment,
    this.giftType,
  });

  final String id;
  final String userName;
  final String message;
  final String? userAvatarUrl;
  final String? userId;

  /// Interaction type: comment (text), heart (like), gift
  final LiveInteractionType type;

  /// For gift type: e.g. 'rose', 'diamond'
  final String? giftType;
}
