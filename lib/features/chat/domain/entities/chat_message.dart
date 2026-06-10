/// Chat message entity
class ChatMessage {
  const ChatMessage({
    required this.chatId,
    required this.userName,
    required this.userId,
    this.textMessage,
    this.fileImage,
    this.emozi,
    this.receiverId,
    required this.createdAt,
    this.timestamp,
  });

  final int chatId;
  final String userName;
  final int userId;
  final String? textMessage;
  final String? fileImage;
  final String? emozi;
  final int? receiverId;
  final DateTime createdAt;
  final DateTime? timestamp;
}

