import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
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
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/share/live_share_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/emoji_picker_widget.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_cached_network_image.dart';
import 'social_live_comment_list.dart';
import 'live_reaction_effects_overlay.dart';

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
    this.isFollowed = false,
    this.onFollowTap,
    this.useAntMediaStream = false,
    this.antMediaStreamId,
    this.externalIsPaused,
    this.showUI = true,
    this.onClose,
    this.showCloseButton = true,
    this.topOffset,
    this.startTime,
    this.endTime,
    this.isEnded = false,
    this.onAvatarTap,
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
  final bool isFollowed;
  final VoidCallback? onFollowTap;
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

  /// Whether the live stream has already ended
  final bool isEnded;

  final void Function(String? userId)? onAvatarTap;

  @override
  State<LiveViewerWidget> createState() => _LiveViewerWidgetState();
}

class _LiveViewerWidgetState extends State<LiveViewerWidget>
    with WidgetsBindingObserver {
  final TextEditingController _commentController = TextEditingController();
  late final CommentManager _commentManager;
  SocialMediaLiveProvider? _liveProvider;
  bool _isSoundEnabled = true;
  final FocusNode _commentFocusNode = FocusNode();

  RtcEngine? _engine;
  bool _isJoined = false;
  bool _hostOnline = true;
  bool _isHostPaused = false;
  int? _remoteUid;
  String? _joinedChannelName;
  bool _internalIsPaused = false;
  String? _statusMessage;
  String? _agoraError;

  bool get _isPaused => widget.externalIsPaused ?? _internalIsPaused;

  /// Stored for removeUser API on leave (tab change, refresh, etc.)
  String? _userMongoId;

  // For design-match timer
  Timer? _durationTimer;
  int _secondsElapsed = 0;

  bool _isTyping = false;

  /// Normalizes DigitalOcean Spaces URLs coming back from the API, which show
  /// up in two different shapes:
  ///  1. Already-correct, subdomain-style, absolute:
  ///     "https://amani-dev.sfo3.digitaloceanspaces.com/upload/xxx.jpg"
  ///  2. Broken/relative, path-style, with the bucket name embedded mid-path:
  ///     "sfo3.digitaloceanspaces.com/amani-dev/upload/xxx.jpg"
  ///
  /// The previous implementation only handled a relative URL that was
  /// missing the bucket subdomain entirely (e.g. "sfo3.../upload/xxx"), so
  /// feeding it shape (2) produced a broken, doubled URL like
  /// "https://amani-dev.sfo3.digitaloceanspaces.com/amani-dev/upload/xxx.jpg"
  /// which silently fails to load. This version detects and normalizes both.
  String _fixUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    var u = url.trim();

    if (u.startsWith('http://') || u.startsWith('https://')) return u;

    const bucket = 'amani-dev';

    // Shape 2: bucket embedded mid-path (path-style) -> strip it out and
    // rebuild as subdomain-style.
    if (u.contains('digitaloceanspaces.com/$bucket/')) {
      final afterBucket = u.replaceFirst(
        'digitaloceanspaces.com/$bucket/',
        'digitaloceanspaces.com/',
      );
      return 'https://$bucket.$afterBucket';
    }

    // Shape: relative URL already missing just the bucket subdomain.
    return 'https://$bucket.$u';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _commentManager = sl<CommentManager>();
    _userMongoId = Provider.of<ProfileProvider?>(
      context,
      listen: false,
    )?.userProfile?.id;
    _hostOnline = !widget.isEnded;

    _initializeComments();
    _initSocket();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _liveProvider = context.read<SocialMediaLiveProvider>();
        _liveProvider?.addListener(_onLiveProviderUpdate);
      }
    });

    if (!widget.isEnded) {
      WakelockPlus.enable();
      if (!widget.useAntMediaStream) {
        // Post frame to ensure provider and context are ready
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _initializeAgoraViewer();
        });
      } else {
        _isJoined = true; // Ant Media content handles its own loading state
        _registerViewerJoin();
      }
    }

    if (widget.startTime != null) {
      if (widget.isEnded) {
        final end = widget.endTime ?? DateTime.now();
        _secondsElapsed = end.difference(widget.startTime!).inSeconds;
      } else {
        _secondsElapsed = DateTime.now()
            .difference(widget.startTime!)
            .inSeconds;
      }
      if (_secondsElapsed < 0) _secondsElapsed = 0;
    }

    if (!widget.isEnded) {
      _startDurationTimer();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // AppSnackbar.showInfo('This live stream has ended.', context: context);
        }
      });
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

  void _startDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        if (_hostOnline && !_isHostPaused && !widget.isEnded) {
          setState(() {
            _secondsElapsed++;
          });
        }
      } else {
        timer.cancel();
      }
    });
  }

  String _formatDuration(int seconds) {
    final h = (seconds / 3600).floor().toString().padLeft(2, '0');
    final m = ((seconds % 3600) / 60).floor().toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$h.$m.$s';
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }

  void _onLiveProviderUpdate() {
    if (_liveProvider?.error == "Live has ended" && _hostOnline) {
      if (mounted) {
        setState(() {
          _hostOnline = false;
          _isHostPaused = false;
        });
        _commentManager.clearComments();
      }
    }
  }

  Future<void> _initSocket() async {
    try {
      final token = await TokenStorage.getAccessToken();
      final roomId = (widget.socialMediaLiveId != null && widget.socialMediaLiveId! > 0)
          ? widget.socialMediaLiveId.toString()
          : widget.liveMongoId;

      debugPrint('[LIVE_VIEWER][SOCKET_INIT] tokenPresent=${token} roomId=$roomId');
      if (token != null && mounted) {
        final provider = context.read<SocialMediaLiveProvider>();
        
        // Fetch initial stats
        provider.getLiveStats(widget.liveMongoId);

        await provider.initSocket(
          baseUrl: AppConstants.baseUrl,
          accessToken: token,
        );
        
        // Only join if we are active or it's not a PageView (externalIsPaused is null)
        if (widget.externalIsPaused == false || widget.externalIsPaused == null) {
          debugPrint('[LIVE_VIEWER][JOIN_ROOM] roomId=$roomId');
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
        debugPrint(
          'LiveViewerWidget: socialMediaLiveId is null, cannot initialize REST comments',
        );
        // Fallback or handle error - maybe we can only listen to Firestore
        await _commentManager.initializeForLive(
          widget.liveId,
          socialMediaLiveId: 0,
        );
      }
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
    if (widget.channelName.isEmpty || widget.isEnded || !_hostOnline) {
      debugPrint('LiveViewerWidget: Channel empty or live already ended');
      return;
    }

    try {
      // Hard reset Agora
      if (_engine != null) {
        try {
          await _engine!.leaveChannel();
          await _engine!.release();
        } catch (_) {}
        _engine = null;
      }

      if (mounted)
        setState(() {
          _isJoined = false;
          _agoraError = null;
          _statusMessage = "Authorizing...";
        });

      final String appId = (widget.appId.length < 10)
          ? '1c6504cd50c3409abd842038110c344c'
          : widget.appId;

      // Sanitize channel name - Agora only allows certain characters
      final String channelName = widget.channelName.trim().replaceAll(
        RegExp(r'[^a-zA-Z0-9!#\$%&()+;:\-\?=@\[\]\^_\{\}\|~,.]'),
        '',
      );

      if (channelName.isEmpty) {
        debugPrint('LiveViewerWidget: Sanitized channel name is empty');
        if (mounted) setState(() => _agoraError = "Invalid channel name");
        return;
      }

      debugPrint(
        'LiveViewerWidget: Joining Agora - sanitized_channel=$channelName, appId=$appId',
      );

      String? viewerToken;
      int viewerUid = 0;

      // 1. Force dynamic token fetch
      try {
        debugPrint('LiveViewerWidget: Fetching token for channel $channelName');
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
          if (rawUid is int)
            viewerUid = rawUid;
          else if (rawUid is String)
            viewerUid = int.tryParse(rawUid) ?? 0;

          debugPrint(
            'LiveViewerWidget: Dynamic token fetched (uid=$viewerUid)',
          );
        }
      } catch (e) {
        debugPrint('LiveViewerWidget: Dynamic token fetch failed: $e');

        // If first attempt with channelName failed, try with liveMongoId as fallback
        if (channelName != widget.liveMongoId &&
            widget.liveMongoId.isNotEmpty) {
          debugPrint(
            'LiveViewerWidget: Retrying token fetch with Mongo ID as channel name: ${widget.liveMongoId}',
          );
          try {
            final fallbackResponse = await ApiClient.instance
                .get(
                  ApiEndpoints.generateAgoraToken,
                  queryParameters: {'channelName': widget.liveMongoId},
                )
                .timeout(const Duration(seconds: 4));

            if (fallbackResponse.statusCode == 200 &&
                fallbackResponse.data != null) {
              final data = fallbackResponse.data as Map<String, dynamic>;
              viewerToken = (data['token']?.toString() ?? '').trim();
              debugPrint(
                'LiveViewerWidget: Fallback token fetched using Mongo ID',
              );
              // Use the Mongo ID as channel name for joinChannel too
              _joinedChannelName = widget.liveMongoId;
            }
          } catch (_) {}
        }
      }

      // 2. Fallback to model token
      if (viewerToken == null || viewerToken.isEmpty) {
        viewerToken = widget.token.trim();
        viewerUid = 0;
        debugPrint('LiveViewerWidget: Using fallback model token');
      }

      if (viewerToken.isEmpty) {
        debugPrint('LiveViewerWidget: FATAL - No token');
        if (mounted)
          setState(() {
            _agoraError = "Connection failed: Token missing";
            _statusMessage = null;
          });
        return;
      }

      if (mounted) setState(() => _statusMessage = "Connecting...");
      // Agora engine setup
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(
        RtcEngineContext(
          appId: appId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );

      // Clean start for viewer
      await _engine!.stopPreview();

      if (widget.isAudioOnly) {
        await _engine!.disableVideo();
        await _engine!.enableAudio();
      } else {
        await _engine!.enableVideo();
        await _engine!.enableAudio();
      }

      await _engine!.setClientRole(role: ClientRoleType.clientRoleAudience);

      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            debugPrint(
              'LiveViewerWidget: Joined successfully - localUid=${connection.localUid}',
            );
            if (mounted) {
              setState(() {
                _isJoined = true;
                _agoraError = null;
                _statusMessage = "Waiting for host...";
                // If we know the remoteUid from props, try to use it
                if (_remoteUid == null && widget.remoteUid != 0) {
                  _remoteUid = widget.remoteUid;
                }
              });
              _registerViewerJoin();

              try {
                context.read<SocialMediaLiveProvider>().getLiveAudience(
                  widget.liveMongoId,
                );
              } catch (_) {}

              // Force unmute
              _engine?.muteAllRemoteAudioStreams(false);
              _engine?.muteAllRemoteVideoStreams(false);

              _applyPauseState(_isPaused);
            }
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            debugPrint('LiveViewerWidget: Broadcaster found - uid=$remoteUid');
            if (mounted) {
              setState(() {
                _remoteUid = remoteUid;
                _hostOnline = true;
                _statusMessage = null;
                _agoraError = null;
              });
            }
          },
          onUserOffline: (connection, remoteUid, reason) {
            debugPrint('LiveViewerWidget: User offline - uid=$remoteUid');
            if (mounted && (remoteUid == _remoteUid || _remoteUid == null)) {
              setState(() {
                _hostOnline = false;
                _isHostPaused = false;
              });
              _commentManager.clearComments();
              widget.onHostOffline?.call();
            }
          },
          onRemoteVideoStateChanged:
              (connection, remoteUid, state, reason, elapsed) {
                debugPrint(
                  'LiveViewerWidget: Video state changed - uid=$remoteUid, state=$state, reason=$reason',
                );
                if (mounted) {
                  if (state == RemoteVideoState.remoteVideoStateDecoding) {
                    if (_remoteUid == null || _remoteUid == 0) {
                      _remoteUid = remoteUid;
                    }
                    setState(() {
                      _hostOnline = true;
                      _isHostPaused = false;
                      _statusMessage = null;
                    });
                  } else if (reason ==
                      RemoteVideoStateReason
                          .remoteVideoStateReasonRemoteMuted) {
                    setState(() {
                      _isHostPaused = true;
                    });
                  } else if (reason ==
                      RemoteVideoStateReason
                          .remoteVideoStateReasonRemoteUnmuted) {
                    setState(() {
                      _isHostPaused = false;
                    });
                  }
                }
              },
          onRemoteAudioStateChanged:
              (connection, remoteUid, state, reason, elapsed) {
                debugPrint(
                  'LiveViewerWidget: Audio state changed - uid=$remoteUid, state=$state, reason=$reason',
                );
                if (mounted) {
                  if (state == RemoteAudioState.remoteAudioStateDecoding) {
                    if (_remoteUid == null || _remoteUid == 0) {
                      _remoteUid = remoteUid;
                    }
                    setState(() {
                      _hostOnline = true;
                      _isHostPaused = false;
                      _statusMessage = null;
                      _agoraError = null;
                    });
                  } else if (reason ==
                      RemoteAudioStateReason.remoteAudioReasonRemoteMuted) {
                    if (widget.isAudioOnly) {
                      setState(() {
                        _isHostPaused = true;
                      });
                    }
                  } else if (reason ==
                      RemoteAudioStateReason.remoteAudioReasonRemoteUnmuted) {
                    if (widget.isAudioOnly) {
                      setState(() {
                        _isHostPaused = false;
                      });
                    }
                  }
                }
              },
          onError: (err, msg) {
            debugPrint('LiveViewerWidget: Agora error - $err: $msg');
            if (mounted) {
              setState(() => _agoraError = "Error $err: $msg");
              if (err == ErrorCodeType.errTokenExpired ||
                  err == ErrorCodeType.errInvalidToken) {
                _initializeAgoraViewer();
              }
            }
          },
        ),
      );

      await _engine!.joinChannel(
        token: viewerToken,
        channelId: _joinedChannelName ?? channelName,
        uid: viewerUid,
        options: ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          clientRoleType: ClientRoleType.clientRoleAudience,
          publishCameraTrack: false,
          publishMicrophoneTrack: false,
          autoSubscribeAudio: true,
          autoSubscribeVideo: !widget.isAudioOnly,
        ),
      );

      // Auto-retry if stuck
      Future.delayed(const Duration(seconds: 10), () {
        if (mounted && !_isJoined && _engine != null && _agoraError == null) {
          debugPrint('LiveViewerWidget: Join timeout, retrying...');
          _initializeAgoraViewer();
        }
      });
    } catch (e) {
      debugPrint('LiveViewerWidget: Fatal join error - $e');
      if (mounted)
        setState(() {
          _agoraError = e.toString();
          _statusMessage = null;
        });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.isEnded) return;

    if (state == AppLifecycleState.paused) {
      // Viewer minimized - pause Agora to save data/resources
      if (!_internalIsPaused) {
        if (mounted) {
          setState(() {
            _internalIsPaused = true;
          });
          _applyPauseState(true);
        }
      }
    } else if (state == AppLifecycleState.resumed) {
      // Viewer resumed - resume Agora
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
    _durationTimer?.cancel();
    _registerViewerLeave();
    WakelockPlus.disable();

    _liveProvider?.removeListener(_onLiveProviderUpdate);

    // Also leave the socket room
    try {
      context.read<SocialMediaLiveProvider>().leaveLiveRoom();
    } catch (e) {
      debugPrint('LiveViewerWidget: Error leaving socket room on dispose - $e');
    }

    _commentController.dispose();
    _commentManager.dispose();
    _commentFocusNode.dispose();
    try {
      if (_engine != null) {
        _engine!.leaveChannel();
        _engine!.release();
      }
    } catch (e) {
      debugPrint('LiveViewerWidget: Error while disposing Agora engine - $e');
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LiveViewerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isEnded != oldWidget.isEnded) {
      setState(() {
        _hostOnline = !widget.isEnded;
      });
      if (widget.isEnded) {
        _durationTimer?.cancel();
        _durationTimer = null;
      } else {
        _startDurationTimer();
      }
    }
    if (widget.externalIsPaused != oldWidget.externalIsPaused) {
      if (widget.externalIsPaused != null) {
        _applyPauseState(widget.externalIsPaused!);
        
        // Handle socket room switching
        if (mounted) {
          final provider = context.read<SocialMediaLiveProvider>();
          final roomId = (widget.socialMediaLiveId != null && widget.socialMediaLiveId! > 0)
              ? widget.socialMediaLiveId.toString()
              : widget.liveMongoId;

          if (widget.externalIsPaused == false) {
            debugPrint('[LIVE_VIEWER][PAGE_ACTIVE] roomId=$roomId');
            provider.joinLiveRoom(roomId);
          } else {
            // We don't necessarily leave the room here if another one is about to join, 
            // but the provider.joinLiveRoom already handles leaving the previous one.
          }
        }
      }
    }
  }

  Future<void> _applyPauseState(bool value) async {
    if (_engine == null || !_isJoined) return;
    try {
      await _engine!.muteAllRemoteAudioStreams(value);
      await _engine!.muteAllRemoteVideoStreams(value);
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
              Navigator.pop(ctx);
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

  Future<void> _sendComment(String message, BuildContext context) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    _commentController.clear();
    if (mounted) {
      setState(() {
        _isTyping = false;
      });
    }
    FocusScope.of(context).unfocus();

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
        userId: profileProvider?.userProfile?.id,
      );
    } catch (e) {
      debugPrint('Failed to send comment: $e');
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
        userId: profileProvider?.userProfile?.id,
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
        onTapRequest: () async {
          final provider = context.read<SocialMediaLiveProvider>();
          final selfUserId = profileProvider?.userProfile?.id;
          if (selfUserId != null) {
            final success = await provider.inviteLiveGuests(
              liveId: widget.liveMongoId,
              userIds: [selfUserId],
            );

            if (success) {
              if (ctx.mounted) {
                Navigator.pop(ctx);
                AppSnackbar.showSuccess('Request sent!', context: ctx);
              }
            } else {
              if (ctx.mounted) {
                AppSnackbar.showError(
                  provider.error ?? 'Failed to send request. Please try again.',
                  context: ctx,
                );
              }
            }
          }
        },
      ),
    );
  }

  Widget _buildViewerAvatars() {
    return Consumer<SocialMediaLiveProvider>(
      builder: (context, provider, _) {
        final viewers = provider.viewers;
        if (viewers.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          width: 32.w,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: viewers.length > 5 ? 5 : viewers.length,
            separatorBuilder: (_, __) => SizedBox(height: 8.h),
            itemBuilder: (context, index) {
              return Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: _buildAvatarPlaceholder(size: 14.w),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isEnded) {
      WakelockPlus.enable();
    }
    final profileProvider = Provider.of<ProfileProvider?>(context);
    final userAvatar = profileProvider?.profileImagePath;
    final selfUserId = profileProvider?.userProfile?.id;

    return ChangeNotifierProvider.value(
      value: _commentManager,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(child: _buildLiveContent()),

            // Floating reactions overlay
            Positioned.fill(
              child: LiveReactionEffectsOverlay(commentManager: _commentManager),
            ),

            if (widget.showUI) ...[
              // Top Bar Overlay
              Positioned(
                top:
                    widget.topOffset ??
                    (MediaQuery.of(context).padding.top + 10.h),
                left: 16.w,
                right: 16.w,
                child: Row(
                  children: [
                    // Avatar — tappable, navigates to host's profile
                    GestureDetector(
                      onTap: () => widget.onAvatarTap?.call(widget.hostId),
                      child: Container(
                        width: 52.w,
                        height: 52.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child:
                            widget.hostAvatarUrl != null &&
                                widget.hostAvatarUrl!.isNotEmpty
                            ? ClipOval(
                                child: AppCachedNetworkImage(
                                  imageUrl: _fixUrl(widget.hostAvatarUrl!),
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) =>
                                      _buildAvatarPlaceholder(size: 24.w),
                                ),
                              )
                            : ClipOval(
                                child: AppCachedNetworkImage(
                                  imageUrl: _fixUrl(
                                    "https://i.pravatar.cc/150?img=12",
                                  ),
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) =>
                                      _buildAvatarPlaceholder(size: 24.w),
                                ),
                              ),
                        // : _buildAvatarPlaceholder(size: 24.w),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    // Host Name
                    Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onAvatarTap?.call(widget.hostId),
                        child: Text(
                          widget.hostName,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                    // Duration Pill
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(25.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _formatDuration(_secondsElapsed),
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    // Audience Count Pill
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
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
                            size: 16.w,
                          ),
                          SizedBox(width: 6.w),
                          Consumer<SocialMediaLiveProvider>(
                            builder: (context, provider, _) {
                              final count = provider.viewerCount > 0
                                  ? provider.viewerCount
                                  : widget.audienceCount;
                              return Text(
                                _formatCount(count),
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    if (widget.showCloseButton && widget.onClose != null) ...[
                      SizedBox(width: 8.w),
                      GestureDetector(
                        onTap: widget.onClose,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18.w,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // 2. Comments & Viewers Overlay
              if (!widget.isEnded && _hostOnline)
                Positioned(
                  left: 12.w,
                  bottom: 84.h, // Higher to match design
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Viewers avatars column
                      // _buildViewerAvatars(),
                      // SizedBox(width: 16.w),
                      // Comments list
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.60,
                        child: ListenableBuilder(
                          listenable: _commentManager,
                          builder: (context, _) {
                            return SocialLiveCommentList(
                              comments: _commentManager.comments,
                              compact: true,
                              visibleItemCount: 6,
                              isLoading: _commentManager.isLoadingPreviousComments,
                              error: _commentManager.commentError,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

              // 3. Bottom Action Bar
              if (!widget.isEnded && _hostOnline)
                Positioned(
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
                              // Comment Input Container
                              Container(
                                width: 154.w, // Match design proportions
                                height: 48.h,
                                margin: EdgeInsets.only(bottom: 6.h),
                                padding: EdgeInsets.symmetric(horizontal: 14.w),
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
                                        style: AppTypography.bodySmall.copyWith(
                                          color: Colors.white,
                                          fontSize: 14.sp,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Comment',
                                          hintStyle: AppTypography.bodySmall
                                              .copyWith(
                                                color: Colors.white.withOpacity(
                                                  0.5,
                                                ),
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
                                    SizedBox(width: 10.w),
                                    GestureDetector(
                                      onTap: _showEmojiBottomSheet,
                                      child: Icon(
                                        Icons.sentiment_satisfied_alt,
                                        color: Colors.white.withOpacity(0.8),
                                        size: 20.w,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              if (_isTyping) ...[
                                SizedBox(width: 10.w),
                                // Send Button with gradient
                                GestureDetector(
                                  onTap: () => _sendComment(
                                    _commentController.text,
                                    context,
                                  ),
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

                              // Action buttons stack with labels
                              _ActionColumn(
                                icon: Icons.favorite,
                                iconColor: Colors.red,
                                label: _formatCount(
                                  _commentManager.heartCount > 0
                                      ? _commentManager.heartCount
                                      : 0,
                                ),
                                onTap: () => _sendHeart(context),
                                listenable: _commentManager,
                              ),
                              SizedBox(width: 16.w),
                              _ActionColumn(
                                icon: Icons.add,
                                label: 'Request',
                                onTap: () => _showRequestJoinSheet(context),
                              ),
                              SizedBox(width: 16.w),
                              _ActionColumn(
                                icon: Icons.card_giftcard,
                                label: 'Gifts',
                                onTap: () => _showGiftPicker(context),
                              ),
                              SizedBox(width: 16.w),
                              _ActionColumn(
                                icon: Icons.send_rounded,
                                label: 'share',
                                onTap: () => _showShareSheet(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLiveContent() {
    final effectiveRemoteUid = _remoteUid ?? widget.remoteUid;
    final joined = _engine != null && _isJoined && _hostOnline;

    if (_isHostPaused && !widget.isEnded) {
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
                _hostOnline && joined
                    ? 'Listening to audio live'
                    : _hostOnline
                    ? 'Joining audio live...'
                    : 'Audio live has ended',
                style: AppTypography.h6.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                widget.liveTitle,
                style: AppTypography.bodyMedium.copyWith(color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (joined && effectiveRemoteUid != 0) {
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: _engine!,
          canvas: VideoCanvas(
            uid: effectiveRemoteUid,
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
            const Icon(Icons.live_tv, color: Colors.white, size: 64),
            SizedBox(height: 16.h),
            Text(
              _hostOnline ? 'Joining live stream...' : 'Live stream has ended',
              style: AppTypography.h6.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 18.sp,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              widget.liveTitle,
              style: AppTypography.bodyLarge.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            // if (widget.channelName.isNotEmpty)
            //   Padding(
            //     padding: EdgeInsets.only(top: 8.h),
            //     child: Text(
            //       'Channel: ${widget.channelName} (App: ${widget.appId.substring(0, 4)}...)',
            //       style: const TextStyle(color: Colors.white24, fontSize: 10),
            //     ),
            //   ),
            if (_statusMessage != null)
              Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: Text(
                  _statusMessage!,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            if (_agoraError != null)
              Padding(
                padding: EdgeInsets.only(top: 12.h, left: 24.w, right: 24.w),
                child: Text(
                  _agoraError!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ),
            if (_hostOnline && _isJoined && effectiveRemoteUid == 0) ...[
              SizedBox(height: 24.h),
              const CircularProgressIndicator(
                color: Colors.white70,
                strokeWidth: 2,
              ),
              SizedBox(height: 8.h),
              const Text(
                'Joined. Waiting for broadcaster...',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _remoteUid = widget.remoteUid != 0 ? widget.remoteUid : 1;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white10,
                ),
                child: const Text(
                  'Locate Host Manually',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
            if (_hostOnline && !_isJoined && _agoraError == null) ...[
              SizedBox(height: 24.h),
              const CircularProgressIndicator(
                color: Colors.white70,
                strokeWidth: 2,
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: _initializeAgoraViewer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white10,
                ),
                child: const Text(
                  'Retry Connection',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ],
        ),
      ),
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

  const _ActionColumn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.listenable,
    this.iconColor = Colors.white,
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
            color: Colors.white.withOpacity(0.12),
          ),
          child: Icon(icon, color: iconColor, size: 18.w),
        ),
        SizedBox(height: 6.h),
        Text(
          label,
          style: AppTypography.overline.copyWith(
            color: Colors.white,
            fontSize: 11.sp,
          ),
        ),
      ],
    );

    if (listenable != null) {
      return GestureDetector(
        onTap: onTap,
        child: ListenableBuilder(
          listenable: listenable!,
          builder: (context, _) => content,
        ),
      );
    }

    return GestureDetector(onTap: onTap, child: content);
  }
}

class _RequestJoinBottomSheet extends StatelessWidget {
  final String? hostAvatar;
  final String? userAvatar;
  final VoidCallback onTapRequest;

  const _RequestJoinBottomSheet({
    this.hostAvatar,
    this.userAvatar,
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
                final isLoading = provider.isInviting;
                return GestureDetector(
                  onTap: isLoading ? null : onTapRequest,
                  child: Container(
                    width: double.infinity,
                    height: 50.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25.r),
                      gradient: isLoading
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFF27A7FF), Color(0xFFFF2F7B)],
                            ),
                      color: isLoading ? Colors.grey.withOpacity(0.3) : null,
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
                            'Request',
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
