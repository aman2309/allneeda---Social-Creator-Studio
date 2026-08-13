import 'package:flutter/cupertino.dart';

import '../../domain/entities/guest_invite_accept_result.dart';
import '../datasources/live_remote_data_source.dart';
import '../../domain/entities/live_recording.dart';
import '../../domain/repositories/live_repository.dart';
import '../../domain/entities/guest_request.dart';
import '../../domain/entities/invite_guest.dart';
import '../../domain/entities/moderator_control.dart';
import '../../domain/entities/moderator.dart';
import '../../domain/entities/live_stats.dart';
import '../../domain/entities/live_viewer.dart';
import '../../domain/entities/social_media_live.dart';
import '../../domain/entities/live_settings.dart';
import '../models/invite_live_guest_request.dart';
import '../models/live_comment_settings_request_model.dart';
import '../models/moderator_control_model.dart';
import '../models/send_live_like_request.dart';
import '../models/send_live_comment_request.dart';
import '../../domain/entities/live_comment.dart';
import '../../domain/entities/live_session_summary_data.dart';
import '../../domain/entities/live_share_data.dart';

class SocialMediaLiveRepositoryImpl implements SocialMediaLiveRepository {
  SocialMediaLiveRepositoryImpl(this._remoteDataSource);

  final SocialMediaLiveRemoteDataSource _remoteDataSource;

  @override
  Future<({List<SocialMediaLive> data, int currentPage, bool hasMore})>
  getAllSocialMediaLives({int page = 1, int limit = 10}) async {
    final response = await _remoteDataSource.getAllSocialMediaLives(
      page: page,
      limit: limit,
    );
    return (
      data: response.data,
      currentPage: response.pagination.currentPage,
      hasMore: response.pagination.hasMore,
    );
  }

  @override
  Future<bool> inviteLiveGuests({
    required String liveId,
    required List<String> userIds,
    int? maxGuestSlots,
  }) async {
    final response = await _remoteDataSource.inviteLiveGuests(
      liveId: liveId,
      request: InviteLiveGuestRequestModel(
        userIds: userIds,
        maxGuestSlots: maxGuestSlots,
      ),
    );
    return response.success;
  }

  @override
  Future<void> inviteLiveGuest({
    required String liveId,
    required String userId,
  }) {
    return _remoteDataSource.inviteLiveGuest(liveId: liveId, userId: userId);
  }

  @override
  Future<int> updateGuestLimit({
    required String liveId,
    required int maxGuestSlots,
  }) {
    return _remoteDataSource.updateGuestLimit(
      liveId: liveId,
      maxGuestSlots: maxGuestSlots,
    );
  }

  @override
  Future<GuestInviteAcceptResult> acceptLiveGuestInvite({
    required String liveId,
  }) {
    return _remoteDataSource.acceptLiveGuestInvite(liveId: liveId);
  }

  @override
  Future<void> declineLiveGuestInvite({required String liveId}) {
    return _remoteDataSource.declineLiveGuestInvite(liveId: liveId);
  }

  @override
  Future<List<LiveViewer>> getLiveAudience(String liveId) async {
    final response = await _remoteDataSource.getLiveAudience(liveId);
    return response.data;
  }

  @override
  Future<void> removeLiveAudience({
    required String liveId,
    required String userId,
  }) async {
    await _remoteDataSource.removeLiveAudience(liveId: liveId, userId: userId);
  }

  @override
  Future<LiveStats> getLiveStats(String liveId) async {
    final response = await _remoteDataSource.getLiveStats(liveId);
    return response.data;
  }

  @override
  Future<SocialMediaLive> getSocialMediaLive(String liveId) async {
    return await _remoteDataSource.getSocialMediaLive(liveId);
  }

  @override
  Future<LiveSessionSummaryData> getSocialMediaLiveSummary(
    dynamic liveId,
  ) async {
    final response = await _remoteDataSource.getSocialMediaLiveSummary(liveId);
    final data = response.data!;
    return LiveSessionSummaryData(
      liveId: liveId.toString(),
      socialMediaLiveId: data.socialMediaLiveId,
      totalViews: data.totalViews,
      likes: data.likes,
      comments: data.comments,
      shares: data.shares,
      newFollowers: data.newFollowers,
      peakViewers: data.peakViewers,
      giftsEarned: data.giftsEarned,
      downloads: data.downloads,
      duration: data.duration,
      isEnded: data.isEnded,
      recordingUrl: data.recordingUrl,
      isSaved: data.isSaved,
      isHighlighted: data.isHighlighted,
    );
  }

  @override
  Future<bool> saveSocialMediaLive(String liveId) {
    return _remoteDataSource.saveSocialMediaLive(liveId);
  }

