import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/services/comment_manager.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/live_gift_bottom_sheet.dart';
import 'social_live_comment_list.dart';

/// Live viewer widget for users watching live streams
class LiveViewerWidget extends StatefulWidget {
  const LiveViewerWidget({
    super.key,
    required this.liveId,
    required this.liveMongoId,
    this.reelId,
    this.socialMediaLiveId,
    required this.liveTitle,
    required this.hostName,
    required this.audienceCount,
    // Agora / live config (from SocialMediaLiveModel) - not used when useAntMediaStream
    required this.channelName,
    required this.token,
    required this.remoteUid,
    required this.appId,
    this.isAudioOnly = false,
    this.hostAvatarUrl,
    this.liveThumbnailUrl,
    this.onHostOffline,
    this.hostId,
    this.isFollowed = false,
    this.onFollowTap,
    this.useAntMediaStream = false,
    this.antMediaStreamId,
  });

  final String liveId;

  /// MongoDB _id of the live (for addUser/viewer join API)
  final String liveMongoId;

  /// Reel ID for virtual coin gift API (giveVirtualCoinToReel) - used for reels
  final int? reelId;

  /// SocialMedia_Live ID for live gift API (giveVirtualCoin) - used for live streams
  final int? socialMediaLiveId;
  final String liveTitle;
  final String hostName;
  final int audienceCount;
  final String channelName;
  final String token;
  final int remoteUid;
  final String appId;
  final bool isAudioOnly;
  final String? hostAvatarUrl;
  final String? liveThumbnailUrl;
  final VoidCallback? onHostOffline;

  /// Host user ID (numeric string) for follow action
  final String? hostId;

  /// Whether current user is already following the host
  final bool isFollowed;

  /// Called when follow button is tapped (only when not already following)
  final VoidCallback? onFollowTap;

  /// When true, use Ant Media for playback instead of Agora (same UI layout)
  final bool useAntMediaStream;

  /// Stream ID for Ant Media (from antmedia_streamId when platform == "antmedia")
  final String? antMediaStreamId;

  @override
  State<LiveViewerWidget> createState() => _LiveViewerWidgetState();
}

class _LiveViewerWidgetState extends State<LiveViewerWidget> {
  final TextEditingController _commentController = TextEditingController();
  late final CommentManager _commentManager;

  RtcEngine? _engine;
  bool _isJoined = false;
  bool _hostOnline = true;
  int? _remoteUid;
  String? _joinedChannelName;
  bool _isPaused = false;

  /// Stored for removeUser API on leave (tab change, refresh, etc.)
  String? _userMongoId;

  @override
  void initState() {
    super.initState();
    _commentManager = CommentManager();
    _userMongoId = Provider.of<ProfileProvider?>(
      context,
      listen: false,
    )?.userProfile?.id;
    _initializeComments();
    if (!widget.useAntMediaStream) {
      _initializeAgoraViewer();
    } else {
      _isJoined = true; // Ant Media content handles its own loading state
      _registerViewerJoin();
    }
  }

  Future<void> _initializeComments() async {
    try {
      await _commentManager.initializeForLive(widget.liveId);
    } catch (e) {
      debugPrint('Failed to initialize comments: $e');
    }
  }

