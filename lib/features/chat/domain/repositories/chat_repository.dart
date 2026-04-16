import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/chat_message.dart';
import '../entities/online_user.dart';

/// Repository interface for chat
abstract class ChatRepository {
  /// Send a message
  Future<Either<Failure, void>> sendMessage({
    required int receiverId,
    String? message,
    String? fileImage,
    String? emozi,
  });

  /// Get chat history with pagination
  Future<Either<Failure, List<ChatMessage>>> getChatHistory({
    required int otherUserId,
    int page = 1,
    int limit = 50,
  });

  /// Get list of online users
  Future<Either<Failure, List<OnlineUser>>> getOnlineUsers();

  /// Check if a user is online
  Future<Either<Failure, bool>> checkUserOnline(int userId);

  /// Send typing indicator
  Future<Either<Failure, void>> sendTypingIndicator({
    required int receiverId,
    required bool isTyping,
  });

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

  /// Connect to socket
  Future<Either<Failure, void>> connect();

  /// Disconnect from socket
  Future<Either<Failure, void>> disconnect();
}

