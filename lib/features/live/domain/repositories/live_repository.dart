import '../entities/guest_request.dart';
import '../entities/invite_guest.dart';
import '../entities/live_session_summary_data.dart';
import '../entities/moderator_control.dart';
import '../entities/moderator.dart';
import '../entities/live_stats.dart';
import '../entities/live_viewer.dart';
import '../entities/social_media_live.dart';
import '../entities/live_settings.dart';
import '../entities/live_comment.dart';
import '../entities/guest_invite_accept_result.dart';
import '../entities/live_share_data.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_recording.dart';

abstract class SocialMediaLiveRepository {
  Future<({List<SocialMediaLive> data, int currentPage, bool hasMore})>
  getAllSocialMediaLives({int page = 1, int limit = 10});

  Future<bool> inviteLiveGuests({
    required String liveId,
    required List<String> userIds,
    int? maxGuestSlots,
  });

  Future<void> inviteLiveGuest({
    required String liveId,
    required String userId,
  });

  /// Updates the host's guest-limit setting without re-sending invites.
  /// Host-only on the backend; broadcasts `live:guest-limit-updated` to the
  /// room on success.
  Future<int> updateGuestLimit({
    required String liveId,
    required int maxGuestSlots,
  });

  Future<GuestInviteAcceptResult> acceptLiveGuestInvite({
    required String liveId,
  });

  Future<void> declineLiveGuestInvite({required String liveId});

  Future<List<LiveViewer>> getLiveAudience(String liveId);

  Future<void> removeLiveAudience({
    required String liveId,
    required String userId,
  });

  Future<LiveStats> getLiveStats(String liveId);

  Future<SocialMediaLive> getSocialMediaLive(String liveId);

  Future<LiveSessionSummaryData> getSocialMediaLiveSummary(dynamic liveId);

  Future<bool> saveSocialMediaLive(String liveId);

  Future<bool> toggleHighlightLive(String liveId);

  Future<SocialMediaLive?> deleteSocialMediaLive(int liveId);

  Future<List<InviteGuest>> getInviteGuestList({required String liveId});

  Future<List<GuestRequest>> getGuestRequests({required String liveId});

  Future<void> requestToJoinLive({required String liveId});

  Future<void> acceptGuestRequest({
    required String liveId,
    required String userId,
  });

  Future<void> rejectGuestRequest({
    required String liveId,
    required String userId,
  });

  Future<({List<Moderator> moderators, List<Moderator> addMore})>
  getModerators({required String liveId, String? search});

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

  Future<ModeratorControl> getModeratorControls({
    required String liveId,
    required String userId,
  });

  Future<void> updateModeratorControls({
    required String liveId,
    required String userId,
    required ModeratorControl controls,
  });

  Future<bool> updateLiveCommentSettings({
    required String liveId,
    required LiveSettings settings,
  });

  Future<void> leaveCohost({required String liveId});

  Future<void> removeCohost({required String liveId, required String userId});

  Future<bool> sendLiveLike({required int liveId, required bool status});

  Future<bool> sendLiveComment({
    required int liveId,
    required int commentId,
    required String commentText,
  });

  Future<List<LiveComment>> getLiveComments(int liveId);

  /// Returns the server's authoritative (text, enabled) — may differ from
  /// what was sent, e.g. the backend forces enabled:false when text is
  /// empty.
  Future<({String text, bool enabled})> sendLiveAnnouncement({
    required String liveId,
    required String text,
    required bool enabled,
  });

  Future<bool> giveVirtualCoin({required int liveId, required int virtualCoin});

  Future<void> sendLiveGift({
    required String liveId,
    required String giftId,
    required int quantity,
  });

  Future<({String token, int uid})> getCoHostToken({
    required String liveId,
    required String userId,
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

  Future<List<SocialMediaLive>> getHighlightedLives({
    required String userId,
    int page = 1,
    int limit = 10,
  });

  Future<List<SocialMediaLive>> getSavedLives({int page = 1, int limit = 10});

  Future<LiveShareData> shareSocialMediaLive(String liveId);
}