  @override
  Future<bool> toggleHighlightLive(String liveId) {
    return _remoteDataSource.toggleHighlightLive(liveId);
  }

  @override
  Future<SocialMediaLive?> deleteSocialMediaLive(int liveId) async {
    return await _remoteDataSource.deleteSocialMediaLive(liveId);
  }

  @override
  Future<List<InviteGuest>> getInviteGuestList({required String liveId}) async {
    return await _remoteDataSource.getInviteGuestList(liveId: liveId);
  }

  @override
  Future<List<GuestRequest>> getGuestRequests({required String liveId}) async {
    return await _remoteDataSource.getGuestRequests(liveId: liveId);
  }

  @override
  Future<void> requestToJoinLive({required String liveId}) async {
    await _remoteDataSource.requestToJoinLive(liveId: liveId);
  }

  @override
  Future<void> acceptGuestRequest({
    required String liveId,
    required String userId,
  }) async {
    await _remoteDataSource.acceptGuestRequest(liveId: liveId, userId: userId);
  }

  @override
  Future<void> rejectGuestRequest({
    required String liveId,
    required String userId,
  }) async {
    await _remoteDataSource.rejectGuestRequest(liveId: liveId, userId: userId);
  }

  @override
  Future<void> leaveCohost({required String liveId}) async {
    await _remoteDataSource.leaveCohost(liveId: liveId);
  }

  @override
  Future<void> removeCohost({
    required String liveId,
    required String userId,
  }) async {
    await _remoteDataSource.removeCohost(liveId: liveId, userId: userId);
  }

  @override
  Future<({List<Moderator> moderators, List<Moderator> addMore})>
  getModerators({required String liveId, String? search}) async {
    final response = await _remoteDataSource.getModerators(
      liveId: liveId,
      search: search,
    );
    return (moderators: response.moderators, addMore: response.addMore);
  }

  @override
  Future<void> inviteModerator({
    required String liveId,
    required String userId,
  }) async {
    await _remoteDataSource.inviteModerator(liveId: liveId, userId: userId);
  }

  @override
  Future<void> acceptModeratorInvite({required String liveId}) async {
    await _remoteDataSource.acceptModeratorInvite(liveId: liveId);
  }

  @override
  Future<void> declineModeratorInvite({required String liveId}) async {
    await _remoteDataSource.declineModeratorInvite(liveId: liveId);
  }

  @override
  Future<void> removeModerator({
    required String liveId,
    required String userId,
  }) async {
    await _remoteDataSource.removeModerator(liveId: liveId, userId: userId);
  }

  @override
  Future<ModeratorControl> getModeratorControls({
    required String liveId,
    required String userId,
  }) async {
    return await _remoteDataSource.getModeratorControls(
      liveId: liveId,
      userId: userId,
    );
  }

  @override
  Future<void> updateModeratorControls({
    required String liveId,
    required String userId,
    required ModeratorControl controls,
  }) async {
    await _remoteDataSource.updateModeratorControls(
      liveId: liveId,
      userId: userId,
      controls: ModeratorControlModel(
        canRemoveViewers: controls.canRemoveViewers,
        canAddModerator: controls.canAddModerator,
        canInviteGuests: controls.canInviteGuests,
        canAcceptGuestRequests: controls.canAcceptGuestRequests,
        canAddEffects: controls.canAddEffects,
        canShareLive: controls.canShareLive,
      ),
    );
  }

  @override
  Future<bool> updateLiveCommentSettings({
    required String liveId,
    required LiveSettings settings,
  }) async {
    final response = await _remoteDataSource.updateLiveCommentSettings(
      liveId: liveId,
      request: LiveCommentSettingsRequestModel(
        allowComments: settings.allowComments,
        filterComment: FilterCommentRequest(
          filterUnkind: settings.filterUnkind,
          filterCommunityFlagged: settings.filterCommunityFlagged,
        ),
        muteDuration: settings.muteDuration,
        blockedKeywords: settings.blockedKeywords,
        about: AboutRequest(
          description: settings.aboutDescription,
          showIntro: settings.showIntro,
        ),
        allowLiveGift: settings.allowLiveGift,
        ranking: settings.ranking,
        privacy: settings.privacy,
      ),
    );
    return response.success;
  }

  @override
  Future<bool> sendLiveLike({required int liveId, required bool status}) async {
    final response = await _remoteDataSource.sendLiveLike(
      SendLiveLikeRequest(socialMediaLiveId: liveId, status: status),
    );
    return response.success;
  }

