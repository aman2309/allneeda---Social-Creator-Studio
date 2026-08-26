import '../models/send_live_like_request.dart';
import '../models/send_live_like_response.dart';
import '../models/send_live_comment_request.dart';
import '../models/send_live_comment_response.dart';
import '../models/get_live_comments_response.dart';
import '../models/invite_live_guest_request.dart';
import '../models/invite_live_guest_response.dart';
import '../../domain/entities/guest_invite_accept_result.dart';
import '../models/live_comment_settings_request_model.dart';
import '../models/live_comment_settings_response_model.dart';
import '../models/moderator_control_model.dart';
import '../models/moderator_list_response.dart';
import '../models/live_stats_model.dart';
import '../models/live_viewer_model.dart';
import '../models/guest_request_model.dart';
import '../models/invite_guest_model.dart';
import '../models/social_media_live_model.dart';
import '../models/live_summary_response_model.dart';
import '../../domain/entities/live_share_data.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_recording.dart';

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
      data:
          (json['data'] as List<dynamic>?)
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

  Future<void> inviteLiveGuest({
    required String liveId,
    required String userId,
  });

  /// PATCH the host's guest-limit setting outside of an invite call. Returns
  /// the persisted value echoed back by the server.
  Future<int> updateGuestLimit({
    required String liveId,
    required int maxGuestSlots,
  });

  Future<GuestInviteAcceptResult> acceptLiveGuestInvite({
    required String liveId,
  });

  Future<void> declineLiveGuestInvite({required String liveId});

  Future<LiveViewerResponseModel> getLiveAudience(String liveId);

  Future<void> removeLiveAudience({
    required String liveId,
    required String userId,
  });
  Future<LiveStatsResponseModel> getLiveStats(String liveId);

  Future<SocialMediaLiveModel> getSocialMediaLive(String liveId);

  Future<LiveSummaryResponseModel> getSocialMediaLiveSummary(dynamic liveId);

  Future<bool> saveSocialMediaLive(String liveId);

  Future<bool> toggleHighlightLive(String liveId);

  Future<SocialMediaLiveModel?> deleteSocialMediaLive(int liveId);

  // =========================
  // INVITE GUEST LIST
  // =========================

  Future<List<InviteGuestModel>> getInviteGuestList({required String liveId});

  // =========================
  // REQUESTS
  // =========================

  Future<List<GuestRequestModel>> getGuestRequests({required String liveId});

  Future<void> requestToJoinLive({required String liveId});

  Future<void> acceptGuestRequest({
    required String liveId,
    required String userId,
  });

  Future<void> rejectGuestRequest({
    required String liveId,
    required String userId,
  });

  Future<void> leaveCohost({required String liveId});

  Future<void> removeCohost({required String liveId, required String userId});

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

  Future<void> acceptModeratorInvite({required String liveId});

  Future<void> declineModeratorInvite({required String liveId});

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

  Future<SendLiveLikeResponse> sendLiveLike(SendLiveLikeRequest request);

  Future<SendLiveCommentResponse> sendLiveComment(
    SendLiveCommentRequest request,
  );

  Future<GetLiveCommentsResponse> getAllLiveComments(int liveId);

  Future<({String text, bool enabled})> sendLiveAnnouncement({
    required String liveId,
    required String text,
    required bool enabled,
  });

  Future<void> giveVirtualCoin({required int liveId, required int virtualCoin});

  Future<Map<String, dynamic>> getCoHostToken({
    required String liveId,
    required String userId,
  });

  Future<void> sendLiveGift({
    required String liveId,
    required String giftId,
    required int quantity,
  });

  Future<String?> startCloudRecording({
    required String liveId,
    required String channelName,
    required int hostAgoraUid,
  });

  Future<bool> stopCloudRecording({required String liveId});

  Future<bool> publishLiveReplay({
    required String liveId,
    String? localFilePath,
    String? title,
    String? description,
  });

  Future<bool> discardLiveRecording({required String liveId});

  Future<LiveRecordingStatus> getLiveRecordingStatus(String liveId);

  Future<String?> fetchLiveDownloadUrl(String liveId);

  Future<SocialMediaLiveResponseModel> getHighlightedLives({
    required String userId,
    int page = 1,
    int limit = 10,
  });

  Future<SocialMediaLiveResponseModel> getSavedLives({
    int page = 1,
    int limit = 10,
  });

  Future<LiveShareData> shareSocialMediaLive(String liveId);
}
