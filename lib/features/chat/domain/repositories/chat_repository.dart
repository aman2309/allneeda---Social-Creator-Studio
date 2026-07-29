import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/chat_conversation.dart';
import '../entities/chat_message.dart';
import '../entities/online_user.dart';

abstract class ChatRepository {
  bool get isSocketConnected;

  Future<Either<Failure, void>> connect();
  Future<Either<Failure, void>> disconnect();

  Future<Either<Failure, List<ChatConversation>>> getConversations({
    required int currentUserId,
    int page = 1,
    int limit = 20,
    String? search,
  });

  Future<Either<Failure, ChatConversation>> createOneToOne({
    required int participantId,
    required int currentUserId,
  });

  Future<Either<Failure, ChatConversation>> createGroup({
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  });

  Future<Either<Failure, List<ChatMessage>>> getChatHistory({
    required int conversationId,
    int page = 1,
    int limit = 30,
  });

  Future<Either<Failure, void>> joinConversation(int conversationId);
  void leaveConversation(int conversationId);

  Future<Either<Failure, ChatMessage?>> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
  });

  Future<Either<Failure, void>> markRead(int conversationId);

  Future<Either<Failure, void>> setMuted({
    required int conversationId,
    required bool muted,
  });

  Future<Either<Failure, void>> setPinned({
    required int conversationId,
    required bool pinned,
  });

  Future<Either<Failure, void>> reportConversation({
    required int conversationId,
    required String reason,
    String? description,
  });

  Future<Either<Failure, void>> sendTypingIndicator({
    required int conversationId,
    required bool isTyping,
  });

  Future<Either<Failure, List<OnlineUser>>> searchUsers({
    required String query,
    int page = 1,
    int limit = 20,
  });

  Stream<ChatMessage> receiveMessage();
  Stream<Map<String, dynamic>> conversationUpdated();
  Stream<Map<String, dynamic>> userTyping();
  Stream<Map<String, dynamic>> readAcknowledged();
  Stream<Map<String, dynamic>> messageDeleted();
  Stream<Map<String, dynamic>> conversationDeleted();
  Stream<bool> connectionStatus();
  Stream<String> errors();
}
