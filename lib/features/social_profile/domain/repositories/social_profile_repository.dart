import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/social_profile.dart';

/// Repository interface for social profile operations
abstract class SocialProfileRepository {
  /// Create a social profile
  Future<Either<Failure, SocialProfileResponse>> createProfile(
    SocialProfile profile,
  );

  /// Get all profile pages for the given user.
  Future<Either<Failure, ProfilePageListResult>> getAllProfilePages({
    required int userId,
    int page = 1,
    int limit = 50,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    String? pageType,
  });
}

