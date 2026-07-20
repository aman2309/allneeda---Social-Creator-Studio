import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/online_user.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/socket_data_source.dart';

/// Chat repository implementation
class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({
    required this.socketDataSource,
    required this.networkInfo,
  });

  final SocketDataSource socketDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, void>> sendMessage({
    required int receiverId,
    String? message,
    String? fileImage,
    String? emozi,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await socketDataSource.sendMessage(
        receiverId: receiverId,
        message: message,
        fileImage: fileImage,
        emozi: emozi,
      );
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ChatMessage>>> getChatHistory({
    required int otherUserId,
    int page = 1,
    int limit = 50,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      // Emit the event and wait for response via stream
      await socketDataSource.getChatHistory(
        otherUserId: otherUserId,
        page: page,
        limit: limit,
      );

      // Wait for the response from the stream with timeout
      try {
        final response = await socketDataSource
            .chatHistory()
            .timeout(const Duration(seconds: 10))
            .first;
        return Right(response);
      } on TimeoutException {
        return const Left(
          NetworkFailure(message: 'Chat history request timed out'),
        );
      }
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OnlineUser>>> getOnlineUsers() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      // Emit the event and wait for response via stream
      await socketDataSource.getOnlineUsers();

      // Wait for the response from the stream with timeout
      try {
        final response = await socketDataSource
            .onlineUsers()
            .timeout(const Duration(seconds: 10))
            .first;
        return Right(response);
      } on TimeoutException {
        return const Left(
          NetworkFailure(message: 'Get online users request timed out'),
        );
      }
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> checkUserOnline(int userId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      // Emit the event and wait for response via stream
      await socketDataSource.checkUserOnline(userId);

      // Wait for the response from the stream with timeout
      try {
        final response = await socketDataSource
            .userOnlineStatus()
            .timeout(const Duration(seconds: 10))
            .first;
        return Right(response);
      } on TimeoutException {
        return const Left(
          NetworkFailure(message: 'Check user online request timed out'),
        );
      }
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendTypingIndicator({
    required int receiverId,
    required bool isTyping,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await socketDataSource.sendTypingIndicator(
        receiverId: receiverId,
        isTyping: isTyping,
      );
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Stream<ChatMessage> receiveMessage() {
    return socketDataSource.receiveMessage();
  }

  @override
  Stream<Map<String, dynamic>> userTyping() {
    return socketDataSource.userTyping();
  }

  @override
  Stream<bool> connectionStatus() {
    return socketDataSource.connectionStatus();
  }

  @override
  Stream<Map<String, dynamic>> userConnected() {
    return socketDataSource.userConnected();
  }

  @override
  Stream<Map<String, dynamic>> userDisconnected() {
    return socketDataSource.userDisconnected();
  }

  @override
  Stream<String> errors() {
    return socketDataSource.errors();
  }

  @override
  Future<Either<Failure, void>> connect() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await socketDataSource.connect();
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> disconnect() async {
    try {
      await socketDataSource.disconnect();
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
