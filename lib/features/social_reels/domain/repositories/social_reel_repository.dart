import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/ar_categories_response_model.dart';
import '../../data/models/ar_objects_response_model.dart';
import '../../data/models/create_reel_request_model.dart';
import '../../data/models/create_reel_report_response_model.dart';
import '../../data/models/reel_response_model.dart';
import '../../data/models/search_home_data_response_model.dart';
import '../../data/models/single_reel_response_model.dart';
import '../../data/models/story_model.dart';

/// Parameters required to create a social reel/post
class CreateReelParams {
  CreateReelParams({
    required this.title,
    required this.description,
    required this.image,
    required this.emoji,
    required this.videoUrl,
    required this.coverImage,
    required this.status,
    this.reelType,
    this.postType,
    this.songs,
    this.trackId,
    this.songImage,
    this.caption,
    this.hashtag,
    this.shareTo,
    this.tiktokOptions,
    this.shoppingDealsItemId,
    this.tagged,
    this.businessTag,
    this.effectImage,
    this.effectName,
    this.isEffectApplied = false,
    this.deviceInfo,
    this.moodBackground,
    this.emotionTag,
    this.contentType,
    this.voteEnabled,
    this.voteOptions,
    this.voteExpiry,
    this.challengeEffectName,
    this.location,
    this.link,
    this.isVisibility = true,
    this.textPostContent,
    this.policies,
    this.allowComments = true,
    this.allowReuseOfContent = true,
    this.contentDisclosureAds = false,
    this.alternativeText,
    this.aiGeneratedContent = false,
    this.identifySimilarProducts = false,
    this.allowVisualSearch = true,
    this.saveToDevice = false,
    this.saveWithWatermark = false,
    this.audienceControl = 'public',
    this.allowDownload = false,
  });

  final String title;
  final String description;
  final List<String> image;
  final String emoji;
  final List<String> videoUrl;
  final String coverImage;
  final bool status;
  final String? reelType;

  /// PostType from API, e.g. "Audio", "Video", "Image"
  final String? postType;
  final String? songs;
  final String? trackId;
  final String? songImage;
  final String? caption;
  final String? hashtag;
  List<String>? shareTo;

  /// TikTok bundle.social options when `shareTo` includes `tiktok`.
  final Map<String, dynamic>? tiktokOptions;

  final String? shoppingDealsItemId;
  final List<String>? tagged;

  /// Static master tags as strings; registered businesses as numeric ids.
  final List<Object>? businessTag;
  final String? effectImage;
  final String? effectName;
  final bool isEffectApplied;
  final String? deviceInfo;
  final String? moodBackground;
  final String? emotionTag;
  final ContentType? contentType;
  final bool? voteEnabled;
  final List<String>? voteOptions;
  final String? voteExpiry;
  final String? challengeEffectName;
  final Map<String, dynamic>? location;
  final String? link;
  final bool isVisibility;

  /// JSON string for text posts: array of { text, textColor, backgroundColor, alignment, fontSize, hasBackground }
  final String? textPostContent;

  /// Post options from bottom sheet. policies: "Everyone" | "Friends" | "Only Me"
  final String? policies;
  final bool allowComments;
  final bool allowReuseOfContent;
  final bool contentDisclosureAds;
  final String? alternativeText;
  final bool aiGeneratedContent;
  final bool identifySimilarProducts;
  final bool allowVisualSearch;
  final bool saveToDevice;
  final bool saveWithWatermark;

  /// audienceControl: "public" | "18_plus"
  final String audienceControl;
  final bool allowDownload;
}

/// Parameters required to get all reels
class GetAllReelsParams {
  const GetAllReelsParams({
    this.page = 1,
    this.limit = 10,
    this.search = '',
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
    this.createdBy,
  });

  final int page;
  final int limit;
  final String search;
  final bool status;
  final String sortBy;
  final String sortOrder;

  /// Filter reels by creator userId (for viewing another user's profile)
  final int? createdBy;
}

