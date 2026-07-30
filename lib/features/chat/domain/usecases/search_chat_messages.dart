import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

class SearchChatMessages {
  const SearchChatMessages(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, List<ChatMessage>>> call({
    required int conversationId,
    required String query,
    int page = 1,
    int limit = 30,
  }) {
    return repository.searchMessages(
      conversationId: conversationId,
      query: query,
      page: page,
      limit: limit,
    );
  }
}
