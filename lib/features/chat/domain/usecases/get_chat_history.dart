import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Use case for getting chat history
class GetChatHistory {
  const GetChatHistory(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, List<ChatMessage>>> call({
    required int otherUserId,
    int page = 1,
    int limit = 50,
  }) async {
    return await repository.getChatHistory(
      otherUserId: otherUserId,
      page: page,
      limit: limit,
    );
  }
}

