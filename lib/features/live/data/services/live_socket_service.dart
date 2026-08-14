import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:mr_amani_customer_app/features/live/data/models/live_socket_events.dart';

abstract class LiveSocketService {
  Future<void> connect({required String baseUrl, required String accessToken});

  Future<LiveSocketAck> joinLive({required String liveId});

  Future<void> leaveLive();

  Future<LiveSocketAck> notifyCoHostJoined({
    required String liveId,
    required String userId,
    required int agoraUid,
    required int seatIndex,
    required String role,
    required String firstName,
    required String lastName,
    String? userImage,
  });

  Future<LiveSocketAck> notifyCoHostLeft({
    required String liveId,
    required String userId,
  });

  Future<void> updateCoHostMediaState({
    required String liveId,
    required String userId,
    bool? microphoneMuted,
    bool? cameraEnabled,
  });

  Future<void> toggleLivePause({
    required String liveId,
    required bool isPaused,
  });

  /// Emits `live:host-heartbeat` — app-side infrastructure for a backend
  /// presence TTL (see LIVE_LIFECYCLE_BACKEND_REQUIREMENTS.md). Inert until
  /// the backend consumes it; sending this is not itself a fix for a
  /// disappeared host, just the wire contract that fix depends on.
  /// [sessionId] is the Live's own unique broadcast identifier (its Mongo
  /// `_id`) — included explicitly, alongside `liveId`, so the backend can
  /// reject a stale/delayed heartbeat from an already-ended prior
  /// broadcast session as not matching the currently active one.
  Future<void> sendHostHeartbeat({
    required String liveId,
    required String hostUserId,
    required String sessionId,
  });

  Stream<LiveStatsEvent> get stats;
  Stream<LiveViewerEvent> get viewerJoined;
  Stream<String> get viewerLeft;
  Stream<LiveCommentEvent> get comments;
  Stream<LiveLikeEvent> get likes;
  Stream<LiveGiftEvent> get gifts;
  Stream<LiveViewerMutedEvent> get viewerMuted;
  Stream<LiveAnnouncementEvent> get announcements;
  Stream<LiveEndedEvent> get liveEnded;
  Stream<LiveStateChangedEvent> get liveStateChanged;
  Stream<LiveSessionSnapshotEvent> get sessionSnapshot;
  Stream<LiveGuestLimitUpdatedEvent> get guestLimitUpdated;
  Stream<LiveSocketConnectionState> get connectionStatus;

  // New guest/co-host events
  Stream<LiveGuestRequestEvent> get guestRequestReceived;
  Stream<LiveGuestAcceptedEvent> get guestRequestAccepted;
  Stream<LiveGuestRejectedEvent> get guestRequestRejected;
  Stream<LiveCoHostJoinedEvent> get coHostJoined;
  Stream<String> get coHostLeft;
  Stream<String> get coHostRemoved;
  Stream<LiveCoHostMediaStateEvent> get coHostMediaState;
  Stream<List<LiveCoHostJoinedEvent>> get participantsSnapshot;
  Stream<Map<String, dynamic>> get guestInviteReceived;
  Stream<Map<String, dynamic>> get guestInviteAccepted;
  Stream<Map<String, dynamic>> get guestInviteDeclined;
  Stream<Map<String, dynamic>> get moderatorInviteReceived;
  Stream<Map<String, dynamic>> get moderatorInviteAccepted;
  Stream<Map<String, dynamic>> get moderatorInviteDeclined;
  Stream<Map<String, dynamic>> get moderatorAdded;

  Future<void> dispose();
}

class LiveSocketServiceImpl implements LiveSocketService {
  IO.Socket? _socket;
  String? _baseUrl;
  String? _accessToken;
  String? _pendingJoinLiveId;

