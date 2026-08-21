import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/features/live/data/models/social_media_live_model.dart';
import 'package:provider/provider.dart';
import '../widgets/live_viewer_widget.dart';
import '../../domain/entities/guest_invite_accept_result.dart';
import '../../domain/entities/moderator_control.dart';

/// Full interactive live viewing screen.
class SocialLiveViewingPage extends StatelessWidget {
  final SocialMediaLiveModel liveStream;
  final bool isFollowed;
  final VoidCallback? onFollowTap;
  final VoidCallback onHostOffline;

  const SocialLiveViewingPage({
    super.key,
    required this.liveStream,
    required this.isFollowed,
    this.onFollowTap,
    required this.onHostOffline,
    this.invitedCohostCredentials,
    this.moderatorControls,
  });

  final GuestInviteAcceptResult? invitedCohostCredentials;
  final ModeratorControl? moderatorControls;

  @override
  Widget build(BuildContext context) {
    final hostUserId = liveStream.createdBy?.userId;
    final hostMongoId = liveStream.createdBy?.id;
    final hostIdStr = hostMongoId?.isNotEmpty == true
        ? hostMongoId
        : hostUserId?.toString();

    // Ant Media logic
    final platform = (liveStream.platform ?? '').trim().toLowerCase();
    final isAntMedia =
        platform == 'antmedia' &&
        (liveStream.antmediaStreamId ?? '').trim().isNotEmpty;
    final antMediaRoomId = isAntMedia
        ? (liveStream.antmediaRoomId ?? '').trim()
        : null;
    final antMediaStreamId = isAntMedia
        ? (antMediaRoomId != null && antMediaRoomId.isNotEmpty
              ? antMediaRoomId
              : (liveStream.antmediaStreamId ?? '').trim())
        : null;

    void handleLiveEnded() {
      if (!context.mounted) return;

      // Invitation flows may not have a durable page underneath the live route.
      // Send an invited co-host to a known-good app destination when the host
      // ends the session, instead of revealing that transient/blank route.
      // AppRoutes.socialNavigation (not the bare AppRoutes.dashboard route) is
      // used here because it's the only route that mounts SocialMainNavigationPage,
      // the shell that owns the bottom nav bar — landing on the shell-less
      // dashboard route left the bottom nav missing on every other tab too.
      if (invitedCohostCredentials != null) {
        context.go(AppRoutes.socialNavigation);
        return;
      }

      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.socialNavigation);
      }
    }

    return Scaffold(
      backgroundColor: Colors.black,
      // LiveViewerWidget owns its own keyboard-avoidance for its comment
      // bar (it animates that bar's position directly instead of relying
      // on a Scaffold resize). Leaving this outer Scaffold's default resize
      // on would shrink/relayout the whole live view on every keystroke —
      // on-screen keyboards change height slightly as their suggestion
      // strip updates — producing a visible blink while typing.
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        top: false, // Live content usually goes behind status bar
        child: LiveViewerWidget(
          key: ValueKey('viewer_${liveStream.id}_viewing'),
          liveId: liveStream.socialMediaLiveId.toString(),
          liveMongoId: liveStream.id,
          socialMediaLiveId: liveStream.socialMediaLiveId,
          liveTitle: liveStream.liveSubject,
          hostName: liveStream.createdBy != null
              ? '${liveStream.createdBy!.firstName} ${liveStream.createdBy!.lastName}'
              : 'Host',
          audienceCount: liveStream.audienceCount,
          channelName: liveStream.channelName,
          token: liveStream.token,
          remoteUid: liveStream.uid,
          appId: liveStream.appId,
          isAudioOnly: liveStream.isAudioOnly,
          hostAvatarUrl: liveStream.createdBy?.userImage,
          liveThumbnailUrl: liveStream.profilePic,
          onHostOffline: onHostOffline,
          hostId: hostIdStr,
          isFollowed: isFollowed,
          onFollowTap: onFollowTap,
          useAntMediaStream: isAntMedia,
          antMediaStreamId: antMediaStreamId,
          showUI: true, // Show full interactive UI as per design
          onClose: () => context.pop(),
          onLiveEnded: handleLiveEnded,
          startTime: liveStream.createdAt,
          endTime: liveStream.status ? null : liveStream.updatedAt,
          isEnded: !liveStream.status,
          invitedCohostCredentials: invitedCohostCredentials,
          moderatorControls: moderatorControls,
          onAvatarTap: (userId) {
            if (userId == null || userId.isEmpty) return;

            final profileProvider = context.read<ProfileProvider>();
            final myId =
                profileProvider.userProfile?.id ??
                profileProvider.userProfile?.userId.toString();
            final isOwnProfile = myId == userId;

            context.push(
              AppRoutes.socialUserProfile,
              extra: {
                'userId': userId,
                'userName': liveStream.createdBy != null
                    ? '${liveStream.createdBy!.firstName} ${liveStream.createdBy!.lastName}'
                    : 'Host',
                'userAvatar': liveStream.createdBy?.userImage ?? '',
                'isFollowed': isFollowed,
                'isOwnProfile': isOwnProfile,
              },
            );
          },
        ),
      ),
    );
  }
}
