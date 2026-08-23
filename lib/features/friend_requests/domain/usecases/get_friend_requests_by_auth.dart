import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/friend_request.dart';
import '../repositories/friend_request_repository.dart';

/// Use case to get friend requests by authenticated user
class GetFriendRequestsByAuth {
  GetFriendRequestsByAuth(this.repository);

  final FriendRequestRepository repository;

  Future<Either<Failure, List<FriendRequest>>> call() async {
    return await repository.getFriendRequestsByAuth();
  }
}
