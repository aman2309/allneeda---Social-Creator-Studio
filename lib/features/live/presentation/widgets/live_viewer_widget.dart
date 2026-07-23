import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_gift_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_sticker_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/share/live_share_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/live/data/services/live_socket_service.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/emoji_picker_widget.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/live_viewer_rtc_controller.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/multi_guest/adaptive_live_video_grid.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_status.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_session_timer.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_cached_network_image.dart';
import 'social_live_comment_list.dart';
import 'live_reaction_effects_overlay.dart';
import '../../domain/entities/guest_invite_accept_result.dart';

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
    required this.channelName,
    required this.token,
    required this.remoteUid,
    required this.appId,
    this.isAudioOnly = false,
    this.hostAvatarUrl,
    this.liveThumbnailUrl,
    this.onHostOffline,
    this.hostId,
    this.isEnded = false,
    this.useAntMediaStream = false,
    this.antMediaStreamId,
    this.externalIsPaused,
    this.showUI = true,
    this.onClose,
    this.showCloseButton = true,
    this.topOffset,
    this.startTime,
    this.endTime,
    this.onAvatarTap,
    this.onFollowTap,
    this.isFollowed = false,
    this.invitedCohostCredentials,
  });

  final String liveId;
  final String liveMongoId;
  final int? reelId;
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
  final String? hostId;
  final bool isEnded;
  final bool useAntMediaStream;
  final String? antMediaStreamId;

  /// Externally controlled pause state (for previews)
  final bool? externalIsPaused;

  /// Whether to show the full interactive UI (comments, input, etc.)
  final bool showUI;

  /// Callback when the close/exit button is tapped
  final VoidCallback? onClose;

  /// Whether to show the close/exit button in the top bar
  final bool showCloseButton;

  /// Custom top offset for the header overlay. If null, uses safe area + 10.h
  final double? topOffset;

  /// Real start time of the live session to calculate elapsed duration
  final DateTime? startTime;

  /// End time of the live session (if ended)
  final DateTime? endTime;

  final void Function(String? userId)? onAvatarTap;
  final VoidCallback? onFollowTap;
  final bool isFollowed;
  final GuestInviteAcceptResult? invitedCohostCredentials;

  @override
  State<LiveViewerWidget> createState() => _LiveViewerWidgetState();
}

