import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/social_reel_repository.dart';
import '../datasources/social_reel_remote_data_source.dart';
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

/// Repository implementation for social reels
class SocialReelRepositoryImpl implements SocialReelRepository {
  SocialReelRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final SocialReelRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, Unit>> createReel(CreateReelParams params) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final request = CreateReelRequestModel(
        title: params.title,
        description: params.description,
        image: params.image,
        emoji: params.emoji,
        videoUrl: params.videoUrl,
        coverImage: params.coverImage,
        status: params.status,
        reelType: params.reelType,
        postType: params.postType,
        songs: params.songs,
        trackId: params.trackId,
        songImage: params.songImage,
        caption: params.caption,
        hashtag: params.hashtag,
        shareTo: params.shareTo,
        tiktokOptions: params.tiktokOptions,
        shoppingDealsItemId: params.shoppingDealsItemId,
        tagged: params.tagged,
        businessTag: params.businessTag,
        effectImage: params.effectImage,
        effectName: params.effectName,
        isEffectApplied: params.isEffectApplied,
        deviceInfo: params.deviceInfo,
        moodBackground: params.moodBackground,
        emotionTag: params.emotionTag,
        contentType: params.contentType ?? ContentType.none,
        voteEnabled: params.voteEnabled,
        voteOptions: params.voteOptions,
        voteExpiry: params.voteExpiry,
        challengeEffectName: params.challengeEffectName,
        location: params.location,
        link: params.link,
        isVisibility: params.isVisibility,
        textPostContent: params.textPostContent,
        policies: params.policies,
        allowComments: params.allowComments,
        allowReuseOfContent: params.allowReuseOfContent,
        contentDisclosureAds: params.contentDisclosureAds,
        alternativeText: params.alternativeText,
        aiGeneratedContent: params.aiGeneratedContent,
        identifySimilarProducts: params.identifySimilarProducts,
        allowVisualSearch: params.allowVisualSearch,
        saveToDevice: params.saveToDevice,
        saveWithWatermark: params.saveWithWatermark,
        audienceControl: params.audienceControl,
        allowDownload: params.allowDownload,
      );

