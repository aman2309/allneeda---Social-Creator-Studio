import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/friend_request_repository.dart';

/// Use case for unfollowing a user
class UnfollowUser {
  UnfollowUser(this.repository);

  final FriendRequestRepository repository;

  Future<Either<Failure, Map<String, dynamic>>> call(String userId) async {
    return await repository.unfollowUser(userId);
  }
}
