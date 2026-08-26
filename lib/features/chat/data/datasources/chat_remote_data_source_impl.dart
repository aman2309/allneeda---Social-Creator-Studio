import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/chat_conversation_model.dart';
import '../models/chat_message_model.dart';
import '../models/online_user_model.dart';
import 'chat_remote_data_source.dart';

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  ChatRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<ChatConversationModel>> getConversations({
    required int currentUserId,
    int page = 1,
    int limit = 20,
    String? search,
    bool archived = false,
  }) async {
    final response = await _request(
      () => _client.get(
        ApiEndpoints.chatConversations,
        queryParameters: {
          'page': page,
          'limit': limit,
          'archived': archived,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
      ),
    );
    return _dataList(response)
        .map(
          (json) => ChatConversationModel.fromJson(
            json,
            currentUserId: currentUserId,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<ChatMessageModel>> searchMessages({
    required int conversationId,
    required String query,
    int page = 1,
    int limit = 30,
  }) async {
    final response = await _request(
      () => _client.get(
        ApiEndpoints.chatMessageSearch(conversationId),
        queryParameters: {'q': query.trim(), 'page': page, 'limit': limit},
      ),
    );
    return _dataList(
      response,
    ).map(ChatMessageModel.fromJson).toList(growable: false);
  }

  @override
  Future<ChatConversationModel> createOneToOne({
    required int participantId,
    required int currentUserId,
  }) async {
    final response = await _request(
      () => _client.post(
        ApiEndpoints.chatOneToOne,
        data: {'participantId': participantId},
      ),
    );
    return ChatConversationModel.fromJson(
      _dataMap(response),
      currentUserId: currentUserId,
    );
  }

  @override
  Future<ChatConversationModel> createGroup({
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  }) async {
    final response = await _request(
      () => _client.post(
        ApiEndpoints.chatGroups,
        data: {'name': groupName.trim(), 'participantIds': participantIds},
      ),
    );
    return ChatConversationModel.fromJson(
      _dataMap(response),
      currentUserId: currentUserId,
    );
  }

  @override
  Future<ChatConversationModel> addGroupMembers({
    required int conversationId,
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  }) async {
    final response = await _request(
      () => _client.post(
        ApiEndpoints.chatConversationMembers(conversationId),
        data: {'participantIds': participantIds},
      ),
    );
    return ChatConversationModel.fromJson(
      _dataMap(response),
      currentUserId: currentUserId,
    );
  }

  @override
  Future<List<ChatMessageModel>> getMessages({
    required int conversationId,
    int page = 1,
    int limit = 30,
  }) async {
    final response = await _request(
      () => _client.get(
        ApiEndpoints.chatMessageHistory(conversationId),
        queryParameters: {'page': page, 'limit': limit},
      ),
    );
    return _dataList(
      response,
    ).map(ChatMessageModel.fromJson).toList(growable: false);
  }

  @override
  Future<ChatMessageModel> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
    String? clientRequestId,
  }) async {
    final response = await _request(
      () => _client.post(
        ApiEndpoints.chatMessages,
        data: {
          'conversationId': conversationId,
          'type': type,
          if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
          if (mediaUrl != null && mediaUrl.trim().isNotEmpty)
            'mediaUrl': mediaUrl.trim(),
          if (replyTo != null) 'replyTo': replyTo,
          if (clientRequestId != null) 'clientRequestId': clientRequestId,
        },
      ),
    );
    return ChatMessageModel.fromJson(_dataMap(response));
  }

  @override
  Future<void> deleteMessage(int messageId, {String scope = 'everyone'}) async {
    await _request(
      () => _client.delete(
        ApiEndpoints.chatMessage(messageId),
        queryParameters: {'scope': scope},
      ),
    );
  }

  @override
  Future<void> setReaction(int messageId, String emoji) async {
    await _request(
      () => _client.put(
        ApiEndpoints.chatMessageReactions(messageId),
        data: {'emoji': emoji},
      ),
    );
  }

  @override
  Future<void> removeReaction(int messageId) async {
    await _request(
      () => _client.delete(ApiEndpoints.chatMessageReactions(messageId)),
    );
  }

  @override
  Future<void> leaveGroup(int conversationId) async {
    await _request(
      () => _client.post(ApiEndpoints.chatConversationLeave(conversationId)),
    );
  }

  @override
  Future<void> markRead(int conversationId) async {
    await _request(
      () => _client.patch(ApiEndpoints.chatMarkRead(conversationId)),
    );
  }

  @override
  Future<void> markAllRead({List<int>? conversationIds}) async {
    await _request(
      () => _client.patch(
        ApiEndpoints.chatConversationsRead,
        data: {if (conversationIds != null) 'conversationIds': conversationIds},
      ),
    );
  }

  @override
  Future<void> setArchived({
    required int conversationId,
    required bool archived,
    bool keepArchivedOnNewMessage = false,
  }) async {
    await _request(
      () => _client.patch(
        ApiEndpoints.chatConversationArchive(conversationId),
        data: {
          'archived': archived,
          'keepArchivedOnNewMessage': keepArchivedOnNewMessage,
        },
      ),
    );
  }

  @override
  Future<void> setLocked({
    required int conversationId,
    required bool locked,
  }) async {
    await _request(
      () => _client.patch(
        ApiEndpoints.chatConversationLock(conversationId),
        data: {'locked': locked},
      ),
    );
  }

  @override
  Future<void> deleteConversation(int conversationId) async {
    await _request(
      () => _client.delete(ApiEndpoints.chatConversation(conversationId)),
    );
  }

  @override
  Future<void> bulkDeleteConversations(List<int> conversationIds) async {
    await _request(
      () => _client.delete(
        ApiEndpoints.chatConversationsBulk,
        data: {'conversationIds': conversationIds},
      ),
    );
  }

  @override
  Future<void> setMuted({
    required int conversationId,
    required bool muted,
  }) async {
    await _request(
      () => _client.patch(
        ApiEndpoints.chatConversationMute(conversationId),
        data: {'muted': muted},
      ),
    );
  }

  @override
  Future<void> setPinned({
    required int conversationId,
    required bool pinned,
  }) async {
    await _request(
      () => _client.patch(
        ApiEndpoints.chatConversationPin(conversationId),
        data: {'pinned': pinned},
      ),
    );
  }

  @override
  Future<void> transferOwnership({
    required int conversationId,
    required int newOwnerId,
  }) async {
    await _request(
      () => _client.patch(
        ApiEndpoints.chatConversationTransferOwnership(conversationId),
        data: {'newOwnerId': newOwnerId},
      ),
    );
  }

  @override
  Future<void> updateGroupInfo({
    required int conversationId,
    String? name,
    String? description,
    String? avatarUrl,
  }) async {
    await _request(
      () => _client.patch(
        ApiEndpoints.chatConversation(conversationId),
        data: {
          if (name != null) 'name': name,
          if (description != null) 'description': description,
          if (avatarUrl != null) 'avatarUrl': avatarUrl,
        },
      ),
    );
  }

  @override
  Future<void> updateGroupSettings({
    required int conversationId,
    bool? canEditInfo,
    bool? canSendMessages,
    bool? canAddMembers,
    bool? requireAdminApproval,
    bool? allowLinkInvites,
  }) async {
    await _request(
      () => _client.patch(
        ApiEndpoints.chatConversationSettings(conversationId),
        data: {
          if (canEditInfo != null) 'can_edit_info': canEditInfo,
          if (canSendMessages != null) 'can_send_messages': canSendMessages,
          if (canAddMembers != null) 'can_add_members': canAddMembers,
          if (requireAdminApproval != null)
            'require_admin_approval': requireAdminApproval,
          if (allowLinkInvites != null) 'allow_link_invites': allowLinkInvites,
        },
      ),
    );
  }

  @override
  Future<void> updateMemberRole({
    required int conversationId,
    required int userId,
    required String role,
  }) async {
    await _request(
      () => _client.patch(
        ApiEndpoints.chatConversationMemberRole(conversationId, userId),
        data: {'role': role},
      ),
    );
  }

  @override
  Future<void> reportConversation({
    required int conversationId,
    required String reason,
    String? description,
  }) async {
    await _request(
      () => _client.post(
        ApiEndpoints.chatConversationReport(conversationId),
        data: {
          'reason': reason.trim(),
          if (description != null && description.trim().isNotEmpty)
            'description': description.trim(),
        },
      ),
    );
  }

  @override
  Future<List<OnlineUserModel>> searchUsers({
    required String query,
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _request(
      () => _client.get(
        ApiEndpoints.chatUserSearch,
        queryParameters: {'q': query.trim(), 'page': page, 'limit': limit},
      ),
    );
    return _dataList(
      response,
    ).map(OnlineUserModel.fromJson).toList(growable: false);
  }

  Future<Response<dynamic>> _request(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      final body = response.data;
      if (body is Map && body['success'] == false) {
        throw ServerException(
          body['message']?.toString() ?? 'Chat request failed',
          statusCode: response.statusCode,
        );
      }
      return response;
    } on DioException catch (error) {
      final body = error.response?.data;
      final message = body is Map ? body['message']?.toString() : null;
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        throw NetworkException(message ?? error.message ?? 'Network error');
      }
      throw ServerException(
        message ?? error.message ?? 'Chat request failed',
        statusCode: error.response?.statusCode,
      );
    }
  }

  List<Map<String, dynamic>> _dataList(Response<dynamic> response) {
    final body = response.data;
    if (body is! Map || body['data'] is! List) {
      throw const ServerException('Invalid chat response format');
    }
    return (body['data'] as List)
        .whereType<Map>()
        .map(Map<String, dynamic>.from)
        .toList(growable: false);
  }

  Map<String, dynamic> _dataMap(Response<dynamic> response) {
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ServerException('Invalid chat response format');
    }
    return Map<String, dynamic>.from(body['data'] as Map);
  }
}
