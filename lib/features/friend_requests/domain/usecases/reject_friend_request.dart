import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/friend_request_repository.dart';

/// Use case to reject a friend request
class RejectFriendRequest {
  RejectFriendRequest(this.repository);

  final FriendRequestRepository repository;

  Future<Either<Failure, Unit>> call(String id) async {
    return await repository.rejectFriendRequest(id);
  }
}
