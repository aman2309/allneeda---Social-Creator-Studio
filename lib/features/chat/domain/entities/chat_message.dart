/// Chat message entity
class ChatMessage {
  const ChatMessage({
    required this.chatId,
    required this.conversationId,
    required this.userName,
    required this.userId,
    this.textMessage,
    this.fileImage,
    this.emozi,
    this.receiverId,
    required this.createdAt,
    this.timestamp,
    this.type = 'text',
    this.replyTo,
    this.isDeleted = false,
    this.clientRequestId,
    this.deliveredAt,
    this.deliveredUserIds = const [],
    this.readAt,
    this.readUserIds = const [],
  });

  final int chatId;
  final int conversationId;
  final String userName;
  final int userId;
  final String? textMessage;
  final String? fileImage;
  final String? emozi;
  final int? receiverId;
  final DateTime createdAt;
  final DateTime? timestamp;
  final String type;
  final int? replyTo;
  final bool isDeleted;
  final String? clientRequestId;
  final DateTime? deliveredAt;
  final List<int> deliveredUserIds;
  final DateTime? readAt;
  final List<int> readUserIds;

  ChatMessage copyWith({
    int? chatId,
    int? conversationId,
    int? userId,
    bool? isDeleted,
    DateTime? deliveredAt,
    List<int>? deliveredUserIds,
    DateTime? readAt,
    List<int>? readUserIds,
  }) {
    return ChatMessage(
      chatId: chatId ?? this.chatId,
      conversationId: conversationId ?? this.conversationId,
      userName: userName,
      userId: userId ?? this.userId,
      textMessage: isDeleted == true ? null : textMessage,
      fileImage: isDeleted == true ? null : fileImage,
      emozi: emozi,
      receiverId: receiverId,
      createdAt: createdAt,
      timestamp: timestamp,
      type: type,
      replyTo: replyTo,
      isDeleted: isDeleted ?? this.isDeleted,
      clientRequestId: clientRequestId,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      deliveredUserIds: deliveredUserIds ?? this.deliveredUserIds,
      readAt: readAt ?? this.readAt,
      readUserIds: readUserIds ?? this.readUserIds,
    );
  }
}
