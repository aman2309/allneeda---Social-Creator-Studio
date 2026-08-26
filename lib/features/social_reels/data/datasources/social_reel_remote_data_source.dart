import '../models/ar_categories_response_model.dart';
import '../models/ar_objects_response_model.dart';
import '../models/create_reel_promote_request_model.dart';
import '../models/create_reel_report_request_model.dart';
import '../models/create_reel_report_response_model.dart';
import '../models/report_reel_request_model.dart';
import '../models/create_reel_request_model.dart';
import '../models/create_re_share_reel_request_model.dart';
import '../models/create_reel_why_post_request_model.dart';
import '../models/create_story_request_model.dart';
import '../models/reel_response_model.dart';
import '../models/search_home_data_response_model.dart';
import '../models/single_reel_response_model.dart';
import '../models/story_model.dart';
import '../models/update_reel_request_model.dart';

/// Remote data source contract for social reels
abstract class SocialReelRemoteDataSource {
  Future<void> createReel(CreateReelRequestModel request);
  Future<void> createReShareReel(CreateReShareReelRequestModel request);
  Future<void> createStory(CreateStoryRequestModel request);
  Future<ReelResponseModel> getAllReels({
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int? createdBy,
  });
  // Future<ReelResponseModel> getAllExploreReels({int page = 1, int limit = 10});
  Future<ReelResponseModel> getAllExploreReels({
    int page = 1,
    int limit = 10,
    String search = '', // ✅ ADD THIS
  });
  Future<ReelResponseModel> getReelsByAuth({
    int page = 1,
    int limit = 10,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  });
  Future<ReelResponseModel> getLocalReelsByAuth({int page = 1, int limit = 10});
  Future<ReelResponseModel> getGlobalReelsByAuth({
    int page = 1,
    int limit = 10,
  });
  Future<ReelResponseModel> getSavedReelsByAuth({int page = 1, int limit = 10});
  // Future<SearchHomeDataResponseModel> searchHomeData(String search);
  Future<SearchHomeDataResponseModel> searchHomeData(
    String search, {
    String filter = "all", // ✅ optional param (safe)
  });
  Future<SingleReelResponseModel> getReelById(int realPostId);
  Future<int?> recordReelView({
    required int realPostId,
    required int viewBy,
    required bool status,
  });

  /// Fetches a reel by numeric `Real_Post_id` or Mongo `_id`.
  Future<SingleReelResponseModel> getReelByIdentifier(String reelId);
  Future<void> updateReel(String id, UpdateReelRequestModel request);
  Future<void> deleteReel(String id);
  Future<void> markNotInterestedPost(int realPostId);
  // Future<void> saveOrUnsaveUserPost(int realPostId);
  Future<String> saveOrUnsaveUserPost(int realPostId);
  Future<int?> likeReel({
    required int realPostId,
    required int likeBy,
    required bool status,
  });
  Future<void> deleteLike(int realPostId);
  Future<void> shareReel({
    required int realPostId,
    required int shareBy,
    required bool status,
    int? shareTo,
  });
  Future<CreateReelReportResponseModel> createReelReport(
    CreateReelReportRequestModel request,
  );
  Future<CreateReelReportResponseModel> getReelReportById(int reelReportsId);
  Future<void> reportReel(int realPostId, ReportReelRequestModel request);
  Future<void> createReelWhyPost(CreateReelWhyPostRequestModel request);
  Future<void> createPostToPromote(
    int reelId,
    CreateReelPromoteRequestModel request,
  );
  Future<void> giveReelDiamondCountLike(int realPostId);
  Future<void> giveReelRoseCountLike(int realPostId);
  Future<StoryResponseModel> getStoriesByAuth();
  Future<StoryResponseModel> getAllStories({int page = 1, int limit = 10});
  Future<void> deleteStory(String id);

  Future<void> voteOnReel({
    required int realPostId,
    required String option,
    required bool status,
  });

  // AR methods
  Future<ArCategoriesResponseModel> getArCategories({
    int page = 1,
    int limit = 10,
  });
  Future<ArObjectsResponseModel> getArObjectsByCategory(
    int categoryId, {
    int page = 1,
    int limit = 10,
  });

  Future<Map<String, dynamic>> updatePinStatus(int realPostId);

  /// Get all AR objects without filtering by category.
  /// Uses /api/v2/Ar/getAll with pagination.
  Future<ArObjectsResponseModel> getAllArObjects({
    int page = 1,
    int limit = 10,
  });
}