  @override
  Future<bool> sendLiveComment({
    required int liveId,
    required int commentId,
    required String commentText,
  }) async {
    final response = await _remoteDataSource.sendLiveComment(
      SendLiveCommentRequest(
        socialMediaLiveId: liveId,
        commentId: commentId,
        commentText: commentText,
      ),
    );
    return response.success;
  }

  @override
  Future<List<LiveComment>> getLiveComments(int liveId) async {
    final response = await _remoteDataSource.getAllLiveComments(liveId);
    return response.data.map((e) {
      final user = e.commentBy ?? e.createdBy;

      final isSticker = e.commentText.startsWith('[sticker]');
      final stickerUrl =
          isSticker ? e.commentText.replaceFirst('[sticker]', '') : null;

      return LiveComment(
        id: e.id,
        userName: user?.fullName ?? 'User',
        userAvatarUrl: user?.userImage,
        message: isSticker ? 'sent a sticker' : e.commentText,
        userId: user?.id ?? '',
        type:
            isSticker
                ? LiveInteractionType.sticker
                : LiveInteractionType.comment,
        stickerUrl: stickerUrl,
      );
    }).toList();
  }

  @override
  Future<({String text, bool enabled})> sendLiveAnnouncement({
    required String liveId,
    required String text,
    required bool enabled,
  }) {
    return _remoteDataSource.sendLiveAnnouncement(
      liveId: liveId,
      text: text,
      enabled: enabled,
    );
  }

  @override
  Future<bool> giveVirtualCoin({
    required int liveId,
    required int virtualCoin,
  }) async {
    try {
      await _remoteDataSource.giveVirtualCoin(
        liveId: liveId,
        virtualCoin: virtualCoin,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<({String token, int uid})> getCoHostToken({
    required String liveId,
    required String userId,
  }) async {
    debugPrint('[LIVE_REPO][COHOST_TOKEN_START] liveId=$liveId userId=$userId');
    try {
      // STATIC TESTING FALLBACK:
      // If liveId is 'debug_static', return a mock token or let it fail to see the error log.
      if (liveId == 'debug_static') {
        return (token: 'YOUR_TEMP_AGORA_TOKEN', uid: 0);
      }

      final response = await _remoteDataSource.getCoHostToken(
        liveId: liveId,
        userId: userId,
      );
      final data = response['data'] as Map<String, dynamic>;
      final result = (token: data['token'] as String, uid: data['uid'] as int);
      debugPrint('[LIVE_REPO][COHOST_TOKEN_SUCCESS] uid=${result.uid}');
      return result;
    } catch (e) {
      debugPrint('[LIVE_REPO][COHOST_TOKEN_ERROR] $e');

      // If we are testing statically and the API doesn't exist yet,
      // uncomment the line below and put a real temporary token from Agora Console.
      // return (token: "PASTE_TOKEN_HERE", uid: 0);

      rethrow;
    }
  }

  @override
  Future<void> sendLiveGift({
    required String liveId,
    required String giftId,
    required int quantity,
  }) async {
    await _remoteDataSource.sendLiveGift(
      liveId: liveId,
      giftId: giftId,
      quantity: quantity,
    );
  }

  @override
  Future<String?> startCloudRecording({
    required String liveId,
    required String channelName,
    required int hostAgoraUid,
  }) async {
    final response = await _remoteDataSource.startCloudRecording(
      liveId: liveId,
      channelName: channelName,
      hostAgoraUid: hostAgoraUid,
    );
    return response;
  }

  @override
  Future<bool> stopCloudRecording({required String liveId}) async {
    return _remoteDataSource.stopCloudRecording(liveId: liveId);
  }

  @override
  Future<bool> publishLiveReplay({
    required String liveId,
    String? localFilePath,
    String? title,
    String? description,
  }) async {
    return _remoteDataSource.publishLiveReplay(
      liveId: liveId,
      localFilePath: localFilePath,
      title: title,
      description: description,
    );
  }

  @override
  Future<bool> discardLiveRecording({required String liveId}) async {
    return _remoteDataSource.discardLiveRecording(liveId: liveId);
  }

  @override
  Future<LiveRecordingStatus> getLiveRecordingStatus(String liveId) async {
    return _remoteDataSource.getLiveRecordingStatus(liveId);
  }

  @override
  Future<List<SocialMediaLive>> getHighlightedLives({
    required String userId,
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _remoteDataSource.getHighlightedLives(
      userId: userId,
      page: page,
      limit: limit,
    );
    return response.data;
  }

  @override
  Future<List<SocialMediaLive>> getSavedLives({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _remoteDataSource.getSavedLives(
      page: page,
      limit: limit,
    );
    return response.data;
  }

  @override
  Future<LiveShareData> shareSocialMediaLive(String liveId) {
    return _remoteDataSource.shareSocialMediaLive(liveId);
  }
}
