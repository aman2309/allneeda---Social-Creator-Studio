import '../models/chat_conversation_model.dart';
import '../models/chat_message_model.dart';
import '../models/online_user_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<ChatConversationModel>> getConversations({
    required int currentUserId,
    int page = 1,
    int limit = 20,
    String? search,
    bool archived = false,
  });

  Future<ChatConversationModel> createOneToOne({
    required int participantId,
    required int currentUserId,
  });

  Future<ChatConversationModel> createGroup({
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  });

  Future<ChatConversationModel> addGroupMembers({
    required int conversationId,
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  });

  Future<List<ChatMessageModel>> getMessages({
    required int conversationId,
    int page = 1,
    int limit = 30,
  });

  Future<List<ChatMessageModel>> searchMessages({
    required int conversationId,
    required String query,
    int page = 1,
    int limit = 30,
  });

  Future<ChatMessageModel> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
    String? clientRequestId,
  });

  Future<void> markRead(int conversationId);
  Future<void> leaveGroup(int conversationId);
  Future<void> markAllRead({List<int>? conversationIds});
  Future<void> deleteMessage(int messageId, {String scope = 'everyone'});
  Future<void> setReaction(int messageId, String emoji);
  Future<void> removeReaction(int messageId);
  Future<void> setArchived({
    required int conversationId,
    required bool archived,
    bool keepArchivedOnNewMessage = false,
  });
  Future<void> setLocked({required int conversationId, required bool locked});
  Future<void> deleteConversation(int conversationId);
  Future<void> bulkDeleteConversations(List<int> conversationIds);

  Future<void> setMuted({required int conversationId, required bool muted});

  Future<void> setPinned({required int conversationId, required bool pinned});

  Future<void> transferOwnership({
    required int conversationId,
    required int newOwnerId,
  });

  Future<void> updateGroupInfo({
    required int conversationId,
    String? name,
    String? description,
    String? avatarUrl,
  });

  Future<void> updateGroupSettings({
    required int conversationId,
    bool? canEditInfo,
    bool? canSendMessages,
    bool? canAddMembers,
    bool? requireAdminApproval,
    bool? allowLinkInvites,
  });

  Future<void> updateMemberRole({
    required int conversationId,
    required int userId,
    required String role,
  });

  Future<void> reportConversation({
    required int conversationId,
    required String reason,
    String? description,
  });

  Future<List<OnlineUserModel>> searchUsers({
    required String query,
    int page = 1,
    int limit = 20,
  });
}