  final _statsController = StreamController<LiveStatsEvent>.broadcast();
  final _viewerJoinedController = StreamController<LiveViewerEvent>.broadcast();
  final _viewerLeftController = StreamController<String>.broadcast();
  final _commentsController = StreamController<LiveCommentEvent>.broadcast();
  final _likesController = StreamController<LiveLikeEvent>.broadcast();
  final _giftsController = StreamController<LiveGiftEvent>.broadcast();
  final _viewerMutedController =
      StreamController<LiveViewerMutedEvent>.broadcast();
  final _announcementController =
      StreamController<LiveAnnouncementEvent>.broadcast();
  final _liveEndedController = StreamController<LiveEndedEvent>.broadcast();
  final _liveStateChangedController =
      StreamController<LiveStateChangedEvent>.broadcast();
  final _sessionSnapshotController =
      StreamController<LiveSessionSnapshotEvent>.broadcast();
  final _guestLimitUpdatedController =
      StreamController<LiveGuestLimitUpdatedEvent>.broadcast();
  final _connectionStatusController =
      StreamController<LiveSocketConnectionState>.broadcast();

  // New guest/co-host controllers
  final _guestRequestReceivedController =
      StreamController<LiveGuestRequestEvent>.broadcast();
  final _guestRequestAcceptedController =
      StreamController<LiveGuestAcceptedEvent>.broadcast();
  final _guestRequestRejectedController =
      StreamController<LiveGuestRejectedEvent>.broadcast();
  final _coHostJoinedController =
      StreamController<LiveCoHostJoinedEvent>.broadcast();
  final _coHostLeftController = StreamController<String>.broadcast();
  final _coHostRemovedController = StreamController<String>.broadcast();
  final _coHostMediaStateController =
      StreamController<LiveCoHostMediaStateEvent>.broadcast();
  final _participantsSnapshotController =
      StreamController<List<LiveCoHostJoinedEvent>>.broadcast();
  final _guestInviteReceivedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _guestInviteAcceptedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _guestInviteDeclinedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _moderatorInviteReceivedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _moderatorInviteAcceptedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _moderatorInviteDeclinedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _moderatorAddedController =
      StreamController<Map<String, dynamic>>.broadcast();

  @override
  Stream<LiveStatsEvent> get stats => _statsController.stream;
  @override
  Stream<LiveViewerEvent> get viewerJoined => _viewerJoinedController.stream;
  @override
  Stream<String> get viewerLeft => _viewerLeftController.stream;
  @override
  Stream<LiveCommentEvent> get comments => _commentsController.stream;
  @override
  Stream<LiveLikeEvent> get likes => _likesController.stream;
  @override
  Stream<LiveGiftEvent> get gifts => _giftsController.stream;
  @override
  Stream<LiveViewerMutedEvent> get viewerMuted => _viewerMutedController.stream;
  @override
  Stream<LiveAnnouncementEvent> get announcements =>
      _announcementController.stream;
  @override
  Stream<LiveEndedEvent> get liveEnded => _liveEndedController.stream;
  @override
  Stream<LiveStateChangedEvent> get liveStateChanged =>
      _liveStateChangedController.stream;
  @override
  Stream<LiveSessionSnapshotEvent> get sessionSnapshot =>
      _sessionSnapshotController.stream;
  @override
  Stream<LiveGuestLimitUpdatedEvent> get guestLimitUpdated =>
      _guestLimitUpdatedController.stream;
  @override
  Stream<LiveSocketConnectionState> get connectionStatus =>
      _connectionStatusController.stream;

