/// Type of live interaction (comment, heart, gift, sticker)
enum LiveInteractionType { comment, heart, gift, sticker }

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
    this.stickerUrl,
  });

  final String id;
  final String userName;
  final String message;
  final String? userAvatarUrl;
  final String? userId;

  /// Interaction type: comment (text), heart (like), gift, sticker
  final LiveInteractionType type;

  /// For gift type: e.g. 'rose', 'diamond'
  final String? giftType;

  /// For sticker type: URL of the sticker image
  final String? stickerUrl;
}
