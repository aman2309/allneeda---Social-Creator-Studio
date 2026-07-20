import '../../domain/entities/chat_message.dart';

/// Chat message data model
class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.chatId,
    required super.userName,
    required super.userId,
    super.textMessage,
    super.fileImage,
    super.emozi,
    super.receiverId,
    required super.createdAt,
    super.timestamp,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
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

    return ChatMessageModel(
      chatId: json['Chat_id'] as int? ?? json['chat_id'] as int? ?? 0,
      userName:
          json['UserName'] as String? ?? json['userName'] as String? ?? '',
      userId: json['User_id'] as int? ?? json['user_id'] as int? ?? 0,
      textMessage:
          json['TextMessage'] as String? ?? json['textMessage'] as String?,
      fileImage: json['fileImage'] as String?,
      emozi: json['emozi'] as String?,
      receiverId: json['receiverId'] as int?,
      createdAt:
          parseDateTime(json['created_at'] ?? json['timestamp']) ??
          DateTime.now(),
      timestamp: parseDateTime(json['timestamp'] ?? json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Chat_id': chatId,
      'UserName': userName,
      'User_id': userId,
      'TextMessage': textMessage,
      'fileImage': fileImage,
      'emozi': emozi,
      'receiverId': receiverId,
      'created_at': createdAt.toIso8601String(),
      'timestamp': timestamp?.toIso8601String(),
    };
  }
}
