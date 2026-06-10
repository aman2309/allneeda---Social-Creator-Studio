import 'chat_message.dart';

/// Chat conversation entity
class ChatConversation {
  const ChatConversation({
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserAvatar,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    this.isOnline = false,
    this.isLocked = false,
    this.isArchived = false,
    this.isGroup = false,
    this.muted = false,
  });

  final int otherUserId;
  final String otherUserName;
  final String? otherUserAvatar;
  final ChatMessage? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final bool isOnline;
  final bool isLocked;
  final bool isArchived;
  final bool isGroup;
  final bool muted;
}

