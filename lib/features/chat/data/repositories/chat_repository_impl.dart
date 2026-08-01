import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/chat_conversation.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/online_user.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../datasources/socket_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({
    required this.socketDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final SocketDataSource socketDataSource;
  final ChatRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  bool get isSocketConnected => socketDataSource.isConnected;

  @override
  Future<Either<Failure, void>> connect() =>
      _guard(() => socketDataSource.connect());

  @override
  Future<Either<Failure, void>> disconnect() =>
      _guard(() => socketDataSource.disconnect(), requireNetwork: false);

  @override
  Future<Either<Failure, List<ChatConversation>>> getConversations({
    required int currentUserId,
    int page = 1,
    int limit = 20,
    String? search,
    bool archived = false,
  }) {
    return _guard(
      () => remoteDataSource.getConversations(
        currentUserId: currentUserId,
        page: page,
        limit: limit,
        search: search,
        archived: archived,
      ),
    );
  }

  @override
  Future<Either<Failure, List<ChatMessage>>> searchMessages({
    required int conversationId,
    required String query,
    int page = 1,
    int limit = 30,
  }) {
    return _guard(
      () => remoteDataSource.searchMessages(
        conversationId: conversationId,
        query: query,
        page: page,
        limit: limit,
      ),
    );
  }

  @override
  Future<Either<Failure, ChatConversation>> createOneToOne({
    required int participantId,
    required int currentUserId,
  }) {
    return _guard(
      () => remoteDataSource.createOneToOne(
        participantId: participantId,
        currentUserId: currentUserId,
      ),
    );
  }

  @override
  Future<Either<Failure, ChatConversation>> createGroup({
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  }) {
    return _guard(
      () => remoteDataSource.createGroup(
        groupName: groupName,
        participantIds: participantIds,
        currentUserId: currentUserId,
      ),
    );
  }

  @override
  Future<Either<Failure, ChatConversation>> addGroupMembers({
    required int conversationId,
    required String groupName,
    required List<int> participantIds,
    required int currentUserId,
  }) {
    return _guard(
      () => remoteDataSource.addGroupMembers(
        conversationId: conversationId,
        groupName: groupName,
        participantIds: participantIds,
        currentUserId: currentUserId,
      ),
    );
  }

  @override
  Future<Either<Failure, List<ChatMessage>>> getChatHistory({
    required int conversationId,
    int page = 1,
    int limit = 30,
  }) {
    return _guard(
      () => remoteDataSource.getMessages(
        conversationId: conversationId,
        page: page,
        limit: limit,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> joinConversation(int conversationId) =>
      _guard(() => socketDataSource.joinConversation(conversationId));

  @override
  void leaveConversation(int conversationId) {
    socketDataSource.leaveConversation(conversationId);
  }

  @override
  Future<Either<Failure, void>> leaveGroup(int conversationId) =>
      _guard(() => remoteDataSource.leaveGroup(conversationId));

  @override
  Future<Either<Failure, ChatMessage?>> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
    String? clientRequestId,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
    try {
      if (socketDataSource.isConnected) {
        try {
          final messageId = await socketDataSource.sendMessage(
            conversationId: conversationId,
            type: type,
            text: text,
            mediaUrl: mediaUrl,
            replyTo: replyTo,
            clientRequestId: clientRequestId,
          );
          if (messageId != null) {
            return Right(
              ChatMessage(
                chatId: messageId,
                conversationId: conversationId,
                userName: '',
                userId: 0,
                textMessage: text,
                fileImage: mediaUrl,
                createdAt: DateTime.now(),
                type: type,
                replyTo: replyTo,
                clientRequestId: clientRequestId,
              ),
            );
          }
          return const Right(null);
        } catch (_) {
          // Retry through REST with the same idempotency key. The backend
          // returns the original message if the socket send actually landed.
        }
      }
      final message = await remoteDataSource.sendMessage(
        conversationId: conversationId,
        type: type,
        text: text,
        mediaUrl: mediaUrl,
        replyTo: replyTo,
        clientRequestId: clientRequestId,
      );
      return Right(message);
    } catch (error) {
      return Left(_failure(error));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMessage(
    int messageId, {
    String scope = 'everyone',
  }) => _guard(() => remoteDataSource.deleteMessage(messageId, scope: scope));

  @override
  Future<Either<Failure, void>> setReaction(int messageId, String emoji) =>
      _guard(() => remoteDataSource.setReaction(messageId, emoji));

  @override
  Future<Either<Failure, void>> removeReaction(int messageId) =>
      _guard(() => remoteDataSource.removeReaction(messageId));

  @override
  Future<Either<Failure, void>> markAllRead({List<int>? conversationIds}) =>
      _guard(
        () => remoteDataSource.markAllRead(conversationIds: conversationIds),
      );

  @override
  Future<Either<Failure, void>> setArchived({
    required int conversationId,
    required bool archived,
    bool keepArchivedOnNewMessage = false,
  }) => _guard(
    () => remoteDataSource.setArchived(
      conversationId: conversationId,
      archived: archived,
      keepArchivedOnNewMessage: keepArchivedOnNewMessage,
    ),
  );

  @override
  Future<Either<Failure, void>> setLocked({
    required int conversationId,
    required bool locked,
  }) => _guard(
    () => remoteDataSource.setLocked(
      conversationId: conversationId,
      locked: locked,
    ),
  );

  @override
  Future<Either<Failure, void>> deleteConversation(int conversationId) =>
      _guard(() => remoteDataSource.deleteConversation(conversationId));

  @override
  Future<Either<Failure, void>> bulkDeleteConversations(
    List<int> conversationIds,
  ) => _guard(() => remoteDataSource.bulkDeleteConversations(conversationIds));

  @override
  Future<Either<Failure, void>> markRead(int conversationId) async {
    if (socketDataSource.isConnected) {
      final socketResult = await _guard(
        () => socketDataSource.markRead(conversationId),
      );
      if (socketResult.isRight()) return socketResult;
    }
    return _guard(() => remoteDataSource.markRead(conversationId));
  }

  @override
  Future<Either<Failure, void>> setMuted({
    required int conversationId,
    required bool muted,
  }) {
    return _guard(
      () => remoteDataSource.setMuted(
        conversationId: conversationId,
        muted: muted,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> setPinned({
    required int conversationId,
    required bool pinned,
  }) {
    return _guard(
      () => remoteDataSource.setPinned(
        conversationId: conversationId,
        pinned: pinned,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> transferOwnership({
    required int conversationId,
    required int newOwnerId,
  }) {
    return _guard(
      () => remoteDataSource.transferOwnership(
        conversationId: conversationId,
        newOwnerId: newOwnerId,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> updateGroupInfo({
    required int conversationId,
    String? name,
    String? description,
    String? avatarUrl,
  }) {
    return _guard(
      () => remoteDataSource.updateGroupInfo(
        conversationId: conversationId,
        name: name,
        description: description,
        avatarUrl: avatarUrl,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> updateGroupSettings({
    required int conversationId,
    bool? canEditInfo,
    bool? canSendMessages,
    bool? canAddMembers,
    bool? requireAdminApproval,
    bool? allowLinkInvites,
  }) {
    return _guard(
      () => remoteDataSource.updateGroupSettings(
        conversationId: conversationId,
        canEditInfo: canEditInfo,
        canSendMessages: canSendMessages,
        canAddMembers: canAddMembers,
        requireAdminApproval: requireAdminApproval,
        allowLinkInvites: allowLinkInvites,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> updateMemberRole({
    required int conversationId,
    required int userId,
    required String role,
  }) {
    return _guard(
      () => remoteDataSource.updateMemberRole(
        conversationId: conversationId,
        userId: userId,
        role: role,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> reportConversation({
    required int conversationId,
    required String reason,
    String? description,
  }) {
    return _guard(
      () => remoteDataSource.reportConversation(
        conversationId: conversationId,
        reason: reason,
        description: description,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> sendTypingIndicator({
    required int conversationId,
    required bool isTyping,
  }) async {
    if (!socketDataSource.isConnected) return const Right(null);
    return _guard(
      () async => socketDataSource.sendTypingIndicator(
        conversationId: conversationId,
        isTyping: isTyping,
      ),
    );
  }

  @override
  Future<Either<Failure, List<OnlineUser>>> searchUsers({
    required String query,
    int page = 1,
    int limit = 20,
  }) {
    return _guard(
      () =>
          remoteDataSource.searchUsers(query: query, page: page, limit: limit),
    );
  }

  @override
  Stream<ChatMessage> receiveMessage() => socketDataSource.receiveMessage();

  @override
  Stream<Map<String, dynamic>> conversationUpdated() =>
      socketDataSource.conversationUpdated();

  @override
  Stream<Map<String, dynamic>> userTyping() => socketDataSource.userTyping();

  @override
  Stream<Map<String, dynamic>> readAcknowledged() =>
      socketDataSource.readAcknowledged();

  @override
  Stream<Map<String, dynamic>> messageDeleted() =>
      socketDataSource.messageDeleted();

  @override
  Stream<Map<String, dynamic>> messageDelivered() =>
      socketDataSource.messageDelivered();

  @override
  Stream<Map<String, dynamic>> messageReaction() =>
      socketDataSource.messageReaction();

  @override
  Stream<Map<String, dynamic>> conversationDeleted() =>
      socketDataSource.conversationDeleted();

  @override
  Stream<Map<String, dynamic>> memberRoleChanged() =>
      socketDataSource.memberRoleChanged();

  @override
  Stream<Map<String, dynamic>> groupMetadataUpdated() =>
      socketDataSource.groupMetadataUpdated();

  @override
  Stream<bool> connectionStatus() => socketDataSource.connectionStatus();

  @override
  Stream<String> errors() => socketDataSource.errors();

  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function() operation, {
    bool requireNetwork = true,
  }) async {
    if (requireNetwork && !await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
    try {
      return Right(await operation());
    } catch (error) {
      return Left(_failure(error));
    }
  }

  Failure _failure(Object error) {
    if (error is NetworkException) {
      return NetworkFailure(message: error.message);
    }
    if (error is ValidationException) {
      return ValidationFailure(message: error.message);
    }
    if (error is ServerException) {
      return ServerFailure(
        message: error.message,
        statusCode: error.statusCode,
      );
    }
    return UnknownFailure(message: error.toString());
  }
}
