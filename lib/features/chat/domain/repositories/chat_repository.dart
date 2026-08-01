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
    bool archived = false,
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

  Future<Either<Failure, ChatConversation>> addGroupMembers({
    required int conversationId,
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  });

  Future<Either<Failure, List<ChatMessage>>> getChatHistory({
    required int conversationId,
    int page = 1,
    int limit = 30,
  });

  Future<Either<Failure, List<ChatMessage>>> searchMessages({
    required int conversationId,
    required String query,
    int page = 1,
    int limit = 30,
  });

  Future<Either<Failure, void>> joinConversation(int conversationId);
  void leaveConversation(int conversationId);
  Future<Either<Failure, void>> leaveGroup(int conversationId);

  Future<Either<Failure, ChatMessage?>> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
    String? clientRequestId,
  });

  Future<Either<Failure, void>> markRead(int conversationId);
  Future<Either<Failure, void>> markAllRead({List<int>? conversationIds});
  Future<Either<Failure, void>> deleteMessage(
    int messageId, {
    String scope = 'everyone',
  });
  Future<Either<Failure, void>> setReaction(int messageId, String emoji);
  Future<Either<Failure, void>> removeReaction(int messageId);
  Future<Either<Failure, void>> setArchived({
    required int conversationId,
    required bool archived,
    bool keepArchivedOnNewMessage = false,
  });
  Future<Either<Failure, void>> setLocked({
    required int conversationId,
    required bool locked,
  });
  Future<Either<Failure, void>> deleteConversation(int conversationId);
  Future<Either<Failure, void>> bulkDeleteConversations(
    List<int> conversationIds,
  );

  Future<Either<Failure, void>> setMuted({
    required int conversationId,
    required bool muted,
  });

  Future<Either<Failure, void>> setPinned({
    required int conversationId,
    required bool pinned,
  });

  Future<Either<Failure, void>> transferOwnership({
    required int conversationId,
    required int newOwnerId,
  });

  Future<Either<Failure, void>> updateGroupInfo({
    required int conversationId,
    String? name,
    String? description,
    String? avatarUrl,
  });

  Future<Either<Failure, void>> updateGroupSettings({
    required int conversationId,
    bool? canEditInfo,
    bool? canSendMessages,
    bool? canAddMembers,
    bool? requireAdminApproval,
    bool? allowLinkInvites,
  });

  Future<Either<Failure, void>> updateMemberRole({
    required int conversationId,
    required int userId,
    required String role,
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
  Stream<Map<String, dynamic>> messageDelivered();
  Stream<Map<String, dynamic>> messageReaction();
  Stream<Map<String, dynamic>> conversationDeleted();
  Stream<Map<String, dynamic>> memberRoleChanged();
  Stream<Map<String, dynamic>> groupMetadataUpdated();
  Stream<bool> connectionStatus();
  Stream<String> errors();
}
