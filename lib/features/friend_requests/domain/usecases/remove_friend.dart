import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/friend_request_repository.dart';

/// Use case to remove/unfollow a friend
class RemoveFriend {
  RemoveFriend(this.repository);

  final FriendRequestRepository repository;

  Future<Either<Failure, Unit>> call(String userId) async {
    return await repository.removeFriend(userId);
  }
}
