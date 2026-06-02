import '../models/social_profile_model.dart';

/// Remote data source interface for social profile operations
abstract class SocialProfileRemoteDataSource {
  /// Create a social profile
  Future<SocialProfileResponseModel> createProfile(
    SocialProfileModel profile,
  );

  /// List profile pages for a user (personal and/or professional).
  Future<ProfilePageListResultModel> getAllProfilePages({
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

