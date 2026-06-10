import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/social_profile.dart';
import '../../domain/repositories/social_profile_repository.dart';
import '../datasources/social_profile_remote_data_source.dart';
import '../models/social_profile_model.dart';

/// Social profile repository implementation
class SocialProfileRepositoryImpl implements SocialProfileRepository {
  SocialProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final SocialProfileRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, SocialProfileResponse>> createProfile(
    SocialProfile profile,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final model = SocialProfileModel(
          userId: profile.userId,
          pageType: profile.pageType,
          profileImage: profile.profileImage,
          name: profile.name,
          status: profile.status,
          profileInfo: profile.profileInfo,
          categoryId: profile.categoryId,
          pageCoverImage: profile.pageCoverImage,
          inviteFriendsIds: profile.inviteFriendsIds,
          pageNotification: profile.pageNotification,
          marketingPromotionalEmails: profile.marketingPromotionalEmails,
        );

        final result = await remoteDataSource.createProfile(model);
        return Right(result);
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ProfilePageListResult>> getAllProfilePages({
    required int userId,
    int page = 1,
    int limit = 50,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    String? pageType,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getAllProfilePages(
          userId: userId,
          page: page,
          limit: limit,
          search: search,
          status: status,
          sortBy: sortBy,
          sortOrder: sortOrder,
          pageType: pageType,
        );
        return Right(result);
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}

