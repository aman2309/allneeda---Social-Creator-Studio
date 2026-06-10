import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/social_profile.dart';
import '../repositories/social_profile_repository.dart';

/// Use case for creating a social profile
class CreateSocialProfile {
  CreateSocialProfile(this._repository);

  final SocialProfileRepository _repository;

  Future<Either<Failure, SocialProfileResponse>> call(
    CreateSocialProfileParams params,
  ) async {
    final profile = SocialProfile(
      userId: params.userId,
      pageType: params.pageType,
      profileImage: params.profileImage,
      name: params.name,
      status: params.status,
      profileInfo: params.profileInfo,
      categoryId: params.categoryId,
      pageCoverImage: params.pageCoverImage,
      inviteFriendsIds: params.inviteFriendsIds,
      pageNotification: params.pageNotification,
      marketingPromotionalEmails: params.marketingPromotionalEmails,
    );

    return _repository.createProfile(profile);
  }
}

/// Parameters for CreateSocialProfile use case
class CreateSocialProfileParams extends Equatable {
  const CreateSocialProfileParams({
    required this.userId,
    required this.pageType,
    required this.name,
    this.profileImage,
    this.status = true,
    this.profileInfo = const [],
    this.categoryId,
    this.pageCoverImage,
    this.inviteFriendsIds = const [],
    this.pageNotification,
    this.marketingPromotionalEmails,
  });

  final int userId;
  final String pageType;
  final String? profileImage;
  final String name;
  final bool status;
  final List<ProfileInfoEntry> profileInfo;
  final int? categoryId;
  final String? pageCoverImage;
  final List<int> inviteFriendsIds;
  final bool? pageNotification;
  final bool? marketingPromotionalEmails;

  @override
  List<Object?> get props => [
        userId,
        pageType,
        profileImage,
        name,
        status,
        profileInfo,
        categoryId,
        pageCoverImage,
        inviteFriendsIds,
        pageNotification,
        marketingPromotionalEmails,
      ];
}