/// Parameters required to get reels by auth
class GetReelsByAuthParams {
  const GetReelsByAuthParams({
    this.page = 1,
    this.limit = 20,
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
  });

  final int page;
  final int limit;
  final bool status;
  final String sortBy;
  final String sortOrder;
}

/// Parameters required to create a social story
class CreateStoryParams {
  const CreateStoryParams({
    required this.title,
    required this.description,
    required this.image,
    required this.emoji,
    required this.videoUrl,
    required this.coverImage,
    required this.status,
    required this.postType,
    this.songs,
    this.trackId,
    this.songImage,
    this.caption,
    this.hashtag,
    this.tagged,
    this.effectImage,
    this.effectName,
    this.isEffectApplied = false,
    this.deviceInfo,
    this.moodBackground,
    this.emotionTag,
    this.contentType,
    this.voteEnabled,
    this.voteOptions,
    this.voteExpiry,
    this.challengeEffectName,
    this.location,
    this.link,
    this.isVisibility = true,
    this.allowDownload = true,
  });

  final String title;
  final String description;
  final List<String> image;
  final String emoji;
  final List<String> videoUrl;
  final String coverImage;
  final bool status;
  final String postType; // "Image" or "Video"
  final String? songs;
  final String? trackId;
  final String? songImage;
  final String? caption;
  final String? hashtag;
  final List<String>? tagged;
  final String? effectImage;
  final String? effectName;
  final bool isEffectApplied;
  final String? deviceInfo;
  final String? moodBackground;
  final String? emotionTag;
  final ContentType? contentType;
  final bool? voteEnabled;
  final List<String>? voteOptions;
  final String? voteExpiry;
  final String? challengeEffectName;
  final Map<String, dynamic>? location;
  final String? link;
  final bool isVisibility;
  final bool allowDownload;
}

/// Parameters required to get all stories
class GetAllStoriesParams {
  const GetAllStoriesParams({
    this.page = 1,
    this.limit = 10,
    this.search = '',
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
  });

  final int page;
  final int limit;
  final String search;
  final bool status;
  final String sortBy;
  final String sortOrder;
}

/// Parameters required to update a social reel/post
class UpdateReelParams {
  const UpdateReelParams({
    required this.id,
    this.title,
    this.description,
    this.image,
    this.emozi,
    this.videoUrl,
    this.coverImage,
    this.status,
    this.reelType,
    this.shoppingDealsItemId,
    this.tagged,
    this.songs,
    this.hashtag,
    this.caption,
  });

  final String id;
  final String? title;
  final String? description;
  final List<String>? image;
  final String? emozi;
  final List<String>? videoUrl;
  final String? coverImage;
  final bool? status;
  final String? reelType;
  final String? shoppingDealsItemId;
  final List<String>? tagged;
  final String? songs;
  final String? hashtag;
  final String? caption;
}

/// Parameters required to create a reshare reel/post
class CreateReShareReelParams {
  const CreateReShareReelParams({
    this.sharePostId,
    required this.title,
    required this.description,
    required this.image,
    required this.emoji,
    required this.videoUrl,
    required this.coverImage,
    required this.status,
    this.reelType,
    this.shoppingDealsItemId,
    this.trackId,
    this.tagged,
    this.songs,
    this.hashtag,
    this.caption,
  });

  final String? sharePostId;
  final String title;
  final String description;
  final List<String> image;
  final String emoji;
  final List<String> videoUrl;
  final String coverImage;
  final bool status;
  final String? reelType;
  final String? shoppingDealsItemId;
  final String? trackId;
  final List<String>? tagged;
  final String? songs;
  final String? hashtag;
  final String? caption;
}

