import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/chat_repository.dart';

/// Use case for checking if a user is online
class CheckUserOnline {
  const CheckUserOnline(this.repository);

  final ChatRepository repository;

  Future<Either<Failure, bool>> call(int userId) async {
    return await repository.checkUserOnline(userId);
  }
}

