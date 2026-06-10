import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';

/// Use case for getting another user's profile by userId
class GetUserProfileById {
  GetUserProfileById(this.repository);

  final UserProfileRepository repository;

  Future<Either<Failure, UserProfileResponse>> call(String userId) async {
    return await repository.getUserProfileById(userId);
  }
}
