import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/friend_request_repository.dart';

/// Use case for sending a friend request
class SendFriendRequest {
  SendFriendRequest(this.repository);

  final FriendRequestRepository repository;

  Future<Either<Failure, Unit>> call(String receiverId) async {
    return await repository.sendFriendRequest(receiverId);
  }
}