  /// Register viewer join with backend so host's audience count can update
  void _registerViewerJoin() {
    if (widget.liveMongoId.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        final profileProvider = Provider.of<ProfileProvider?>(
          context,
          listen: false,
        );
        final userMongoId = profileProvider?.userProfile?.id ?? _userMongoId;
        if (userMongoId == null || userMongoId.isEmpty) return;
        _userMongoId = userMongoId; // Store for remove on leave
        await ApiClient.instance.post(
          ApiEndpoints.addUserToSocialMediaLive(widget.liveMongoId),
          data: {'userId': userMongoId},
        );
        debugPrint(
          'LiveViewerWidget: Registered viewer join for audience count',
        );
      } catch (e) {
        debugPrint('LiveViewerWidget: Failed to register viewer join: $e');
      }
    });
  }

  /// Register viewer leave with backend (tab change, refresh, disconnect)
  void _registerViewerLeave() {
    if (widget.liveMongoId.isEmpty) return;
    final userMongoId = _userMongoId;
    if (userMongoId == null || userMongoId.isEmpty) return;
    // Fire-and-forget - don't await in dispose
    ApiClient.instance
        .post(
      ApiEndpoints.removeUserFromSocialMediaLive(widget.liveMongoId),
      data: {'userId': userMongoId},
    )
        .then(
          (_) => debugPrint(
        'LiveViewerWidget: Registered viewer leave for audience count',
      ),
    )
        .catchError(
          (e) => debugPrint(
        'LiveViewerWidget: Failed to register viewer leave: $e',
      ),
    );
  }

  Future<void> _initializeAgoraViewer() async {
    try {
      // Viewer side should use its own token, NOT the broadcaster token.
      // This mirrors the pre-comment implementation from SocialLiveStreamsPage:
      // - Fetch a viewer token for the specific channel via /Agora/generateAccessToken?channelName=...
      // - Join as audience with the UID returned by that endpoint.

      final appId = widget.appId;
      final channelName = widget.channelName;

      // Fetch viewer token from backend for this channel
      String? viewerToken;
      int viewerUid = 0;

      try {
        debugPrint(
          'LiveViewerWidget: Requesting viewer token for channel: $channelName',
        );
        final tokenResponse = await ApiClient.instance.get(
          ApiEndpoints.generateAgoraToken,
          queryParameters: {'channelName': channelName},
        );

        if (tokenResponse.statusCode == 200 && tokenResponse.data != null) {
          final data = tokenResponse.data as Map<String, dynamic>;
          viewerToken = (data['token'] as String? ?? '').trim();
          viewerUid = data['uid'] as int? ?? 0;

          debugPrint(
            'LiveViewerWidget: Viewer token received for channel $channelName (uid=$viewerUid)',
          );
        } else {
          debugPrint(
            'LiveViewerWidget: Failed to get viewer token - status=${tokenResponse.statusCode}',
          );
        }
      } on DioException catch (e) {
        debugPrint(
          'LiveViewerWidget: DioException while fetching viewer token - ${e.message}',
        );
        debugPrint('  - Response: ${e.response?.data}');
      } catch (e) {
        debugPrint('LiveViewerWidget: Error while fetching viewer token - $e');
      }

      // Fallback: if viewerToken is still null/empty, we cannot safely join
      if (viewerToken == null || viewerToken.isEmpty) {
        debugPrint(
          'LiveViewerWidget: Viewer token is empty, cannot join channel $channelName',
        );
        return;
      }

      _joinedChannelName = channelName;

      // Create and configure Agora engine for audience role
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(
        RtcEngineContext(
          appId: appId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );

      if (!(widget.isAudioOnly)) {
        await _engine!.enableVideo();
      } else {
        await _engine!.disableVideo();
      }

      await _engine!.setClientRole(role: ClientRoleType.clientRoleAudience);

      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) async {
            debugPrint(
              'LiveViewerWidget: Joined channel ${connection.channelId} as audience (uid=${connection.localUid})',
            );
            if (mounted) {
              setState(() {
                _isJoined = true;
                // Use broadcaster UID from model as initial remote UID hint
                _remoteUid = widget.remoteUid;
              });
              // Register viewer join with backend so host's audience count updates
              _registerViewerJoin();
              // Apply saved pause state now that we're joined
              if (_isPaused && _engine != null) {
                try {
                  await _engine!.muteAllRemoteAudioStreams(true);
                  await _engine!.muteAllRemoteVideoStreams(true);
                } catch (e) {
                  debugPrint(
                    'LiveViewerWidget: Failed to apply pause on join - $e',
                  );
                }
              }
            }
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            debugPrint(
              'LiveViewerWidget: Host/user joined - uid=$remoteUid in channel ${connection.channelId}',
            );
            if (mounted) {
              setState(() {
                _remoteUid = remoteUid;
                _hostOnline = true;
              });
            }
          },
          onUserOffline: (connection, remoteUid, reason) {
            debugPrint(
              'LiveViewerWidget: Host/user went offline - uid=$remoteUid, reason=$reason',
            );
            if (mounted) {
              setState(() {
                _hostOnline = false;
              });
            }
            widget.onHostOffline?.call();
          },
          onError: (err, msg) {
            debugPrint('LiveViewerWidget: Agora error $err - $msg');
          },
        ),
      );

      // Join the live channel as audience
      await _engine!.joinChannel(
        token: viewerToken,
        channelId: channelName,
        uid: viewerUid,
        options: ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          clientRoleType: ClientRoleType.clientRoleAudience,
          publishCameraTrack: false,
          publishMicrophoneTrack: false,
        ),
      );
    } catch (e) {
      debugPrint('LiveViewerWidget: Failed to initialize Agora viewer - $e');
    }
  }

  @override
  void dispose() {
    _registerViewerLeave(); // Remove from audience count (tab change, refresh, etc.)
    _commentController.dispose();
    _commentManager.dispose();
    try {
      // Ensure playback is unmuted before disposing so future sessions are clean
      if (_engine != null && _isPaused) {
        _engine!.muteAllRemoteAudioStreams(false);
        _engine!.muteAllRemoteVideoStreams(false);
      }
      _engine?.leaveChannel();
      _engine?.release();
    } catch (e) {
      debugPrint('LiveViewerWidget: Error while disposing Agora engine - $e');
    }
    super.dispose();
  }

  Future<void> _setPaused(bool value) async {
    if (mounted) {
      setState(() {
        _isPaused = value;
      });
    }

    // Only apply mute/unmute when engine exists and we've joined the channel
    if (_engine == null || !_isJoined) {
      return;
    }

    try {
      await _engine!.muteAllRemoteAudioStreams(value);
      await _engine!.muteAllRemoteVideoStreams(value);
    } catch (e) {
      debugPrint('LiveViewerWidget: Failed to toggle pause state - $e');
      if (mounted) {
        setState(() {
          _isPaused = !value; // Revert on failure
        });
      }
    }
  }

  void _togglePause() {
    _setPaused(!_isPaused);
  }

  Future<void> _sendComment(String message, BuildContext context) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    try {
      final profileProvider = context.mounted
          ? Provider.of<ProfileProvider?>(context, listen: false)
          : null;
      final baseName = (profileProvider?.profileName ?? '').trim();
      final userProfile = profileProvider?.userProfile;
      final displayName = baseName.isNotEmpty
          ? baseName
          : (userProfile != null
          ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
          : 'User');
      final effectiveName = displayName.isNotEmpty ? displayName : 'User';

      await _commentManager.addComment(
        userName: effectiveName,
        message: trimmed,
        userAvatarUrl: profileProvider?.profileImagePath.isNotEmpty == true
            ? profileProvider!.profileImagePath
            : null,
        userId: profileProvider?.userProfile?.userId.toString(),
      );
      _commentController.clear();
    } catch (e) {
      debugPrint('Failed to send comment: $e');
      // TODO: Show error snackbar
    }
  }

  Future<void> _sendHeart(BuildContext context) async {
    try {
      final profileProvider = context.mounted
          ? Provider.of<ProfileProvider?>(context, listen: false)
          : null;
      final baseName = (profileProvider?.profileName ?? '').trim();
      final userProfile = profileProvider?.userProfile;
      final displayName = baseName.isNotEmpty
          ? baseName
          : (userProfile != null
          ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
          : 'User');
      final effectiveName = displayName.isNotEmpty ? displayName : 'User';

      await _commentManager.sendHeart(
        userName: effectiveName,
        userAvatarUrl: profileProvider?.profileImagePath.isNotEmpty == true
            ? profileProvider!.profileImagePath
            : null,
        userId: profileProvider?.userProfile?.userId.toString(),
      );
    } catch (e) {
      debugPrint('Failed to send heart: $e');
    }
  }

  void _showGiftPicker(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider?>(
      context,
      listen: false,
    );
    final balance = profileProvider?.userProfile?.virtualCoin ?? 0;
    LiveGiftBottomSheet.show(
      context,
      reelId: widget.reelId,
      socialMediaLiveId: widget.socialMediaLiveId,
      userBalance: balance,
      onGiftSent: (gift) {
        if (!context.mounted) return;
        LiveGiftBottomSheet.showGiftSentOverlay(context, gift);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _commentManager,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Live content: video view for video streams, thumbnail/avatar for audio-only
            Positioned.fill(child: _buildLiveContent()),

            // Top overlay with host info and follow/close actions (Figma-style)
            // Positioned(
            //   top: 0,
            //   left: 0,
            //   right: 0,
            //   child: Container(
            //     padding: EdgeInsets.only(
            //       // Push below dashboard header (tab bar) to avoid overlap
            //       top: MediaQuery.of(context).padding.top + 96.h,
            //       left: 16.w,
            //       right: 16.w,
            //       bottom: 12.h,
            //     ),
            //     decoration: BoxDecoration(
            //       gradient: LinearGradient(
            //         begin: Alignment.topCenter,
            //         end: Alignment.bottomCenter,
            //         colors: [
            //           Colors.black.withOpacity(0.70),
            //           Colors.black.withOpacity(0.0),
            //         ],
            //       ),
            //     ),
            //     child: Row(
            //       crossAxisAlignment: CrossAxisAlignment.center,
            //       children: [
            //         // Pause / play button (Agora only)
            //         // if (!widget.useAntMediaStream)
            //         //   GestureDetector(
            //         //     onTap: _togglePause,
            //         //     child: Container(
            //         //       width: 36.w,
            //         //       height: 36.w,
            //         //       decoration: BoxDecoration(
            //         //         color: Colors.black.withOpacity(0.65),
            //         //         shape: BoxShape.circle,
            //         //       ),
            //         //       child: Icon(
            //         //         _isPaused ? Icons.play_arrow : Icons.pause,
            //         //         color: Colors.white,
            //         //         size: 20.w,
            //         //       ),
            //         //     ),
            //         //   ),
            //         if (!widget.useAntMediaStream) SizedBox(width: 10.w),
            //         // Host avatar
            //         Container(
            //           width: 40.w,
            //           height: 40.w,
            //           decoration: BoxDecoration(
            //             color: Colors.white.withOpacity(0.2),
            //             shape: BoxShape.circle,
            //           ),
            //           child: widget.hostAvatarUrl != null
            //               ? ClipOval(
            //                   child: Image.network(
            //                     widget.hostAvatarUrl!,
            //                     fit: BoxFit.cover,
            //                     errorBuilder: (context, error, stackTrace) =>
            //                         _buildAvatarPlaceholder(),
            //                   ),
            //                 )
            //               : _buildAvatarPlaceholder(),
            //         ),
            //         SizedBox(width: 10.w),
            //         // Name + title
            //         Expanded(
            //           child: Column(
            //             crossAxisAlignment: CrossAxisAlignment.start,
            //             mainAxisSize: MainAxisSize.min,
            //             children: [
            //               Row(
            //                 children: [
            //                   Expanded(
            //                     child: Text(
            //                       widget.hostName,
            //                       maxLines: 1,
            //                       overflow: TextOverflow.ellipsis,
            //                       style: GoogleFonts.poppins(
            //                         color: Colors.white,
            //                         fontSize: 14.sp,
            //                         fontWeight: FontWeight.w600,
            //                       ),
            //                     ),
            //                   ),
            //                 ],
            //               ),
            //               SizedBox(height: 2.h),
            //               Text(
            //                 widget.liveTitle,
            //                 maxLines: 1,
            //                 overflow: TextOverflow.ellipsis,
            //                 style: GoogleFonts.poppins(
            //                   color: Colors.white.withOpacity(0.8),
            //                   fontSize: 11.sp,
            //                   fontWeight: FontWeight.w400,
            //                 ),
            //               ),
            //             ],
            //           ),
            //         ),
            //
            //         // if (!widget.isFollowed && widget.hostId != null) ...[
            //           SizedBox(width: 8.w),
            //           GestureDetector(
            //             onTap: widget.onFollowTap,
            //             child: Container(
            //               padding: EdgeInsets.symmetric(
            //                 horizontal: 12.w,
            //                 vertical: 6.h,
            //               ),
            //               decoration: BoxDecoration(
            //                 color: const Color(0xFFFF467E),
            //                 borderRadius: BorderRadius.circular(20.r),
            //               ),
            //               child: Text(
            //                 'Follow',
            //                 style: GoogleFonts.poppins(
            //                   color: Colors.white,
            //                   fontSize: 11.sp,
            //                   fontWeight: FontWeight.w600,
            //                 ),
            //               ),
            //             ),
            //           ),
            //         // ],
            //       ],
            //     ),
            //   ),
            // ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 96.h,
                  left: 18.w,
                  right: 18.w,
                  bottom: 14.h,
                ),
                // padding: EdgeInsets.only(
                //   // Push below dashboard header (tab bar) to avoid overlap
                //   top: MediaQuery.of(context).padding.top + 96.h,
                //   left: 16.w,
                //   right: 16.w,
                //   bottom: 12.h,
                // ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.70),
                      Colors.black.withOpacity(0.0),
                    ],
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Host Avatar
                    Container(
                      width: 48.w,
                      height: 48.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                      ),
                      child: widget.hostAvatarUrl != null
                          ? ClipOval(
                        child: Image.network(
                          widget.hostAvatarUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _buildAvatarPlaceholder(),
                        ),
                      )
                          : _buildAvatarPlaceholder(),
                    ),

                    SizedBox(width: 12.w),

                    // Host Name
                    Expanded(
                      child: Text(
                        widget.hostName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),

                    SizedBox(width: 12.w),

                    // Follow Button
                    GestureDetector(
                      onTap: widget.onFollowTap,
                      child: Container(
                        height: 42.h,
                        padding: EdgeInsets.symmetric(horizontal: 22.w),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.20),
                          borderRadius: BorderRadius.circular(22.r),
                          border: Border.all(
                            color: Colors.white,
                            width: 1.2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Follow",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Comments overlay (scrolling list) above caption area - moved down
            ListenableBuilder(
              listenable: _commentManager,
              builder: (context, child) {
                return Positioned(
                  left: 16.w,
                  right: 16.w,
                  bottom: 160.h,
                  child: SizedBox(
                    height: 140.h,
                    child: _commentManager.comments.isNotEmpty
                        ? SocialLiveCommentList(
                      comments: _commentManager.comments,
                    )
                        : Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        'No comments yet',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Bottom caption + comment input (Figma-style)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                  top: 10.h,
                  bottom: 12.h + MediaQuery.of(context).padding.bottom,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.85),
                      Colors.black.withOpacity(0.0),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Caption / description line
                    Text(
                      widget.liveTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    // Sound / music row (static text for now)
                    Row(
                      children: [
                        const Icon(
                          Icons.music_note,
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            'Original audio • ${widget.hostName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    // Comment input row
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 40.h,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.25),
                              ),
                            ),
                            child: TextField(
                              controller: _commentController,
                              style: GoogleFonts.poppins(
                                fontSize: 13.sp,
                                color: Colors.white,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Comment...',
                                hintStyle: GoogleFonts.poppins(
                                  fontSize: 13.sp,
                                  color: Colors.white.withOpacity(0.55),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 8.h,
                                ),
                                border: InputBorder.none,
                              ),
                              textInputAction: TextInputAction.send,
                              onSubmitted: (value) =>
                                  _sendComment(value, context),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        // Horizontal actions: comment count, heart, rose, diamond, share
                        ListenableBuilder(
                          listenable: _commentManager,
                          builder: (context, _) => _ActionIcon(
                            icon: Icons.chat_bubble_outline,
                            label: '${_commentManager.commentCount}',
                          ),
                        ),
                        SizedBox(width: 10.w),
                        GestureDetector(
                          onTap: () => _sendHeart(context),
                          child: ListenableBuilder(
                            listenable: _commentManager,
                            builder: (context, _) => _ActionIcon(
                              icon: Icons.favorite_border,
                              label: '${_commentManager.heartCount}',
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        GestureDetector(
                          onTap: () => _showGiftPicker(context),
                          child: ListenableBuilder(
                            listenable: _commentManager,
                            builder: (context, _) => _ActionIcon(
                              icon: Icons.card_giftcard,
                              label:
                              (_commentManager.roseCount +
                                  _commentManager.diamondCount) >
                                  0
                                  ? '${_commentManager.roseCount + _commentManager.diamondCount}'
                                  : 'Gift',
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        const _ActionIcon(icon: Icons.share, label: 'Share'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build main content: video view for video streams, audio-only UI for audio streams.
  Widget _buildLiveContent() {
    // Ant Media stream: use same UI shell (video or audio-only overlay)
    // if (widget.useAntMediaStream &&
    //     widget.antMediaStreamId != null &&
    //     widget.antMediaStreamId!.isNotEmpty) {
    //   return AntMediaVideoContent(
    //     streamId: widget.antMediaStreamId!,
    //     isAudioOnly: widget.isAudioOnly,
    //     hostAvatarUrl: widget.hostAvatarUrl,
    //     liveThumbnailUrl: widget.liveThumbnailUrl,
    //   );
    // }
    //
    final joined = _engine != null && _isJoined && _hostOnline;

    // Audio-only: no video track to show; display thumbnail/avatar and "LIVE" badge
    if (widget.isAudioOnly) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 200.w,
                    height: 200.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFF467E),
                        width: 3.w,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF467E).withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child:
                      widget.liveThumbnailUrl != null &&
                          widget.liveThumbnailUrl!.isNotEmpty
                          ? Image.network(
                        widget.liveThumbnailUrl!,
                        fit: BoxFit.cover,
                        width: 200.w,
                        height: 200.w,
                        errorBuilder: (_, __, ___) =>
                            _buildAudioOnlyAvatar(),
                      )
                          : widget.hostAvatarUrl != null &&
                          widget.hostAvatarUrl!.isNotEmpty
                          ? Image.network(
                        widget.hostAvatarUrl!,
                        fit: BoxFit.cover,
                        width: 200.w,
                        height: 200.w,
                        errorBuilder: (_, __, ___) =>
                            _buildAudioOnlyAvatar(),
                      )
                          : _buildAudioOnlyAvatar(),
                    ),
                  ),
                  Positioned(
                    bottom: 8.h,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.mic, color: Colors.white, size: 14.w),
                          SizedBox(width: 4.w),
                          Text(
                            'LIVE',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              Text(
                _hostOnline && joined
                    ? 'Listening to audio live'
                    : _hostOnline
                    ? 'Joining audio live...'
                    : 'Audio live has ended',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                widget.liveTitle,
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 14.sp,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // Video: show Agora remote view when joined, else placeholder
    if (joined) {
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: _engine!,
          canvas: VideoCanvas(
            uid: _remoteUid ?? widget.remoteUid,
            renderMode: RenderModeType.renderModeHidden,
          ),
          connection: RtcConnection(
            channelId: _joinedChannelName ?? widget.channelName,
          ),
        ),
      );
    }

    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.live_tv, color: Colors.white, size: 64.w),
            SizedBox(height: 16.h),
            Text(
              _hostOnline ? 'Joining live stream...' : 'Live stream has ended',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              widget.liveTitle,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 16.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioOnlyAvatar() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: Icon(
        Icons.person,
        color: Colors.white.withOpacity(0.7),
        size: 80.w,
      ),
    );
  }

  Widget _buildAvatarPlaceholder() {
    return Center(
      child: Icon(
        Icons.person,
        color: Colors.white.withOpacity(0.7),
        size: 20.w,
      ),
    );
  }
}

/// Single icon + label for action buttons (bottom row), matching reel-style UI.
class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.55),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 18.w),
        ),
        SizedBox(height: 2.h),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

