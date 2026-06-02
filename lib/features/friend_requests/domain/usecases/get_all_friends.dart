import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/friend_model.dart';
import '../repositories/friend_request_repository.dart';

/// Use case to get all friends of authenticated user
class GetAllFriends {
  GetAllFriends(this._repository);

  final FriendRequestRepository _repository;

  Future<Either<Failure, List<Friend>>> call({String? search}) {
    return _repository.getAllFriends(search: search);
  }
}
