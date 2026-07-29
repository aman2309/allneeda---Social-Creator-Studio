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
  }) {
    return _guard(
      () => remoteDataSource.getConversations(
        currentUserId: currentUserId,
        page: page,
        limit: limit,
        search: search,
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
  Future<Either<Failure, ChatMessage?>> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
    try {
      if (socketDataSource.isConnected) {
        await socketDataSource.sendMessage(
          conversationId: conversationId,
          type: type,
          text: text,
          mediaUrl: mediaUrl,
          replyTo: replyTo,
        );
        // The authoritative full message arrives through `message:new`.
        return const Right(null);
      }
      final message = await remoteDataSource.sendMessage(
        conversationId: conversationId,
        type: type,
        text: text,
        mediaUrl: mediaUrl,
        replyTo: replyTo,
      );
      return Right(message);
    } catch (error) {
      return Left(_failure(error));
    }
  }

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
  Stream<Map<String, dynamic>> conversationDeleted() =>
      socketDataSource.conversationDeleted();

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
