import 'dart:ui';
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

  /// Whether this tile should render as a rounded, inset card (the
  /// multi-guest grid look) as opposed to an edge-to-edge fullscreen tile
  /// (used when this participant is the only one live).
  final bool cardStyle;

  const LiveParticipantTile({
    super.key,
    required this.participant,
    required this.engine,
    required this.isLocal,
    required this.channelName,
    this.cardStyle = true,
  });

  @override
  Widget build(BuildContext context) {
    // Selector (not Consumer) so this tile only rebuilds when the one
    // cross-participant fact it needs — "is the host's camera paused" —
    // actually changes, instead of on every SocialMediaLiveProvider
    // notification (viewer-count polling, gift goals, etc). The
    // participant's own fields (isSpeaking, mic/camera state) already come
    // from the `participant` prop, which the parent grid rebuilds fresh.
    return Selector<SocialMediaLiveProvider, bool>(
      selector: (_, provider) => provider.participants.any(
        (p) => p.role == LiveParticipantRole.host && !p.isCameraEnabled,
      ),
      builder: (context, isHostPaused, _) {
        final canRenderVideo =
            participant.isVideoAvailable &&
            participant.isCameraEnabled &&
            (isLocal || participant.agoraUid > 0);
        final isSelfPaused =
            participant.role == LiveParticipantRole.host &&
            !participant.isCameraEnabled;
        final showPausedOverlay =
            isSelfPaused ||
            (participant.role == LiveParticipantRole.host && isHostPaused);

        // Agora's volume-indication callback keeps reporting the local
        // mic's raw capture level even after muteLocalAudioStream(true) —
        // it doesn't stop audio capture, only publishing — so isSpeaking
        // can still flip true while muted. Muted participants should never
        // show the speaking border/glow regardless of what isSpeaking says.
        final showSpeakingIndicator =
            participant.isSpeaking && !participant.isMicrophoneMuted;

        final borderRadius = cardStyle
            ? BorderRadius.circular(12.r)
            : BorderRadius.zero;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          key: ValueKey('tile_${participant.agoraUid}'),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: borderRadius,
            border: showSpeakingIndicator
                ? Border.all(color: const Color(0xFFFF467E), width: 2.w)
                : null,
          ),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Video
                if (canRenderVideo)
                  _buildVideo()
                else
                  _buildPlaceholder(showPausedOverlay),

                // Speaking Indicator (subtle glow, drawn under the name/mute
                // badges so it never obscures them)
                if (showSpeakingIndicator)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFFF467E,
                                ).withValues(alpha: 0.35),
                                blurRadius: 14,
                                spreadRadius: -4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // Name / role overlay
                Positioned(
                  bottom: 8.h,
                  left: 8.w,
                  right: 8.w,
                  child: _buildNameOverlay(),
                ),

                // Muted Indicator
                if (participant.isMicrophoneMuted)
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: _buildMutedIndicator(),
                  ),

                // Connecting Overlay
                if (participant.connectionState ==
                    LiveParticipantConnectionState.connecting)
                  _buildConnectingOverlay(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVideo() {
    if (isLocal) {
      return AgoraVideoView(
        controller: VideoViewController(
          rtcEngine: engine,
          canvas: const VideoCanvas(
            uid: 0,
            renderMode: RenderModeType.renderModeHidden,
            // Auto mirrors the front camera for a natural "mirror" self-view
            // (and correctly leaves the back camera un-mirrored). This only
            // affects the host's own local rendering — the actual published
            // stream viewers receive is never mirrored by Agora regardless.
            mirrorMode: VideoMirrorModeType.videoMirrorModeAuto,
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
                  'Camera is off',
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

  /// The host's display name is already shown at the top of the Live
  /// screen, so repeating it inside the video tile would be a duplicate —
  /// the host tile only gets a small role badge. Co-hosts/guests get a
  /// polished frosted pill with their name, since that identity isn't
  /// shown anywhere else on screen.
  Widget _buildNameOverlay() {
    final isHost = participant.role == LiveParticipantRole.host;

    if (isHost) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: _RoleBadge(label: 'HOST', color: Color(0xFFFF467E)),
      );
    }

    final name = participant.displayName.isNotEmpty
        ? participant.displayName
        : 'Co-host';

    return Align(
      alignment: Alignment.centerLeft,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Tiles range from a full-width rail cell down to a small
          // 4-column grid cell, so the name pill's text budget has to
          // shrink with the tile instead of assuming a fixed max width.
          final textMaxWidth = (constraints.maxWidth - 36.w).clamp(24.w, 96.w);
          return ClipRRect(
            borderRadius: BorderRadius.circular(20.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      participant.isMicrophoneMuted ? Icons.mic_off : Icons.mic,
                      color: Colors.white,
                      size: 11.w,
                    ),
                    SizedBox(width: 5.w),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: textMaxWidth),
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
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

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 9.sp,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
