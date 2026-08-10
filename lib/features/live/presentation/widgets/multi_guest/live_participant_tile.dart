import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:provider/provider.dart';

class LiveParticipantTile extends StatelessWidget {
  final LiveParticipant participant;
  final RtcEngine engine;
  final bool isLocal;
  final String channelName;

  const LiveParticipantTile({
    super.key,
    required this.participant,
    required this.engine,
    required this.isLocal,
    required this.channelName,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<SocialMediaLiveProvider>(
      builder: (context, provider, _) {
        final canRenderVideo =
            participant.isVideoAvailable &&
            participant.isCameraEnabled &&
            (isLocal || participant.agoraUid > 0);
        final isHostPaused = provider.participants.any(
          (p) => p.role == LiveParticipantRole.host && !p.isCameraEnabled,
        );
        final isSelfPaused =
            participant.role == LiveParticipantRole.host &&
            !participant.isCameraEnabled;
        final showPausedOverlay =
            isSelfPaused ||
            (participant.role == LiveParticipantRole.host && isHostPaused);

        return Container(
          key: ValueKey('tile_${participant.agoraUid}'),
          color: const Color(0xFF1A1A1A),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Video
              if (canRenderVideo)
                _buildVideo()
              else
                _buildPlaceholder(showPausedOverlay),

              // Overlay Info
              if (participant.role != LiveParticipantRole.host)
                Positioned(bottom: 8.h, left: 8.w, child: _buildBadge()),

              // Muted Indicator
              if (participant.isMicrophoneMuted)
                Positioned(top: 8.h, right: 8.w, child: _buildMutedIndicator()),

              // Connecting Overlay
              if (participant.connectionState ==
                  LiveParticipantConnectionState.connecting)
                _buildConnectingOverlay(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVideo() {
    debugPrint(
      '[LIVE_TILE][VIDEO_RENDER] uid=${participant.agoraUid} isLocal=$isLocal channel=$channelName',
    );
    if (isLocal) {
      return AgoraVideoView(
        controller: VideoViewController(
          rtcEngine: engine,
          canvas: const VideoCanvas(
            uid: 0,
            renderMode: RenderModeType.renderModeHidden,
            mirrorMode: VideoMirrorModeType.videoMirrorModeDisabled,
          ),
        ),
      );
    } else {
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: engine,
          canvas: VideoCanvas(
            uid: participant.agoraUid,
            renderMode: RenderModeType.renderModeHidden,
          ),
          connection: RtcConnection(channelId: channelName),
        ),
      );
    }
  }

  Widget _buildPlaceholder(bool isPaused) {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: Stack(
        alignment: Alignment.center,
        children: [
          participant.avatarUrl != null && participant.avatarUrl!.isNotEmpty
              ? ClipOval(
                  child: AppCachedNetworkImage(
                    imageUrl: participant.avatarUrl!,
                    width: 60.w,
                    height: 60.w,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => _buildInitials(),
                  ),
                )
              : _buildInitials(),
          if (!participant.isCameraEnabled)
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  isPaused ? 'Camera is off' : 'Camera is off',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInitials() {
    final initials = participant.displayName.isNotEmpty
        ? participant.displayName[0].toUpperCase()
        : '?';
    return Text(
      initials,
      style: GoogleFonts.poppins(
        color: Colors.white70,
        fontSize: 24.sp,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildBadge() {
    final isHost = participant.role == LiveParticipantRole.host;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isHost) ...[
            Icon(Icons.star, color: Colors.amber, size: 12.w),
            SizedBox(width: 4.w),
          ],
          Text(
            participant.displayName,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMutedIndicator() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Colors.black45,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.mic_off, color: Colors.white, size: 14.w),
    );
  }

  Widget _buildConnectingOverlay() {
    return Container(
      color: Colors.black45,
      child: const Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      ),
    );
  }
}