class _LiveViewerWidgetState extends State<LiveViewerWidget>
    with WidgetsBindingObserver {
  final TextEditingController _commentController = TextEditingController();
  late final CommentManager _commentManager;
  late final LiveViewerRtcController _rtcController;
  SocialMediaLiveProvider? _liveProvider;
  bool _isSoundEnabled = true;
  final FocusNode _commentFocusNode = FocusNode();

  bool _isJoined = false;
  bool _isInitializingAgora = false;
  String? _joinedChannelName;
  bool _internalIsPaused = false;
  String? _statusMessage;
  String? _agoraError;

  bool _isMuted = false;

  int get effectiveRemoteUid => widget.remoteUid;

  /// Stored for removeUser API on leave (tab change, refresh, etc.)
  String? _userMongoId;

  // For design-match timer
  bool _isTyping = false;

  /// Normalizes DigitalOcean Spaces URLs coming back from the API
  String _fixUrl(String? url) => UrlUtil.fixDigitalOceanUrl(url);

  StreamSubscription? _onAcceptedSub;
  StreamSubscription? _onRemovedSub;
  bool _invitedCohostPromotionStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _commentManager = sl<CommentManager>();
    _rtcController = LiveViewerRtcController(sl<LiveSocketService>());
    _rtcController.addListener(_onRtcUpdate);

    _userMongoId = Provider.of<ProfileProvider?>(
      context,
      listen: false,
    )?.userProfile?.id;

    _initializeComments();
    _initSocket();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _liveProvider = context.read<SocialMediaLiveProvider>();
        _liveProvider?.setCurrentUserId(_userMongoId);
        _liveProvider?.addListener(_onLiveProviderUpdate);
        _tryStartInvitedCohost();

        _onAcceptedSub = _liveProvider?.onAccepted.listen((event) {
          if (!mounted) return;
          final profile = Provider.of<ProfileProvider?>(context, listen: false);
          final String selfMongoId = profile?.userProfile?.id ?? '';
          final String selfNumericId =
              profile?.userProfile?.userId.toString() ?? '';

          if (event.userId == selfMongoId || event.userId == selfNumericId) {
            _rtcController.promoteToCoHost(
              liveId: widget.liveMongoId,
              userId: selfMongoId,
              userName: profile?.profileName ?? 'Me',
              userAvatar: profile?.profileImagePath,
              seatIndex: event.seatIndex,
              provider: _liveProvider!,
            );
          }
        });

        _onRemovedSub = _liveProvider?.onRemoved.listen((_) {
          if (!mounted) return;
          if (_rtcController.currentRole == LiveParticipantRole.coHost) {
            _rtcController.demoteToAudience();
            AppSnackbar.showInfo('Host removed you from the stage');
          }
        });
      }
    });

    if (!widget.isEnded) {
      WakelockPlus.enable();
      if (!widget.useAntMediaStream) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _initializeAgoraViewer();
        });
      } else {
        _isJoined = true;
        _registerViewerJoin();
      }
    }

    _commentController.addListener(() {
      final isTyping = _commentController.text.trim().isNotEmpty;
      if (isTyping != _isTyping) {
        if (mounted) {
          setState(() {
            _isTyping = isTyping;
          });
        }
      }
    });
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }

  void _onLiveProviderUpdate() {
    if (_liveProvider != null) {
      final status = _liveProvider!.sessionStatus;
      _rtcController.onSessionStatusChanged(status);

      // Auto-pop when live ends or becomes terminal as requested by the user
      if (status.isTerminal) {
        if (mounted && widget.onClose != null) {
          widget.onClose!();
        }
      }
    }
  }

  Future<void> _initSocket() async {
    try {
      final token = await TokenStorage.getAccessToken();
      final roomId =
          (widget.socialMediaLiveId != null && widget.socialMediaLiveId! > 0)
          ? widget.socialMediaLiveId.toString()
          : widget.liveMongoId;

      if (token != null && mounted) {
        final provider = context.read<SocialMediaLiveProvider>();
        provider.getLiveStats(widget.liveMongoId);
        await provider.initSocket(
          baseUrl: AppConstants.baseUrl,
          accessToken: token,
        );
        if (widget.externalIsPaused == false ||
            widget.externalIsPaused == null) {
          await provider.joinLiveRoom(roomId);
        }
      }
    } catch (e) {
      debugPrint('LiveViewerWidget: Socket init error - $e');
    }
  }

  Future<void> _initializeComments() async {
    try {
      if (widget.socialMediaLiveId != null) {
        await _commentManager.initializeForLive(
          widget.liveId,
          socialMediaLiveId: widget.socialMediaLiveId!,
        );
      } else {
        await _commentManager.initializeForLive(
          widget.liveId,
          socialMediaLiveId: 0,
        );
      }
    } catch (e) {
      debugPrint('Failed to initialize comments: $e');
    }
  }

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
        _userMongoId = userMongoId;
        await ApiClient.instance.post(
          ApiEndpoints.addUserToSocialMediaLive(widget.liveMongoId),
          data: {'userId': userMongoId},
        );
      } catch (e) {
        debugPrint('LiveViewerWidget: Failed to register viewer join: $e');
      }
    });
  }

  void _registerViewerLeave() {
    if (widget.liveMongoId.isEmpty) return;
    final userMongoId = _userMongoId;
    if (userMongoId == null || userMongoId.isEmpty) return;
    ApiClient.instance
        .post(
          ApiEndpoints.removeUserFromSocialMediaLive(widget.liveMongoId),
          data: {'userId': userMongoId},
        )
        .catchError(
          (e) => debugPrint(
            'LiveViewerWidget: Failed to register viewer leave: $e',
          ),
        );
  }

  void _onRtcUpdate() {
    if (mounted) {
      setState(() {
        _isJoined = _rtcController.isJoined;
      });

      // joinChannel() returns before Agora emits onJoinChannelSuccess. For an
      // accepted host invitation, promotion must be retried from that event;
      // otherwise the co-host tile is shown but the camera is never published.
      if (_rtcController.isJoined && widget.invitedCohostCredentials != null) {
        unawaited(_tryStartInvitedCohost());
      }
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _rtcController.engine?.muteAllRemoteAudioStreams(_isMuted);
  }

  Future<void> _initializeAgoraViewer() async {
    if (widget.channelName.isEmpty || widget.isEnded) {
      return;
    }
    if (_isInitializingAgora) return;
    _isInitializingAgora = true;

    try {
      if (mounted) {
        setState(() {
          _isJoined = false;
          _agoraError = null;
          _statusMessage = "Authorizing...";
        });
      }

      final inviteCredentials = widget.invitedCohostCredentials;
      final String channelName = widget.channelName.trim().replaceAll(
        RegExp(r'[^a-zA-Z0-9!#\$%&()+;:\-\?=@\[\]\^_\{\}\|~,.]'),
        '',
      );

      if (channelName.isEmpty) return;
      _joinedChannelName = channelName;

      String? viewerToken;
      int viewerUid = 0;

      // Always fetch audience token for the main live channel first
      try {
        final tokenResponse = await ApiClient.instance
            .get(
              ApiEndpoints.generateAgoraToken,
              queryParameters: {'channelName': channelName},
            )
            .timeout(const Duration(seconds: 4));

        if (tokenResponse.statusCode == 200 && tokenResponse.data != null) {
          final data = tokenResponse.data as Map<String, dynamic>;
          viewerToken = (data['token']?.toString() ?? '').trim();
          final rawUid = data['uid'];
          if (rawUid is int) {
            viewerUid = rawUid;
          } else if (rawUid is String) {
            viewerUid = int.tryParse(rawUid) ?? 0;
          }
        }
      } catch (e) {
        debugPrint('Fallback token fetch error: $e');
      }

      if (viewerToken == null || viewerToken.isEmpty) {
        viewerToken = widget.token.trim();
        viewerUid = 0;
      }

      if (viewerToken.isEmpty) {
        if (mounted) {
          setState(() {
            _agoraError = "Connection failed: Token missing";
            _statusMessage = null;
          });
        }
        return;
      }

      if (mounted) {
        final provider = context.read<SocialMediaLiveProvider>();
        if (provider.sessionStatus.isTerminal) return;

        await _rtcController.initializeAsAudience(
          appId: inviteCredentials?.appId ?? widget.appId,
          channelName: _joinedChannelName ?? channelName,
          token: viewerToken,
          uid: viewerUid,
          hostAgoraUid: widget.remoteUid,
          provider: provider,
          isAudioOnly: widget.isAudioOnly,
        );

        _registerViewerJoin();
        await _tryStartInvitedCohost();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _agoraError = e.toString();
          _statusMessage = null;
        });
      }
    } finally {
      _isInitializingAgora = false;
    }
  }

  Future<void> _tryStartInvitedCohost() async {
    final credentials = widget.invitedCohostCredentials;
    if (credentials == null ||
        _invitedCohostPromotionStarted ||
        !mounted ||
        !_rtcController.isJoined ||
        _liveProvider == null) {
      return;
    }

    final profile = Provider.of<ProfileProvider?>(context, listen: false);
    final userMongoId = profile?.userProfile?.id.trim();
    if (userMongoId == null || userMongoId.isEmpty) return;

    _invitedCohostPromotionStarted = true;
    await _rtcController.promoteToCoHost(
      liveId: widget.liveMongoId,
      userId: userMongoId,
      userName: profile?.profileName ?? 'Me',
      userAvatar: profile?.profileImagePath,
      seatIndex: credentials.seatIndex,
      provider: _liveProvider!,
      credentials: credentials,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.isEnded) return;
    if (state == AppLifecycleState.paused) {
      if (!_internalIsPaused) {
        if (mounted) {
          setState(() {
            _internalIsPaused = true;
          });
          _applyPauseState(true);
        }
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_internalIsPaused) {
        if (mounted) {
          setState(() {
            _internalIsPaused = false;
          });
          _applyPauseState(false);
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _registerViewerLeave();
    WakelockPlus.disable();
    _liveProvider?.removeListener(_onLiveProviderUpdate);
    _onAcceptedSub?.cancel();
    _onRemovedSub?.cancel();
    _rtcController.removeListener(_onRtcUpdate);
    _rtcController.dispose();
    try {
      context.read<SocialMediaLiveProvider>().leaveLiveRoom();
    } catch (e) {}
    _commentController.dispose();
    _commentManager.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LiveViewerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalIsPaused != oldWidget.externalIsPaused) {
      if (widget.externalIsPaused != null) {
        _applyPauseState(widget.externalIsPaused!);
        if (mounted) {
          final provider = context.read<SocialMediaLiveProvider>();
          final roomId =
              (widget.socialMediaLiveId != null &&
                  widget.socialMediaLiveId! > 0)
              ? widget.socialMediaLiveId.toString()
              : widget.liveMongoId;
          if (widget.externalIsPaused == false) {
            provider.joinLiveRoom(roomId);
          }
        }
      }
    }
  }

  Future<void> _applyPauseState(bool value) async {
    if (!_isJoined) return;
    try {
      await _rtcController.engine?.muteAllRemoteAudioStreams(value || _isMuted);
      await _rtcController.engine?.muteAllRemoteVideoStreams(value);
    } catch (_) {}
  }

  void _showEmojiBottomSheet() {
    _commentFocusNode.unfocus();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setBottomSheetState) {
          return EmojiPickerWidget(
            onEmojiSelected: (emoji) {
              _commentController.text += emoji;
              _commentController.selection = TextSelection.fromPosition(
                TextPosition(offset: _commentController.text.length),
              );
            },
            onSoundToggle: () {
              if (mounted) {
                setState(() {
                  _isSoundEnabled = !_isSoundEnabled;
                });
                setBottomSheetState(() {});
              }
            },
            isSoundEnabled: _isSoundEnabled,
          );
        },
      ),
    );
  }

  void _showStickerBottomSheet() {
    _commentFocusNode.unfocus();
    LiveStickerBottomSheet.show(
      context,
      onStickerSelected: (sticker) {
        _sendSticker(sticker.url, context);
      },
    );
  }

  Future<void> _sendComment(String message, BuildContext context) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;
    _commentController.clear();
    if (mounted) setState(() => _isTyping = false);
    FocusScope.of(context).unfocus();
    try {
      final profileProvider = Provider.of<ProfileProvider?>(
        context,
        listen: false,
      );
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
        userId: profileProvider?.userProfile?.id,
      );
    } catch (e) {}
  }

  Future<void> _sendSticker(String stickerUrl, BuildContext context) async {
    try {
      final profileProvider = Provider.of<ProfileProvider?>(
        context,
        listen: false,
      );
      final baseName = (profileProvider?.profileName ?? '').trim();
      final userProfile = profileProvider?.userProfile;
      final displayName = baseName.isNotEmpty
          ? baseName
          : (userProfile != null
                ? '${userProfile.firstName} ${userProfile.lastName}'.trim()
                : 'User');
      final effectiveName = displayName.isNotEmpty ? displayName : 'User';
      await _commentManager.sendSticker(
        userName: effectiveName,
        stickerUrl: stickerUrl,
        userAvatarUrl: profileProvider?.profileImagePath.isNotEmpty == true
            ? profileProvider!.profileImagePath
            : null,
        userId: profileProvider?.userProfile?.id,
      );
    } catch (e) {}
  }

  Future<void> _sendHeart(BuildContext context) async {
    try {
      final profileProvider = Provider.of<ProfileProvider?>(
        context,
        listen: false,
      );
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
        userId: profileProvider?.userProfile?.id,
      );
    } catch (e) {}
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
      liveMongoId: widget.liveMongoId,
      userBalance: balance,
      onGiftSent: (gift) {
        if (!context.mounted) return;
        LiveGiftBottomSheet.showGiftSentOverlay(context, gift);
      },
    );
  }

  void _showShareSheet(BuildContext context) {
    LiveShareBottomSheet.show(
      context,
      shareText:
          'Check out this live stream: ${widget.liveTitle}\nJoin here: https://allneeda.com/live/${widget.liveMongoId}',
      liveId: widget.liveMongoId,
      title: widget.liveTitle,
    );
  }

  void _showRequestJoinSheet(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider?>(
      context,
      listen: false,
    );
    final userAvatar = profileProvider?.profileImagePath;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _RequestJoinBottomSheet(
        hostAvatar: widget.hostAvatarUrl,
        userAvatar: userAvatar,
        liveId: widget.liveMongoId,
        onTapRequest: () async {
          final provider = context.read<SocialMediaLiveProvider>();
          final selfUserId = profileProvider?.userProfile?.id;
          if (selfUserId != null) {
            final success = await provider.requestToJoinLive(
              widget.liveMongoId,
            );
            if (!success && ctx.mounted) {
              AppSnackbar.showError(
                provider.error ?? 'Failed to send request. Please try again.',
                context: ctx,
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isEnded) {
      WakelockPlus.enable();
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.onClose != null) {
          widget.onClose!();
        }
      },
      child: ChangeNotifierProvider.value(
        value: _commentManager,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Positioned.fill(child: _buildLiveContent()),
              Positioned.fill(
                child: Consumer<SocialMediaLiveProvider>(
                  builder: (context, provider, _) {
                    if (provider.sessionStatus.isTerminal) {
                      return const SizedBox.shrink();
                    }
                    return LiveReactionEffectsOverlay(
                      commentManager: _commentManager,
                    );
                  },
                ),
              ),
              if (widget.showUI) ...[
                Positioned(
                  top:
                      widget.topOffset ??
                      (MediaQuery.of(context).padding.top + 10.h),
                  left: 16.w,
                  right: 16.w,
                  child: Consumer<SocialMediaLiveProvider>(
                    builder: (context, provider, _) {
                      final isTerminal = provider.sessionStatus.isTerminal;
                      return Row(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                widget.onAvatarTap?.call(widget.hostId),
                            child: Container(
                              width: 52.w,
                              height: 52.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                              ),
                              child:
                                  widget.hostAvatarUrl != null &&
                                      widget.hostAvatarUrl!.isNotEmpty
                                  ? ClipOval(
                                      child: AppCachedNetworkImage(
                                        imageUrl: _fixUrl(
                                          widget.hostAvatarUrl!,
                                        ),
                                        fit: BoxFit.cover,
                                        errorWidget: (context, url, error) =>
                                            _buildAvatarPlaceholder(size: 24.w),
                                      ),
                                    )
                                  : _buildAvatarPlaceholder(size: 24.w),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () =>
                                      widget.onAvatarTap?.call(widget.hostId),
                                  child: Text(
                                    widget.hostName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                                if (!isTerminal) ...[
                                  Row(
                                    children: [
                                      Container(
                                        width: 6.w,
                                        height: 6.w,
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        'Join LIVE',
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (!isTerminal) ...[
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(25.r),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                  width: 1,
                                ),
                              ),
                              child: LiveSessionTimer(
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(25.r),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.remove_red_eye_outlined,
                                    color: Colors.white,
                                    size: 14.w,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    _formatCount(
                                      provider.viewerCount > 0
                                          ? provider.viewerCount
                                          : widget.audienceCount,
                                    ),
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: _toggleMute,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _isMuted ? Icons.volume_off : Icons.volume_up,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Consumer<SocialMediaLiveProvider>(
                  builder: (context, provider, _) {
                    if (provider.sessionStatus.isTerminal)
                      return const SizedBox.shrink();
                    return Positioned(
                      left: 12.w,
                      bottom: 74.h,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.60,
                            child: ListenableBuilder(
                              listenable: _commentManager,
                              builder: (context, _) {
                                return SocialLiveCommentList(
                                  comments: _commentManager.comments,
                                  compact: true,
                                  visibleItemCount: 6,
                                  isLoading:
                                      _commentManager.isLoadingPreviousComments,
                                  error: _commentManager.commentError,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Consumer<SocialMediaLiveProvider>(
                  builder: (context, provider, _) {
                    if (provider.sessionStatus.isTerminal) {
                      if (_commentFocusNode.hasFocus)
                        _commentFocusNode.unfocus();
                      return const SizedBox.shrink();
                    }
                    return Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).padding.bottom + 12.h,
                          top: 10.h,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.6),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              physics: const BouncingScrollPhysics(),
                              child: Row(
                                children: [
                                  Container(
                                    width: 180.w,
                                    height: 48.h,
                                    margin: EdgeInsets.only(bottom: 6.h),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.4),
                                      borderRadius: BorderRadius.circular(23.r),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.12),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: TextField(
                                            controller: _commentController,
                                            focusNode: _commentFocusNode,
                                            enabled: provider
                                                .sessionStatus
                                                .canInteract,
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                                  color: Colors.white,
                                                  fontSize: 14.sp,
                                                ),
                                            decoration: InputDecoration(
                                              hintText: 'Comment',
                                              hintStyle: AppTypography.bodySmall
                                                  .copyWith(
                                                    color: Colors.white
                                                        .withOpacity(0.5),
                                                    fontSize: 14.sp,
                                                  ),
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              errorBorder: InputBorder.none,
                                              disabledBorder: InputBorder.none,
                                              isDense: true,
                                            ),
                                            onSubmitted: (val) =>
                                                _sendComment(val, context),
                                          ),
                                        ),
                                        SizedBox(width: 8.w),
                                        GestureDetector(
                                          onTap:
                                              provider.sessionStatus.canInteract
                                              ? _showEmojiBottomSheet
                                              : null,
                                          child: Icon(
                                            Icons.sentiment_satisfied_alt,
                                            color: Colors.white.withOpacity(
                                              0.8,
                                            ),
                                            size: 20.w,
                                          ),
                                        ),
                                        SizedBox(width: 8.w),
                                        GestureDetector(
                                          onTap:
                                              provider.sessionStatus.canInteract
                                              ? _showStickerBottomSheet
                                              : null,
                                          child: Icon(
                                            Icons.sticky_note_2_outlined,
                                            color: Colors.white.withOpacity(
                                              0.8,
                                            ),
                                            size: 20.w,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (_isTyping) ...[
                                    SizedBox(width: 10.w),
                                    GestureDetector(
                                      onTap: provider.sessionStatus.canInteract
                                          ? () => _sendComment(
                                              _commentController.text,
                                              context,
                                            )
                                          : null,
                                      child: Container(
                                        width: 44.w,
                                        height: 44.w,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xFF27A7FF),
                                              Color(0xFFFF2F7B),
                                            ],
                                            begin: Alignment.bottomLeft,
                                            end: Alignment.topRight,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.arrow_upward,
                                          color: Colors.white,
                                          size: 22.w,
                                        ),
                                      ),
                                    ),
                                  ],
                                  SizedBox(width: 14.w),
                                  if (_rtcController.currentRole ==
                                      LiveParticipantRole.coHost) ...[
                                    _ActionColumn(
                                      icon: _rtcController.isMicrophoneMuted
                                          ? Icons.mic_off
                                          : Icons.mic,
                                      label: 'Mute',
                                      onTap: () => _rtcController
                                          .toggleLocalMicrophone(),
                                      enabled:
                                          provider.sessionStatus.canInteract,
                                    ),
                                    SizedBox(width: 16.w),
                                    _ActionColumn(
                                      icon: _rtcController.isCameraEnabled
                                          ? Icons.videocam
                                          : Icons.videocam_off,
                                      label: 'Camera',
                                      onTap: () =>
                                          _rtcController.toggleLocalCamera(),
                                      enabled:
                                          provider.sessionStatus.canInteract,
                                    ),
                                    SizedBox(width: 16.w),
                                    _ActionColumn(
                                      icon: Icons.cameraswitch,
                                      label: 'Flip',
                                      onTap: () =>
                                          _rtcController.switchCamera(),
                                      enabled:
                                          provider.sessionStatus.canInteract,
                                    ),
                                    SizedBox(width: 16.w),
                                    _ActionColumn(
                                      icon: Icons.logout,
                                      label: 'Leave',
                                      onTap: () =>
                                          _rtcController.demoteToAudience(),
                                      enabled:
                                          provider.sessionStatus.canInteract,
                                    ),
                                  ] else ...[
                                    _ActionColumn(
                                      icon: Icons.favorite_border,
                                      iconColor: Colors.white,
                                      label: _formatCount(
                                        _commentManager.heartCount > 0
                                            ? _commentManager.heartCount
                                            : 0,
                                      ),
                                      onTap: () => _sendHeart(context),
                                      listenable: _commentManager,
                                      enabled:
                                          provider.sessionStatus.canInteract,
                                    ),
                                    SizedBox(width: 16.w),
                                    _ActionColumn(
                                      icon: Icons.add,
                                      label: 'Request',
                                      onTap: () =>
                                          _showRequestJoinSheet(context),
                                      enabled:
                                          provider.sessionStatus.canInteract,
                                    ),
                                  ],
                                  SizedBox(width: 16.w),
                                  _ActionColumn(
                                    icon: Icons.card_giftcard,
                                    label: 'Gifts',
                                    onTap: () => _showGiftPicker(context),
                                    enabled: provider.sessionStatus.canInteract,
                                  ),
                                  SizedBox(width: 16.w),
                                  _ActionColumn(
                                    icon: Icons.send_rounded,
                                    label: 'share',
                                    onTap: () => _showShareSheet(context),
                                    enabled: provider.sessionStatus.canInteract,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveContent() {
    return Consumer<SocialMediaLiveProvider>(
      builder: (context, provider, _) {
        final joined = _rtcController.isJoined;
        final isHostOnline = !provider.sessionStatus.isTerminal;
        final isHostPaused = provider.sessionStatus == LiveSessionStatus.paused;
        if (isHostPaused) {
          return Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.pause_circle_filled,
                      color: Colors.white,
                      size: 64.w,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Live Paused',
                    style: AppTypography.h5.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40.w),
                    child: Text(
                      'The host has temporarily paused the stream. Please stay tuned!',
                      style: AppTypography.bodyLarge.copyWith(
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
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
                              (widget.liveThumbnailUrl != null &&
                                  widget.liveThumbnailUrl!.isNotEmpty)
                              ? AppCachedNetworkImage(
                                  imageUrl: _fixUrl(widget.liveThumbnailUrl!),
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) =>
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
                                style: AppTypography.labelMedium.copyWith(
                                  color: Colors.white,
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
                    joined && isHostOnline
                        ? 'Listening to audio live'
                        : joined
                        ? 'Joining audio live...'
                        : '${widget.hostName} ended this live',
                    style: AppTypography.h6.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    widget.liveTitle,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }
        final List<LiveParticipant> participants = List.from(
          provider.participants,
        );
        final bool hasHost = participants.any(
          (p) =>
              p.role == LiveParticipantRole.host ||
              p.agoraUid == widget.remoteUid,
        );
        if (!hasHost && isHostOnline) {
          participants.insert(
            0,
            LiveParticipant(
              appUserId: widget.hostId ?? '',
              agoraUid: widget.remoteUid,
              liveId: widget.liveMongoId,
              role: LiveParticipantRole.host,
              seatIndex: 0,
              displayName: widget.hostName,
              connectionState: LiveParticipantConnectionState.connected,
              joinedAt: DateTime.now(),
              avatarUrl: widget.hostAvatarUrl,
              source: LiveParticipantSource.hostLocal,
            ),
          );
        }
        return Stack(
          children: [
            if (_rtcController.engine != null)
              AdaptiveLiveVideoGrid(
                participants: participants,
                engine: _rtcController.engine!,
                channelName: _rtcController.currentChannelName ??
                    _joinedChannelName ??
                    widget.channelName,
                localUid: _rtcController.localAgoraUid ?? 0,
                isHost: false,
              )
            else
              Container(color: Colors.black),
            if (!joined && isHostOnline)
              Container(
                color: Colors.black45,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
            if (!isHostOnline)
              Container(
                color: Colors.black.withOpacity(0.8),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.live_tv,
                        color: Colors.white54,
                        size: 64,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        '${widget.hostName} ended this live',
                        style: AppTypography.h6.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 18.sp,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAudioOnlyAvatar() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: const Icon(Icons.person, color: Colors.white70, size: 80),
    );
  }

  Widget _buildAvatarPlaceholder({double? size}) {
    return Center(
      child: Icon(
        Icons.person,
        color: Colors.white.withOpacity(0.7),
        size: size ?? 20.w,
      ),
    );
  }
}

class _ActionColumn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Listenable? listenable;
  final Color iconColor;
  final bool enabled;

  const _ActionColumn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.listenable,
    this.iconColor = Colors.white,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 33.w,
          height: 33.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: enabled
                ? Colors.white.withOpacity(0.12)
                : Colors.white.withOpacity(0.05),
          ),
          child: Icon(
            icon,
            color: enabled ? iconColor : iconColor.withOpacity(0.3),
            size: 18.w,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: AppTypography.overline.copyWith(
            color: enabled ? Colors.white : Colors.white.withOpacity(0.3),
            fontSize: 11.sp,
          ),
        ),
      ],
    );
    if (listenable != null) {
      return GestureDetector(
        onTap: enabled ? onTap : null,
        child: ListenableBuilder(
          listenable: listenable!,
          builder: (context, _) => content,
        ),
      );
    }
    return GestureDetector(onTap: enabled ? onTap : null, child: content);
  }
}

class _RequestJoinBottomSheet extends StatelessWidget {
  final String? hostAvatar;
  final String? userAvatar;
  final String liveId;
  final VoidCallback onTapRequest;

  const _RequestJoinBottomSheet({
    this.hostAvatar,
    this.userAvatar,
    required this.liveId,
    required this.onTapRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 30.h),
            SizedBox(
              height: 60.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: MediaQuery.of(context).size.width / 2 - 50.w,
                    child: _buildAvatar(userAvatar),
                  ),
                  Positioned(
                    left: MediaQuery.of(context).size.width / 2 - 10.w,
                    child: _buildAvatar(hostAvatar),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'Request to join as a guest',
              style: AppTypography.h4.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Grab the chance to be the next guest!',
              style: AppTypography.bodyMedium.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            Consumer<SocialMediaLiveProvider>(
              builder: (context, provider, child) {
                final isLoading = provider.isRequestingToJoin;
                final isRequested = provider.hasRequested(liveId);
                return GestureDetector(
                  onTap: (isLoading || isRequested) ? null : onTapRequest,
                  child: Container(
                    width: double.infinity,
                    height: 50.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25.r),
                      gradient: (isLoading || isRequested)
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFF27A7FF), Color(0xFFFF2F7B)],
                            ),
                      color: (isLoading || isRequested)
                          ? Colors.grey.withOpacity(0.3)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: isLoading
                        ? SizedBox(
                            height: 20.h,
                            width: 20.h,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            isRequested ? 'Requested' : 'Request',
                            style: AppTypography.h6.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                );
              },
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(String? url) {
    return Container(
      width: 60.w,
      height: 60.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: url != null && url.isNotEmpty
          ? ClipOval(child: Image.network(url, fit: BoxFit.cover))
          : const CircleAvatar(
              backgroundColor: Color(0xFF2A2A2A),
              child: Icon(Icons.person, color: Colors.white70),
            ),
    );
  }
}
