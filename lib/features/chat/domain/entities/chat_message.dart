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

  ChatMessage copyWith({bool? isDeleted}) {
    return ChatMessage(
      chatId: chatId,
      conversationId: conversationId,
      userName: userName,
      userId: userId,
      textMessage: isDeleted == true ? null : textMessage,
      fileImage: isDeleted == true ? null : fileImage,
      emozi: emozi,
      receiverId: receiverId,
      createdAt: createdAt,
      timestamp: timestamp,
      type: type,
      replyTo: replyTo,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
