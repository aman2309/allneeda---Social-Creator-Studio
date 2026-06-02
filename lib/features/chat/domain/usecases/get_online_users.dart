import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/online_user.dart';
import '../repositories/chat_repository.dart';

/// Use case for getting online users
class GetOnlineUsers {
  const GetOnlineUsers(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, List<OnlineUser>>> call() async {
    return await repository.getOnlineUsers();
  }
}

