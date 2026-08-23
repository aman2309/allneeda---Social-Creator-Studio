import '../../domain/entities/chat_message.dart';

/// Chat message data model
class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.chatId,
    required super.conversationId,
    required super.userName,
    required super.userId,
    super.textMessage,
    super.fileImage,
    super.emozi,
    super.receiverId,
    required super.createdAt,
    super.timestamp,
    super.type,
    super.replyTo,
    super.isDeleted,
    super.clientRequestId,
    super.deliveredAt,
    super.deliveredUserIds,
    super.readAt,
    super.readUserIds,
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

    List<int> parseUserIds(dynamic list) {
      if (list is! List) return const [];
      return list
          .map((item) {
            if (item is Map) {
              return _asInt(item['userId'] ?? item['User_id'] ?? item['id']);
            }
            return _asInt(item);
          })
          .whereType<int>()
          .toList(growable: false);
    }

    return ChatMessageModel(
      chatId:
          _asInt(json['Message_id']) ??
          _asInt(json['messageId']) ??
          _asInt(json['Chat_id']) ??
          _asInt(json['chat_id']) ??
          _asInt(json['id']) ??
          0,
      conversationId:
          _asInt(json['Conversation_id']) ??
          _asInt(json['conversationId']) ??
          0,
      userName:
          _senderName(json['sender']) ??
          json['UserName'] as String? ??
          json['userName'] as String? ??
          '',
      userId:
          _asInt(json['senderId']) ??
          _asInt(json['User_id']) ??
          _asInt(json['user_id']) ??
          0,
      textMessage:
          json['text'] as String? ??
          json['TextMessage'] as String? ??
          json['textMessage'] as String?,
      fileImage: json['mediaUrl'] as String? ?? json['fileImage'] as String?,
      emozi: json['type'] == 'emoji'
          ? json['text'] as String?
          : json['emozi'] as String?,
      receiverId: json['receiverId'] as int?,
      createdAt:
          parseDateTime(
            json['sentAt'] ?? json['created_at'] ?? json['timestamp'],
          ) ??
          DateTime.now(),
      timestamp: parseDateTime(json['timestamp'] ?? json['created_at']),
      type: json['type'] as String? ?? 'text',
      replyTo: _asInt(json['replyTo']),
      isDeleted: json['isDeleted'] as bool? ?? false,
      clientRequestId: json['clientRequestId']?.toString(),
      deliveredAt: parseDateTime(json['deliveredAt']),
      deliveredUserIds: parseUserIds(
        json['deliveredTo'] ?? json['deliveredUserIds'],
      ),
      readAt: parseDateTime(json['readAt']),
      readUserIds: parseUserIds(json['readBy'] ?? json['readUserIds']),
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static String? _senderName(dynamic rawSender) {
    if (rawSender is! Map) return null;
    final sender = Map<String, dynamic>.from(rawSender);
    final business = sender['BusinessName']?.toString().trim() ?? '';
    if (business.isNotEmpty) return business;
    final first = sender['firstName']?.toString().trim() ?? '';
    final last = sender['lastName']?.toString().trim() ?? '';
    final name = '$first $last'.trim();
    return name.isEmpty ? null : name;
  }

  Map<String, dynamic> toJson() {
    return {
      'Chat_id': chatId,
      'Message_id': chatId,
      'Conversation_id': conversationId,
      'UserName': userName,
      'User_id': userId,
      'TextMessage': textMessage,
      'fileImage': fileImage,
      'emozi': emozi,
      'receiverId': receiverId,
      'created_at': createdAt.toIso8601String(),
      'timestamp': timestamp?.toIso8601String(),
      'type': type,
      'replyTo': replyTo,
      'isDeleted': isDeleted,
      'clientRequestId': clientRequestId,
      'deliveredAt': deliveredAt?.toIso8601String(),
      'deliveredTo': deliveredUserIds,
      'readAt': readAt?.toIso8601String(),
      'readBy': readUserIds,
    };
  }
}
