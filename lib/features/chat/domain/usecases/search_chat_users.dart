import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/online_user.dart';
import '../repositories/chat_repository.dart';

class SearchChatUsers {
  const SearchChatUsers(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, List<OnlineUser>>> call({
    required String query,
    int page = 1,
    int limit = 20,
  }) {
    return repository.searchUsers(query: query, page: page, limit: limit);
  }
}
