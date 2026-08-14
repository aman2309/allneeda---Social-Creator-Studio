import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';

/// Renders a single host/co-host tile for an audio-only live session:
/// an avatar circle, name/role overlay, mic-mute badge, and a speaking
/// glow — the audio counterpart of `LiveParticipantTile`, deliberately
/// without any video rendering. This tile never inspects
/// `isCameraEnabled`/`isVideoAvailable` — an audio co-host never publishes
/// a camera track, so those fields (which default to `true`) are simply
/// irrelevant here rather than something that needs to be forced false
/// upstream for this widget to behave correctly.
class AudioParticipantTile extends StatelessWidget {
  final LiveParticipant participant;

  /// Whether this tile should render as a rounded, inset card (the
  /// multi-guest grid look) as opposed to an edge-to-edge fullscreen tile
  /// (used when this participant is the only one live).
  final bool cardStyle;

  const AudioParticipantTile({
    super.key,
    required this.participant,
    this.cardStyle = true,
  });

  @override
  Widget build(BuildContext context) {
    // Same mute-aware guard as LiveParticipantTile: a muted participant
    // should never show the speaking border/glow, regardless of any
    // stale/ambient volume still being reported for them.
    final showSpeakingIndicator =
        participant.isSpeaking && !participant.isMicrophoneMuted;

    final borderRadius = cardStyle
        ? BorderRadius.circular(12.r)
        : BorderRadius.zero;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      key: ValueKey('audio_tile_${participant.agoraUid}'),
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
            _buildAvatar(),

            // Speaking indicator (subtle glow, drawn under the name/mute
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

            // Muted indicator
            if (participant.isMicrophoneMuted)
              Positioned(top: 8.h, right: 8.w, child: _buildMutedIndicator()),

            // Connecting overlay
            if (participant.connectionState ==
                LiveParticipantConnectionState.connecting)
              _buildConnectingOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = (constraints.maxHeight * 0.4).clamp(40.0, 88.0);
            return participant.avatarUrl != null &&
                    participant.avatarUrl!.isNotEmpty
                ? ClipOval(
                    child: AppCachedNetworkImage(
                      imageUrl: participant.avatarUrl!,
                      width: size,
                      height: size,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) =>
                          _buildInitials(size),
                    ),
                  )
                : _buildInitials(size);
          },
        ),
      ),
    );
  }

  Widget _buildInitials(double size) {
    final initials = participant.displayName.isNotEmpty
        ? participant.displayName[0].toUpperCase()
        : '?';
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFF3A3A3A),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: GoogleFonts.poppins(
          color: Colors.white70,
          fontSize: size * 0.4,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// The host's display name is already shown at the top of the Live
  /// screen, so repeating it inside the tile would be a duplicate — the
  /// host tile only gets a small role badge. Co-hosts/guests get a
  /// polished frosted pill with their name, since that identity isn't
  /// shown anywhere else on screen.
  Widget _buildNameOverlay() {
    final isHost = participant.role == LiveParticipantRole.host;

    if (isHost) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: _AudioRoleBadge(label: 'HOST', color: Color(0xFFFF467E)),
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

class _AudioRoleBadge extends StatelessWidget {
  const _AudioRoleBadge({required this.label, required this.color});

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