  @override
  Stream<LiveGuestRequestEvent> get guestRequestReceived =>
      _guestRequestReceivedController.stream;
  @override
  Stream<LiveGuestAcceptedEvent> get guestRequestAccepted =>
      _guestRequestAcceptedController.stream;
  @override
  Stream<LiveGuestRejectedEvent> get guestRequestRejected =>
      _guestRequestRejectedController.stream;
  @override
  Stream<LiveCoHostJoinedEvent> get coHostJoined =>
      _coHostJoinedController.stream;
  @override
  Stream<String> get coHostLeft => _coHostLeftController.stream;
  @override
  Stream<String> get coHostRemoved => _coHostRemovedController.stream;
  @override
  Stream<LiveCoHostMediaStateEvent> get coHostMediaState =>
      _coHostMediaStateController.stream;
  @override
  Stream<List<LiveCoHostJoinedEvent>> get participantsSnapshot =>
      _participantsSnapshotController.stream;
  @override
  Stream<Map<String, dynamic>> get guestInviteReceived =>
      _guestInviteReceivedController.stream;
  @override
  Stream<Map<String, dynamic>> get guestInviteAccepted =>
      _guestInviteAcceptedController.stream;
  @override
  Stream<Map<String, dynamic>> get guestInviteDeclined =>
      _guestInviteDeclinedController.stream;
  @override
  Stream<Map<String, dynamic>> get moderatorInviteReceived =>
      _moderatorInviteReceivedController.stream;
  @override
  Stream<Map<String, dynamic>> get moderatorInviteAccepted =>
      _moderatorInviteAcceptedController.stream;
  @override
  Stream<Map<String, dynamic>> get moderatorInviteDeclined =>
      _moderatorInviteDeclinedController.stream;
  @override
  Stream<Map<String, dynamic>> get moderatorAdded =>
      _moderatorAddedController.stream;

  @override
  Future<void> connect({
    required String baseUrl,
    required String accessToken,
  }) async {
    if (_socket != null &&
        _socket!.connected &&
        _baseUrl == baseUrl &&
        _accessToken == accessToken) {
      debugPrint(
        '[LIVE_SOCKET][CONNECT_SKIP] Already connected to same server',
      );
      return;
    }

    _baseUrl = baseUrl;
    _accessToken = accessToken;

    if (_socket != null) {
      debugPrint('[LIVE_SOCKET][DISCONNECT_OLD]');
      _socket!.disconnect();
      _socket!.dispose();
    }

    _connectionStatusController.add(LiveSocketConnectionState.connecting);

    // Use explicit origin from AppConstants to avoid port 0 issues
    final socketOrigin = AppConstants.liveSocketOrigin;
    final fullUrl = '$socketOrigin/live';

    debugPrint(
      '[LIVE_SOCKET][NEW_INSTANCE] path=/social/socket.io/social-media',
    );
    debugPrint(
      '[LIVE_SOCKET][CONFIG] url=$fullUrl path=/social/socket.io/social-media namespace=/live',
    );
    debugPrint(
      '[LIVE_SOCKET][AUTH] tokenPresent=${accessToken.trim().isNotEmpty} tokenLength=${accessToken.length}',
    );
    debugPrint('[LIVE_SOCKET][CONNECTING] origin=$socketOrigin');

    _socket = IO.io(
      fullUrl,
      IO.OptionBuilder()
          .setPath('/social/socket.io/social-media')
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableForceNew()
          .setAuth({'token': accessToken})
          .setExtraHeaders({'Authorization': 'Bearer $accessToken'})
          .setReconnectionAttempts(5)
          .setReconnectionDelay(2000)
          .build(),
    );

    _setupListeners();
    _socket!.connect();
  }

