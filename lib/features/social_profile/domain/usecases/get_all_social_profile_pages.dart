import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/social_profile.dart';
import '../repositories/social_profile_repository.dart';

/// Loads profile pages (personal and professional) for a user.
class GetAllSocialProfilePages {
  GetAllSocialProfilePages(this._repository);

  final SocialProfileRepository _repository;

  Future<Either<Failure, ProfilePageListResult>> call(
    GetAllSocialProfilePagesParams params,
  ) {
    return _repository.getAllProfilePages(
      userId: params.userId,
      page: params.page,
      limit: params.limit,
      search: params.search,
      status: params.status,
      sortBy: params.sortBy,
      sortOrder: params.sortOrder,
      pageType: params.pageType,
    );
  }
}

class GetAllSocialProfilePagesParams extends Equatable {
  const GetAllSocialProfilePagesParams({
    required this.userId,
    this.page = 1,
    this.limit = 50,
    this.search = '',
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
    this.pageType,
  });

  final int userId;
  final int page;
  final int limit;
  final String search;
  final bool status;
  final String sortBy;
  final String sortOrder;

  /// When set, filters to `Personal` or `Professional` (API `PageType` query).
  final String? pageType;

  @override
  List<Object?> get props => [
    userId,
    page,
    limit,
    search,
    status,
    sortBy,
    sortOrder,
    pageType,
  ];
}
