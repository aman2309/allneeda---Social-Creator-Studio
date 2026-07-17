import '../datasources/live_remote_data_source.dart';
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
  }) async {
    final response = await _remoteDataSource.inviteLiveGuests(
      liveId: liveId,
      request: InviteLiveGuestRequestModel(userIds: userIds),
    );
    return response.success;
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
  Future<List<InviteGuest>> getInviteGuestList({required String liveId}) async {
    return await _remoteDataSource.getInviteGuestList(liveId: liveId);
  }

  @override
  Future<List<GuestRequest>> getGuestRequests({required String liveId}) async {
    return await _remoteDataSource.getGuestRequests(liveId: liveId);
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
      return LiveComment(
        id: e.id,
        userName: user?.fullName ?? 'User',
        userAvatarUrl: user?.userImage,
        message: e.commentText,
        userId: user?.id ?? '',
        type: LiveInteractionType.comment,
      );
    }).toList();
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
}
