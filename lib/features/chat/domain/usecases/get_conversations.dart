import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/chat_conversation.dart';
import '../repositories/chat_repository.dart';

class GetConversations {
  const GetConversations(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, List<ChatConversation>>> call({
    required int currentUserId,
    int page = 1,
    int limit = 20,
    String? search,
    bool archived = false,
  }) {
    return repository.getConversations(
      currentUserId: currentUserId,
      page: page,
      limit: limit,
      search: search,
      archived: archived,
    );
  }
}
