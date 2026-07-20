import '../../domain/entities/chat_conversation.dart';
import '../../domain/entities/chat_message.dart';
import 'chat_message_model.dart';

/// Chat conversation data model
class ChatConversationModel extends ChatConversation {
  const ChatConversationModel({
    required super.otherUserId,
    required super.otherUserName,
    super.otherUserAvatar,
    super.lastMessage,
    super.lastMessageTime,
    super.unreadCount = 0,
    super.isOnline = false,
    super.isLocked = false,
    super.isArchived = false,
    super.isGroup = false,
    super.muted = false,
  });

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    ChatMessage? parseLastMessage(dynamic value) {
      if (value == null) return null;
      if (value is Map<String, dynamic>) {
        return ChatMessageModel.fromJson(value);
      }
      return null;
    }

    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          return null;
        }
      }
      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return null;
    }

    return ChatConversationModel(
      otherUserId: json['otherUserId'] as int? ?? json['user_id'] as int? ?? 0,
      otherUserName:
          json['otherUserName'] as String? ?? json['userName'] as String? ?? '',
      otherUserAvatar:
          json['otherUserAvatar'] as String? ?? json['avatar'] as String?,
      lastMessage: parseLastMessage(json['lastMessage']),
      lastMessageTime: parseDateTime(
        json['lastMessageTime'] ?? json['lastMessage']?['created_at'],
      ),
      unreadCount: json['unreadCount'] as int? ?? 0,
      isOnline: json['isOnline'] as bool? ?? false,
      isLocked: json['isLocked'] as bool? ?? false,
      isArchived: json['isArchived'] as bool? ?? false,
      isGroup: json['isGroup'] as bool? ?? false,
      muted: json['muted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'otherUserId': otherUserId,
      'otherUserName': otherUserName,
      'otherUserAvatar': otherUserAvatar,
      'lastMessage': lastMessage != null
          ? (lastMessage as ChatMessageModel).toJson()
          : null,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'unreadCount': unreadCount,
      'isOnline': isOnline,
      'isLocked': isLocked,
      'isArchived': isArchived,
      'isGroup': isGroup,
      'muted': muted,
    };
  }
}
