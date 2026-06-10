import 'dart:async';

import '../../domain/entities/chat_message.dart';
import '../../domain/entities/online_user.dart';

/// Socket data source interface for chat operations
abstract class SocketDataSource {
  /// Connect to socket
  Future<void> connect();

  /// Disconnect from socket
  Future<void> disconnect();

  /// Send a message
  Future<void> sendMessage({
    required int receiverId,
    String? message,
    String? fileImage,
    String? emozi,
  });

  /// Send typing indicator
  Future<void> sendTypingIndicator({
    required int receiverId,
    required bool isTyping,
  });

  /// Get chat history
  Future<void> getChatHistory({
    required int otherUserId,
    int page = 1,
    int limit = 50,
  });

  /// Get online users
  Future<void> getOnlineUsers();

  /// Check if user is online
  Future<void> checkUserOnline(int userId);

  /// Stream of received messages
  Stream<ChatMessage> receiveMessage();

  /// Stream of typing indicators
  Stream<Map<String, dynamic>> userTyping();

  /// Stream of connection status
  Stream<bool> connectionStatus();

  /// Stream of user connected events
  Stream<Map<String, dynamic>> userConnected();

  /// Stream of user disconnected events
  Stream<Map<String, dynamic>> userDisconnected();

  /// Stream of errors
  Stream<String> errors();

  /// Stream of chat history responses
  Stream<List<ChatMessage>> chatHistory();

  /// Stream of online users responses
  Stream<List<OnlineUser>> onlineUsers();

  /// Stream of user online status responses
  Stream<bool> userOnlineStatus();
}

