import '../models/chat_conversation_model.dart';
import '../models/chat_message_model.dart';
import '../models/online_user_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<ChatConversationModel>> getConversations({
    required int currentUserId,
    int page = 1,
    int limit = 20,
    String? search,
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

  Future<List<ChatMessageModel>> getMessages({
    required int conversationId,
    int page = 1,
    int limit = 30,
  });

  Future<ChatMessageModel> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
  });

  Future<void> markRead(int conversationId);

  Future<void> setMuted({required int conversationId, required bool muted});

  Future<void> setPinned({required int conversationId, required bool pinned});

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