/// Repository contract for social reels
abstract class SocialReelRepository {
  Future<Either<Failure, Unit>> createReel(CreateReelParams params);
  Future<Either<Failure, bool>> updatePinStatus(int realPostId);
  Future<Either<Failure, Unit>> createReShareReel(
    CreateReShareReelParams params,
  );
  Future<Either<Failure, Unit>> createStory(CreateStoryParams params);
  Future<Either<Failure, ReelResponseModel>> getAllReels(
    GetAllReelsParams params,
  );
  // Future<Either<Failure, ReelResponseModel>> getAllExploreReels({
  //   int page = 1,
  //   int limit = 10,
  // });
  Future<Either<Failure, ReelResponseModel>> getAllExploreReels({
    int page = 1,
    int limit = 10,
    String search = '', // ✅ ADD THIS
  });
  Future<Either<Failure, ReelResponseModel>> getReelsByAuth(
    GetReelsByAuthParams params,
  );
  Future<Either<Failure, ReelResponseModel>> getLocalReelsByAuth({
    int page = 1,
    int limit = 10,
  });
  Future<Either<Failure, ReelResponseModel>> getGlobalReelsByAuth({
    int page = 1,
    int limit = 10,
  });
  Future<Either<Failure, ReelResponseModel>> getSavedReelsByAuth({
    int page = 1,
    int limit = 10,
  });
  // Future<Either<Failure, SearchHomeDataResponseModel>> searchHomeData(
  //   String search,
  // );

  Future<Either<Failure, SearchHomeDataResponseModel>> searchHomeData(
    String search, {
    String filter = "all", // ✅ default same behavior
  });
  Future<Either<Failure, SingleReelResponseModel>> getReelById(int realPostId);
  Future<Either<Failure, int?>> recordReelView({
    required int realPostId,
    required int viewBy,
    required bool status,
  });
  Future<Either<Failure, Unit>> updateReel(UpdateReelParams params);
  Future<Either<Failure, Unit>> deleteReel(String id);
  Future<Either<Failure, Unit>> markNotInterestedPost(int realPostId);
  // Future<Either<Failure, Unit>> saveOrUnsaveUserPost(int realPostId);
  Future<Either<Failure, String>> saveOrUnsaveUserPost(int realPostId);

  Future<Either<Failure, int?>> likeReel({
    required int realPostId,
    required int likeBy,
    required bool status,
  });
  Future<Either<Failure, Unit>> deleteLike(int realPostId);
  Future<Either<Failure, Unit>> shareReel({
    required int realPostId,
    required int shareBy,
    required bool status,
    int? shareTo,
  });
  Future<Either<Failure, CreateReelReportResponseModel>> createReelReport({
    required int realPostId,
    required String typeOfIssue,
    String description = '',
  });
  Future<Either<Failure, CreateReelReportResponseModel>> getReelReportById({
    required int reelReportsId,
  });
  Future<Either<Failure, Unit>> reportReel({
    required int realPostId,
    required String reason,
    required String reportType,
    required String issueDescription,
    String screenshot = '',
  });
  Future<Either<Failure, Unit>> createReelWhyPost({
    required int realPostId,
    required int reportBy,
    required String description,
  });
  Future<Either<Failure, Unit>> createPostToPromote({
    required int reelId,
    required int promotionDays,
    required int promotionAmount,
    String referenceNumber = '',
    Map<String, dynamic> metadata = const {},
    String paymentMethodId = '',
  });
  Future<Either<Failure, Unit>> giveReelDiamondCountLike(int realPostId);
  Future<Either<Failure, Unit>> giveReelRoseCountLike(int realPostId);
  Future<Either<Failure, StoryResponseModel>> getStoriesByAuth();
  Future<Either<Failure, StoryResponseModel>> getAllStories({
    int page = 1,
    int limit = 10,
  });
  Future<Either<Failure, Unit>> deleteStory(String id);

  Future<Either<Failure, Unit>> voteOnReel({
    required int realPostId,
    required String option,
    required bool status,
  });

  // AR methods
  Future<Either<Failure, ArCategoriesResponseModel>> getArCategories({
    int page = 1,
    int limit = 10,
  });
  Future<Either<Failure, ArObjectsResponseModel>> getArObjectsByCategory(
    int categoryId, {
    int page = 1,
    int limit = 10,
  });

  /// Get all AR objects without category filter
  Future<Either<Failure, ArObjectsResponseModel>> getAllArObjects({
    int page = 1,
    int limit = 10,
  });
}
