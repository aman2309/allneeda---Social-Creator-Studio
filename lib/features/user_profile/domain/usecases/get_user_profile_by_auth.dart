import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';
import '../repositories/user_profile_repository.dart';

/// Use case for getting user profile by authentication
class GetUserProfileByAuth {
  GetUserProfileByAuth(this.repository);

  final UserProfileRepository repository;

  Future<Either<Failure, UserProfileResponse>> call() async {
    return await repository.getUserProfileByAuth();
  }
}
