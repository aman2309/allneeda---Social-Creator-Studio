import 'package:mr_amani_customer_app/core/presentation/models/live/guest_request_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/invite_guest_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/invite_live_guest_request.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/invite_live_guest_response.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_comment_settings_request_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_comment_settings_response_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/moderator_control_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/moderator_list_response.dart';
import 'package:mr_amani_customer_app/features/social_media_live/data/models/live_stats_model.dart';
import 'package:mr_amani_customer_app/features/social_media_live/data/models/live_viewer_model.dart';

import '../models/social_media_live_model.dart';

/// Response model for social media lives
class SocialMediaLiveResponseModel {
  const SocialMediaLiveResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
  });

  final bool success;
  final String message;
  final List<SocialMediaLiveModel> data;
  final SocialMediaLivePagination pagination;

  factory SocialMediaLiveResponseModel.fromJson(Map<String, dynamic> json) {
    return SocialMediaLiveResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map(
                (e) => SocialMediaLiveModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      pagination: SocialMediaLivePagination.fromJson(
        json['pagination'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

/// Pagination model for social media lives
class SocialMediaLivePagination {
  const SocialMediaLivePagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasMore,
  });

  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasMore;

  factory SocialMediaLivePagination.fromJson(Map<String, dynamic> json) {
    final currentPage = json['currentPage'] as int? ?? 1;
    final totalPages = json['totalPages'] as int? ?? 1;
    return SocialMediaLivePagination(
      currentPage: currentPage,
      totalPages: totalPages,
      totalItems: json['totalItems'] as int? ?? 0,
      itemsPerPage: json['itemsPerPage'] as int? ?? 10,
      hasMore: currentPage < totalPages,
    );
  }
}

/// Remote data source contract for social media live
abstract class SocialMediaLiveRemoteDataSource {
  /// Get all social media lives with pagination
  Future<SocialMediaLiveResponseModel> getAllSocialMediaLives({
    int page = 1,
    int limit = 10,
  });

  Future<InviteLiveGuestResponseModel> inviteLiveGuests({
    required String liveId,
    required InviteLiveGuestRequestModel request,
  });

  Future<LiveViewerResponseModel> getLiveAudience(
      String liveId,
      );

  Future<void> removeLiveAudience({
    required String liveId,
    required String userId,
  });
  Future<LiveStatsResponseModel> getLiveStats(
      String liveId,
      );


  // =========================
// INVITE GUEST LIST
// =========================

  Future<List<InviteGuestModel>> getInviteGuestList({
    required String liveId,
  });

// =========================
// REQUESTS
// =========================

  Future<List<GuestRequestModel>> getGuestRequests({
    required String liveId,
  });

  Future<void> acceptGuestRequest({
    required String liveId,
    required String userId,
  });

  Future<void> rejectGuestRequest({
    required String liveId,
    required String userId,
  });

// =========================
// MODERATORS
// =========================

  Future<ModeratorListResponse> getModerators({
    required String liveId,
    String? search,
  });

  Future<void> inviteModerator({
    required String liveId,
    required String userId,
  });

  Future<void> removeModerator({
    required String liveId,
    required String userId,
  });

// =========================
// MODERATOR CONTROLS
// =========================

  Future<ModeratorControlModel> getModeratorControls({
    required String liveId,
    required String userId,
  });

  Future<void> updateModeratorControls({
    required String liveId,
    required String userId,
    required ModeratorControlModel controls,
  });


// =========================
// COMMENT SETTING
// =========================

  Future<LiveCommentSettingsResponseModel> updateLiveCommentSettings({
    required String liveId,
    required LiveCommentSettingsRequestModel request,
  });
}
