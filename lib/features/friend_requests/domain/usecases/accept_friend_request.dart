import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/friend_request_repository.dart';

/// Use case to accept a friend request
class AcceptFriendRequest {
  AcceptFriendRequest(this.repository);

  final FriendRequestRepository repository;

  Future<Either<Failure, Unit>> call(String id) async {
    return await repository.acceptFriendRequest(id);
  }
}
