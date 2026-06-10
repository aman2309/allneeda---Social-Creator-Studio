import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';

/// Use case parameters for getting users other than friends
class GetAllUsersOtherThanFriendsParams {
  const GetAllUsersOtherThanFriendsParams({
    this.page = 1,
    this.limit = 10,
  });

  final int page;
  final int limit;
}

/// Use case for getting all users other than friends (for suggestions)
class GetAllUsersOtherThanFriends {
  GetAllUsersOtherThanFriends(this.repository);

  final UserProfileRepository repository;

  Future<Either<Failure, UsersResponse>> call(
    GetAllUsersOtherThanFriendsParams params,
  ) async {
    return await repository.getAllUsersOtherThanFriends(
      page: params.page,
      limit: params.limit,
    );
  }
}