  void _setupListeners() {
    if (_socket == null) return;

    // Add a raw event logger for all incoming events during debug.
    // Registered once per socket instance (not inside onConnect, which can
    // fire again on every reconnect and would otherwise stack duplicate
    // listeners on the same socket).
    _socket!.onAny((event, data) {
      debugPrint('[LIVE_SOCKET][RAW_EVENT] event=$event data=$data');
    });

    _socket!.onConnect((_) {
      debugPrint('[LIVE_SOCKET][CONNECTED] socketId=${_socket!.id}');
      _connectionStatusController.add(LiveSocketConnectionState.connected);

      // Perform the join that was queued because the socket wasn't
      // connected yet (the initial connect race). Reconnects after that
      // initial join are intentionally NOT auto-rejoined here — the only
      // real consumer, SocialMediaLiveProvider, already listens to
      // `connectionStatus` and rejoins itself via `_rejoinLiveRoom()`,
      // which additionally processes the join ack and updates session
      // status. Also auto-rejoining here on every reconnect duplicated
      // that call, emitting `live:join` twice per reconnect.
      if (_pendingJoinLiveId != null) {
        _performJoin(_pendingJoinLiveId!);
      }
    });

    _socket!.onDisconnect((reason) {
      debugPrint('[LIVE_SOCKET][DISCONNECTED] reason=$reason');
      _connectionStatusController.add(LiveSocketConnectionState.disconnected);
    });

    _socket!.onConnectError((error) {
      debugPrint('[LIVE_SOCKET][CONNECT_ERROR] error=$error');
      _connectionStatusController.add(LiveSocketConnectionState.error);
    });

    _socket!.onError((error) {
      debugPrint('[LIVE_SOCKET][ERROR] error=$error');
    });

    _socket!.off('live:stats');
    _socket!.on('live:stats', (data) {
      debugPrint('[LIVE_SOCKET][STATS_RAW] data=$data');
      try {
        _statsController.add(
          LiveStatsEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][STATS_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:viewer-joined');
    _socket!.on('live:viewer-joined', (data) {
      debugPrint('[LIVE_SOCKET][VIEWER_JOINED_RAW] data=$data');
      try {
        _viewerJoinedController.add(
          LiveViewerEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][VIEWER_JOINED_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:viewer-left');
    _socket!.on('live:viewer-left', (data) {
      debugPrint('[LIVE_SOCKET][VIEWER_LEFT_RAW] data=$data');
      try {
        final userId = data['userId']?.toString();
        if (userId != null) {
          _viewerLeftController.add(userId);
        }
      } catch (e) {
        debugPrint('[LIVE_SOCKET][VIEWER_LEFT_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:comment');
    _socket!.on('live:comment', (data) {
      debugPrint(
        '[LIVE_SOCKET][COMMENT_RAW] runtimeType=${data.runtimeType} data=$data',
      );
      try {
        final event = LiveCommentEvent.fromJson(
          Map<String, dynamic>.from(data),
        );
        debugPrint(
          '[LIVE_SOCKET][COMMENT_PARSED] commentId=${event.commentId} textLength=${event.commentText.length} userId=${event.userId}',
        );
        _commentsController.add(event);
      } catch (e) {
        debugPrint('[LIVE_SOCKET][COMMENT_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:like');
    _socket!.on('live:like', (data) {
      debugPrint('[LIVE_SOCKET][LIKE_RAW] data=$data');
      try {
        _likesController.add(
          LiveLikeEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][LIKE_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:gift');
    _socket!.on('live:gift', (data) {
      debugPrint('[LIVE_SOCKET][GIFT_RAW] data=$data');
      try {
        _giftsController.add(
          LiveGiftEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][GIFT_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:viewer-muted');
    _socket!.on('live:viewer-muted', (data) {
      debugPrint('[LIVE_SOCKET][VIEWER_MUTED_RAW] data=$data');
      try {
        _viewerMutedController.add(
          LiveViewerMutedEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][VIEWER_MUTED_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:announcement');
    _socket!.on('live:announcement', (data) {
      debugPrint('[LIVE_SOCKET][ANNOUNCEMENT_RAW] data=$data');
      try {
        _announcementController.add(
          LiveAnnouncementEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][ANNOUNCEMENT_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:ended');
    _socket!.on('live:ended', (data) {
      debugPrint('[LIVE_SOCKET][ENDED_RAW] data=$data');
      try {
        _liveEndedController.add(
          LiveEndedEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][ENDED_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:state-changed');
    _socket!.on('live:state-changed', (data) {
      debugPrint('[LIVE_SOCKET][STATE_CHANGED_RAW] data=$data');
      try {
        _liveStateChangedController.add(
          LiveStateChangedEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][STATE_CHANGED_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:session-snapshot');
    _socket!.on('live:session-snapshot', (data) {
      debugPrint('[LIVE_SOCKET][SESSION_SNAPSHOT_RAW] data=$data');
      try {
        _sessionSnapshotController.add(
          LiveSessionSnapshotEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][SESSION_SNAPSHOT_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:guest-limit-updated');
    _socket!.on('live:guest-limit-updated', (data) {
      debugPrint('[LIVE_SOCKET][GUEST_LIMIT_UPDATED_RAW] data=$data');
      try {
        _guestLimitUpdatedController.add(
          LiveGuestLimitUpdatedEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][GUEST_LIMIT_UPDATED_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:guest-request-received');
    _socket!.on('live:guest-request-received', (data) {
      debugPrint('[LIVE_SOCKET][GUEST_REQUEST_RECEIVED] data=$data');
      try {
        _guestRequestReceivedController.add(
          LiveGuestRequestEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint(
          '[LIVE_SOCKET][GUEST_REQUEST_RECEIVED_PARSE_ERROR] error=$e',
        );
      }
    });

    _socket!.off('live:guest-request-accepted');
    _socket!.on('live:guest-request-accepted', (data) {
      debugPrint('[LIVE_SOCKET][GUEST_REQUEST_ACCEPTED] data=$data');
      try {
        _guestRequestAcceptedController.add(
          LiveGuestAcceptedEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint(
          '[LIVE_SOCKET][GUEST_REQUEST_ACCEPTED_PARSE_ERROR] error=$e',
        );
      }
    });

    _socket!.off('live:guest-request-rejected');
    _socket!.on('live:guest-request-rejected', (data) {
      debugPrint('[LIVE_SOCKET][GUEST_REQUEST_REJECTED] data=$data');
      try {
        _guestRequestRejectedController.add(
          LiveGuestRejectedEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint(
          '[LIVE_SOCKET][GUEST_REQUEST_REJECTED_PARSE_ERROR] error=$e',
        );
      }
    });

    _socket!.off('live:cohost-joined');
    _socket!.on('live:cohost-joined', (data) {
      debugPrint('[LIVE_SOCKET][COHOST_JOINED] data=$data');
      try {
        _coHostJoinedController.add(
          LiveCoHostJoinedEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][COHOST_JOINED_PARSE_ERROR] error=$e');
      }
    });

    _bindMapEvent('live:guest-invite-received', _guestInviteReceivedController);
    _bindMapEvent('live:guest-invite-accepted', _guestInviteAcceptedController);
    _bindMapEvent('live:guest-invite-declined', _guestInviteDeclinedController);
    _bindMapEvent(
      'live:moderator-invite-received',
      _moderatorInviteReceivedController,
    );
    _bindMapEvent(
      'live:moderator-invite-accepted',
      _moderatorInviteAcceptedController,
    );
    _bindMapEvent(
      'live:moderator-invite-declined',
      _moderatorInviteDeclinedController,
    );
    _bindMapEvent('live:moderator-added', _moderatorAddedController);

    _socket!.off('live:cohost-left');
    _socket!.on('live:cohost-left', (data) {
      debugPrint('[LIVE_SOCKET][COHOST_LEFT] data=$data');
      try {
        final userId = data['userId']?.toString();
        if (userId != null) _coHostLeftController.add(userId);
      } catch (e) {
        debugPrint('[LIVE_SOCKET][COHOST_LEFT_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:cohost-removed');
    _socket!.on('live:cohost-removed', (data) {
      debugPrint('[LIVE_SOCKET][COHOST_REMOVED] data=$data');
      try {
        final userId = data['userId']?.toString();
        if (userId != null) _coHostRemovedController.add(userId);
      } catch (e) {
        debugPrint('[LIVE_SOCKET][COHOST_REMOVED_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:cohost-media-state');
    _socket!.on('live:cohost-media-state', (data) {
      debugPrint('[LIVE_SOCKET][COHOST_MEDIA_STATE] data=$data');
      try {
        _coHostMediaStateController.add(
          LiveCoHostMediaStateEvent.fromJson(Map<String, dynamic>.from(data)),
        );
      } catch (e) {
        debugPrint('[LIVE_SOCKET][COHOST_MEDIA_STATE_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:participants-snapshot');
    _socket!.on('live:participants-snapshot', (data) {
      debugPrint('[LIVE_SOCKET][PARTICIPANTS_SNAPSHOT] data=$data');
      try {
        final snapshotLiveId = data['liveId']?.toString() ?? '';
        final list = (data['participants'] as List? ?? const [])
            .where((e) => e is Map && e['role']?.toString() != 'viewer')
            .map((e) {
              final participant = Map<String, dynamic>.from(e as Map);
              participant['liveId'] ??= snapshotLiveId;
              return LiveCoHostJoinedEvent.fromJson(participant);
            })
            .toList();
        _participantsSnapshotController.add(list);
      } catch (e) {
        debugPrint('[LIVE_SOCKET][PARTICIPANTS_SNAPSHOT_PARSE_ERROR] error=$e');
      }
    });
  }

  void _bindMapEvent(
    String eventName,
    StreamController<Map<String, dynamic>> controller,
  ) {
    _socket!.off(eventName);
    _socket!.on(eventName, (data) {
      debugPrint('[LIVE_SOCKET][$eventName] data=$data');
      try {
        controller.add(Map<String, dynamic>.from(data as Map));
      } catch (error) {
        debugPrint('[LIVE_SOCKET][$eventName][PARSE_ERROR] error=$error');
      }
    });
  }

  @override
  Future<LiveSocketAck> joinLive({required String liveId}) async {
    if (_socket == null || !_socket!.connected) {
      _pendingJoinLiveId = liveId;
      debugPrint(
        '[LIVE_SOCKET][JOIN_WAITING] Socket not connected. Will join on connect. liveId=$liveId',
      );
      return LiveSocketAck(
        success: true,
        message: 'Join queued (waiting for connection)',
      );
    }

    return _performJoin(liveId);
  }

  Future<LiveSocketAck> _performJoin(String liveId) async {
    _pendingJoinLiveId = null;

    // Try to parse liveId as int if possible, as backend example used a number
    dynamic finalLiveId = liveId;
    final numericId = int.tryParse(liveId);
    if (numericId != null) {
      finalLiveId = numericId;
    }

    final completer = Completer<LiveSocketAck>();
    debugPrint(
      '[LIVE_SOCKET][JOIN_SEND] liveId=$finalLiveId type=${finalLiveId.runtimeType}',
    );

    _socket!.emitWithAck(
      'live:join',
      {'liveId': finalLiveId},
      ack: (response) {
        debugPrint(
          '[LIVE_SOCKET][JOIN_ACK] liveId=$finalLiveId response=$response',
        );
        try {
          final ack = LiveSocketAck.fromJson(response);
          completer.complete(ack);
        } catch (e) {
          completer.complete(
            LiveSocketAck(success: false, message: 'Invalid ack format'),
          );
        }
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        debugPrint('[LIVE_SOCKET][JOIN_TIMEOUT] liveId=$finalLiveId');
        return LiveSocketAck(success: false, message: 'Join timeout');
      },
    );
  }

  @override
  Future<void> leaveLive() async {
    _pendingJoinLiveId = null;
    if (_socket != null && _socket!.connected) {
      debugPrint('[LIVE_SOCKET][LEAVE] Leaving room');
      _socket!.emit('live:leave');
    }
  }

  @override
  Future<LiveSocketAck> notifyCoHostJoined({
    required String liveId,
    required String userId,
    required int agoraUid,
    required int seatIndex,
    required String role,
    required String firstName,
    required String lastName,
    String? userImage,
  }) async {
    if (_socket == null || !_socket!.connected) {
      return LiveSocketAck(
        success: false,
        message: 'Socket disconnected',
        code: 'SOCKET_DISCONNECTED',
      );
    }

    final payload = {
      'liveId': liveId,
      'userId': userId,
      'agoraUid': agoraUid,
      'seatIndex': seatIndex,
      'role': role,
      'firstName': firstName,
      'lastName': lastName,
      'userImage': userImage,
      'microphoneMuted': false,
      'cameraEnabled': true,
    };

    debugPrint('[LIVE_SOCKET][COHOST_JOINED_EMIT] data=$payload');
    return _emitMutationWithAck(
      event: 'live:cohost-joined',
      payload: payload,
      logLabel: 'COHOST_JOINED',
    );
  }

  @override
  Future<LiveSocketAck> notifyCoHostLeft({
    required String liveId,
    required String userId,
  }) async {
    if (_socket == null || !_socket!.connected) {
      return LiveSocketAck(
        success: false,
        message: 'Socket disconnected',
        code: 'SOCKET_DISCONNECTED',
      );
    }

    final payload = {'liveId': liveId, 'userId': userId};

    debugPrint('[LIVE_SOCKET][COHOST_LEFT_EMIT] data=$payload');
    return _emitMutationWithAck(
      event: 'live:cohost-left',
      payload: payload,
      logLabel: 'COHOST_LEFT',
    );
  }

  Future<LiveSocketAck> _emitMutationWithAck({
    required String event,
    required Map<String, dynamic> payload,
    required String logLabel,
  }) async {
    final socket = _socket;
    if (socket == null || !socket.connected) {
      return LiveSocketAck(
        success: false,
        message: 'Socket disconnected',
        code: 'SOCKET_DISCONNECTED',
      );
    }

    final completer = Completer<LiveSocketAck>();
    socket.emitWithAck(
      event,
      payload,
      ack: (response) {
        debugPrint('[LIVE_SOCKET][${logLabel}_ACK] response=$response');
        if (!completer.isCompleted) {
          completer.complete(LiveSocketAck.fromJson(response));
        }
      },
    );
    return completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => LiveSocketAck(
        success: false,
        message: '$event acknowledgement timed out',
        code: 'ACK_TIMEOUT',
      ),
    );
  }

  @override
  Future<void> updateCoHostMediaState({
    required String liveId,
    required String userId,
    bool? microphoneMuted,
    bool? cameraEnabled,
  }) async {
    if (_socket == null || !_socket!.connected) return;

    final payload = {
      'liveId': liveId,
      'userId': userId,
      if (microphoneMuted != null) 'microphoneMuted': microphoneMuted,
      if (cameraEnabled != null) 'cameraEnabled': cameraEnabled,
    };

    debugPrint('[LIVE_SOCKET][COHOST_MEDIA_STATE_EMIT] data=$payload');
    _socket!.emit('live:cohost-media-state', payload);
  }

  @override
  Future<void> toggleLivePause({
    required String liveId,
    required bool isPaused,
  }) async {
    if (_socket == null || !_socket!.connected) {
      debugPrint('[LIVE_SOCKET][TOGGLE_PAUSE_SKIP] socket disconnected');
      return;
    }

    final payload = {
      'liveId': liveId,
      'status': isPaused ? 'paused' : 'active',
    };

    debugPrint('[LIVE_SOCKET][TOGGLE_PAUSE_EMIT] data=$payload');
    _socket!.emit('live:state-changed', payload);
  }

  @override
  Future<void> sendHostHeartbeat({
    required String liveId,
    required String hostUserId,
    required String sessionId,
  }) async {
    if (_socket == null || !_socket!.connected) {
      debugPrint('[LIVE_SOCKET][HEARTBEAT_SKIP] socket disconnected');
      return;
    }

    final payload = {
      'liveId': liveId,
      'hostUserId': hostUserId,
      'sessionId': sessionId,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    };

    debugPrint('[LIVE_SOCKET][HEARTBEAT_EMIT] data=$payload');
    _socket!.emit('live:host-heartbeat', payload);
  }

  @override
  Future<void> dispose() async {
    await leaveLive();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;

    _statsController.close();
    _viewerJoinedController.close();
    _viewerLeftController.close();
    _commentsController.close();
    _likesController.close();
    _giftsController.close();
    _viewerMutedController.close();
    _announcementController.close();
    _liveEndedController.close();
    _liveStateChangedController.close();
    _sessionSnapshotController.close();
    _guestLimitUpdatedController.close();
    _connectionStatusController.close();
    _guestRequestReceivedController.close();
    _guestRequestAcceptedController.close();
    _guestRequestRejectedController.close();
    _coHostJoinedController.close();
    _coHostLeftController.close();
    _coHostRemovedController.close();
    _coHostMediaStateController.close();
    _participantsSnapshotController.close();
    _guestInviteReceivedController.close();
    _guestInviteAcceptedController.close();
    _guestInviteDeclinedController.close();
    _moderatorInviteReceivedController.close();
    _moderatorInviteAcceptedController.close();
    _moderatorInviteDeclinedController.close();
    _moderatorAddedController.close();
  }
}