      await remoteDataSource.createReel(request);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updatePinStatus(int realPostId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      /// 🔥 CALL API (REMOTE DATASOURCE)
      final response = await remoteDataSource.updatePinStatus(realPostId);

      /// 🔥 SAFE PARSE
      if (response['data'] == null) {
        return Left(ServerFailure(message: "Invalid response"));
      }

      final bool isPinned = response['data']['pinVideo'] == true;

      return Right(isPinned);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> createReShareReel(
    CreateReShareReelParams params,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final request = CreateReShareReelRequestModel(
        sharePostId: params.sharePostId,
        title: params.title,
        description: params.description,
        image: params.image,
        emoji: params.emoji,
        videoUrl: params.videoUrl,
        coverImage: params.coverImage,
        status: params.status,
        reelType: params.reelType,
        shoppingDealsItemId: params.shoppingDealsItemId,
        trackId: params.trackId,
        tagged: params.tagged,
        songs: params.songs,
        hashtag: params.hashtag,
        caption: params.caption,
      );

      await remoteDataSource.createReShareReel(request);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> createStory(CreateStoryParams params) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final request = CreateStoryRequestModel(
        title: params.title,
        description: params.description,
        image: params.image,
        emoji: params.emoji,
        videoUrl: params.videoUrl,
        coverImage: params.coverImage,
        status: params.status,
        postType: params.postType,
        songs: params.songs,
        trackId: params.trackId,
        songImage: params.songImage,
        caption: params.caption,
        hashtag: params.hashtag,
        tagged: params.tagged,
        effectImage: params.effectImage,
        effectName: params.effectName,
        isEffectApplied: params.isEffectApplied,
        deviceInfo: params.deviceInfo,
        moodBackground: params.moodBackground,
        emotionTag: params.emotionTag,
        contentType: params.contentType ?? ContentType.none,
        voteEnabled: params.voteEnabled,
        voteOptions: params.voteOptions,
        voteExpiry: params.voteExpiry,
        challengeEffectName: params.challengeEffectName,
        location: params.location,
        link: params.link,
        isVisibility: params.isVisibility,
        allowUserToDownload: params.allowDownload,
      );

      await remoteDataSource.createStory(request);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ReelResponseModel>> getAllReels(
    GetAllReelsParams params,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getAllReels(
        page: params.page,
        limit: params.limit,
        search: params.search,
        status: params.status,
        sortBy: params.sortBy,
        sortOrder: params.sortOrder,
        createdBy: params.createdBy,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  // @override
  // Future<Either<Failure, ReelResponseModel>> getAllExploreReels({
  //   int page = 1,
  //   int limit = 10,
  // }) async {
  //   if (!await networkInfo.isConnected) {
  //     return const Left(NetworkFailure(message: 'No internet connection'));
  //   }
  //
  //   try {
  //     final response = await remoteDataSource.getAllExploreReels(
  //       page: page,
  //       limit: limit,
  //     );
  //     return Right(response);
  //   } on ServerException catch (e) {
  //     return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
  //   } on NetworkException catch (e) {
  //     return Left(NetworkFailure(message: e.message));
  //   } catch (e) {
  //     return Left(UnknownFailure(message: e.toString()));
  //   }
  // }
  @override
  Future<Either<Failure, ReelResponseModel>> getAllExploreReels({
    int page = 1,
    int limit = 10,
    String search = '', // ✅ ADD THIS
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getAllExploreReels(
        page: page,
        limit: limit,
        search: search, // ✅ PASS HERE
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, int?>> recordReelView({
    required int realPostId,
    required int viewBy,
    required bool status,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final updatedViewCount = await remoteDataSource.recordReelView(
        realPostId: realPostId,
        viewBy: viewBy,
        status: status,
      );

      return Right(updatedViewCount);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ReelResponseModel>> getReelsByAuth(
    GetReelsByAuthParams params,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getReelsByAuth(
        page: params.page,
        limit: params.limit,
        status: params.status,
        sortBy: params.sortBy,
        sortOrder: params.sortOrder,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ReelResponseModel>> getLocalReelsByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getLocalReelsByAuth(
        page: page,
        limit: limit,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ReelResponseModel>> getGlobalReelsByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getGlobalReelsByAuth(
        page: page,
        limit: limit,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ReelResponseModel>> getSavedReelsByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getSavedReelsByAuth(
        page: page,
        limit: limit,
      );
      return Right(response);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  // @override
  // Future<Either<Failure, SearchHomeDataResponseModel>> searchHomeData(
  //   String search,
  // ) async {
  //   if (!await networkInfo.isConnected) {
  //     return const Left(NetworkFailure(message: 'No internet connection'));
  //   }
  //
  //   try {
  //     final response = await remoteDataSource.searchHomeData(search);
  //     return Right(response);
  //   } on NotFoundException catch (e) {
  //     return Left(ServerFailure(message: e.message, statusCode: 404));
  //   } on ServerException catch (e) {
  //     return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
  //   } on NetworkException catch (e) {
  //     return Left(NetworkFailure(message: e.message));
  //   } catch (e) {
  //     return Left(UnknownFailure(message: e.toString()));
  //   }
  // }

  @override
  Future<Either<Failure, SearchHomeDataResponseModel>> searchHomeData(
    String search, {
    String filter = "all", // ✅ default safe
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.searchHomeData(
        search,
        filter: filter, // ✅ MAIN FIX
      );

      return Right(response);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, SingleReelResponseModel>> getReelById(
    int realPostId,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getReelById(realPostId);
      return Right(response);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateReel(UpdateReelParams params) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final request = UpdateReelRequestModel(
        title: params.title,
        description: params.description,
        image: params.image,
        emozi: params.emozi,
        videoUrl: params.videoUrl,
        coverImage: params.coverImage,
        status: params.status,
        reelType: params.reelType,
        shoppingDealsItemId: params.shoppingDealsItemId,
        tagged: params.tagged,
        songs: params.songs,
        hashtag: params.hashtag,
        caption: params.caption,
      );

      await remoteDataSource.updateReel(params.id, request);
      return const Right(unit);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteReel(String id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.deleteReel(id);
      return const Right(unit);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> markNotInterestedPost(int realPostId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.markNotInterestedPost(realPostId);
      return const Right(unit);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  // @override
  // Future<Either<Failure, Unit>> saveOrUnsaveUserPost(int realPostId) async {
  //   if (!await networkInfo.isConnected) {
  //     return const Left(NetworkFailure(message: 'No internet connection'));
  //   }
  //
  //   try {
  //     await remoteDataSource.saveOrUnsaveUserPost(realPostId);
  //     return const Right(unit);
  //   } on NotFoundException catch (e) {
  //     return Left(ServerFailure(message: e.message, statusCode: 404));
  //   } on ServerException catch (e) {
  //     return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
  //   } on NetworkException catch (e) {
  //     return Left(NetworkFailure(message: e.message));
  //   } catch (e) {
  //     return Left(UnknownFailure(message: e.toString()));
  //   }
  // }
  @override
  Future<Either<Failure, String>> saveOrUnsaveUserPost(int realPostId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      // 👇 remote se message lo
      final response = await remoteDataSource.saveOrUnsaveUserPost(realPostId);

      return Right(response); // ✅ message return
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, int?>> likeReel({
    required int realPostId,
    required int likeBy,
    required bool status,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final realPostLikeId = await remoteDataSource.likeReel(
        realPostId: realPostId,
        likeBy: likeBy,
        status: status,
      );
      return Right(realPostLikeId);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteLike(int realPostId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.deleteLike(realPostId);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> shareReel({
    required int realPostId,
    required int shareBy,
    required bool status,
    int? shareTo,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.shareReel(
        realPostId: realPostId,
        shareBy: shareBy,
        status: status,
        shareTo: shareTo,
      );
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CreateReelReportResponseModel>> createReelReport({
    required int realPostId,
    required String typeOfIssue,
    String description = '',
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.createReelReport(
        CreateReelReportRequestModel(
          realPostId: realPostId,
          typeOfIssue: typeOfIssue,
          description: description,
        ),
      );

      if (!response.success) {
        return Left(ServerFailure(message: response.message));
      }

      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CreateReelReportResponseModel>> getReelReportById({
    required int reelReportsId,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getReelReportById(reelReportsId);

      if (!response.success) {
        return Left(ServerFailure(message: response.message));
      }

      return Right(response);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> reportReel({
    required int realPostId,
    required String reason,
    required String reportType,
    required String issueDescription,
    String screenshot = '',
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.reportReel(
        realPostId,
        ReportReelRequestModel(
          reason: reason,
          reportType: reportType,
          issueDescription: issueDescription,
          screenshot: screenshot,
        ),
      );
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> createReelWhyPost({
    required int realPostId,
    required int reportBy,
    required String description,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final request = CreateReelWhyPostRequestModel(
        realPostId: realPostId,
        reportBy: reportBy,
        description: description,
      );

      await remoteDataSource.createReelWhyPost(request);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> createPostToPromote({
    required int reelId,
    required int promotionDays,
    required int promotionAmount,
    String referenceNumber = '',
    Map<String, dynamic> metadata = const {},
    String paymentMethodId = '',
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final request = CreateReelPromoteRequestModel(
        promotionDays: promotionDays,
        promotionAmount: promotionAmount,
        referenceNumber: referenceNumber,
        metadata: metadata,
        paymentMethodId: paymentMethodId,
      );
      await remoteDataSource.createPostToPromote(reelId, request);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> giveReelDiamondCountLike(int realPostId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.giveReelDiamondCountLike(realPostId);
      return const Right(unit);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> giveReelRoseCountLike(int realPostId) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.giveReelRoseCountLike(realPostId);
      return const Right(unit);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, StoryResponseModel>> getStoriesByAuth() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getStoriesByAuth();
      return Right(response);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, StoryResponseModel>> getAllStories({
    int page = 1,
    int limit = 10,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getAllStories(
        page: page,
        limit: limit,
      );
      return Right(response);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteStory(String id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.deleteStory(id);
      return const Right(unit);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> voteOnReel({
    required int realPostId,
    required String option,
    required bool status,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.voteOnReel(
        realPostId: realPostId,
        option: option,
        status: status,
      );
      return const Right(unit);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ArCategoriesResponseModel>> getArCategories({
    int page = 1,
    int limit = 10,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final result = await remoteDataSource.getArCategories(
        page: page,
        limit: limit,
      );
      return Right(result);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ArObjectsResponseModel>> getArObjectsByCategory(
    int categoryId, {
    int page = 1,
    int limit = 10,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final result = await remoteDataSource.getArObjectsByCategory(
        categoryId,
        page: page,
        limit: limit,
      );
      return Right(result);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ArObjectsResponseModel>> getAllArObjects({
    int page = 1,
    int limit = 10,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final result = await remoteDataSource.getAllArObjects(
        page: page,
        limit: limit,
      );
      return Right(result);
    } on NotFoundException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: 404));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
