import '../../domain/entities/chat_message.dart';

abstract class SocketDataSource {
  bool get isConnected;

  Future<void> connect();
  Future<void> disconnect();

  Future<void> joinConversation(int conversationId);
  void leaveConversation(int conversationId);

  Future<int?> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
    String? clientRequestId,
  });

  void sendTypingIndicator({
    required int conversationId,
    required bool isTyping,
  });

  Future<void> markRead(int conversationId);

  Stream<ChatMessage> receiveMessage();
  Stream<Map<String, dynamic>> conversationUpdated();
  Stream<Map<String, dynamic>> userTyping();
  Stream<Map<String, dynamic>> readAcknowledged();
  Stream<Map<String, dynamic>> messageDeleted();
  Stream<Map<String, dynamic>> messageDelivered();
  Stream<Map<String, dynamic>> messageReaction();
  Stream<Map<String, dynamic>> conversationDeleted();
  Stream<Map<String, dynamic>> memberRoleChanged();
  Stream<Map<String, dynamic>> groupMetadataUpdated();
  Stream<bool> connectionStatus();
  Stream<String> errors();
}
