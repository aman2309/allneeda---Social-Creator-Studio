import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:mr_amani_customer_app/features/live/data/models/live_socket_events.dart';

abstract class LiveSocketService {
  Future<void> connect({
    required String baseUrl,
    required String accessToken,
  });

  Future<LiveSocketAck> joinLive({
    required String liveId,
  });

  Future<void> leaveLive();

  Stream<LiveStatsEvent> get stats;
  Stream<LiveViewerEvent> get viewerJoined;
  Stream<String> get viewerLeft;
  Stream<LiveCommentEvent> get comments;
  Stream<LiveLikeEvent> get likes;
  Stream<LiveGiftEvent> get gifts;
  Stream<LiveViewerMutedEvent> get viewerMuted;
  Stream<LiveEndedEvent> get liveEnded;
  Stream<LiveSocketConnectionState> get connectionStatus;

  Future<void> dispose();
}

class LiveSocketServiceImpl implements LiveSocketService {
  IO.Socket? _socket;
  String? _currentRoomId;
  String? _baseUrl;
  String? _accessToken;
  String? _pendingJoinLiveId;

  final _statsController = StreamController<LiveStatsEvent>.broadcast();
  final _viewerJoinedController = StreamController<LiveViewerEvent>.broadcast();
  final _viewerLeftController = StreamController<String>.broadcast();
  final _commentsController = StreamController<LiveCommentEvent>.broadcast();
  final _likesController = StreamController<LiveLikeEvent>.broadcast();
  final _giftsController = StreamController<LiveGiftEvent>.broadcast();
  final _viewerMutedController = StreamController<LiveViewerMutedEvent>.broadcast();
  final _liveEndedController = StreamController<LiveEndedEvent>.broadcast();
  final _connectionStatusController = StreamController<LiveSocketConnectionState>.broadcast();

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
  Stream<LiveEndedEvent> get liveEnded => _liveEndedController.stream;
  @override
  Stream<LiveSocketConnectionState> get connectionStatus => _connectionStatusController.stream;

  @override
  Future<void> connect({
    required String baseUrl,
    required String accessToken,
  }) async {
    if (_socket != null && _socket!.connected && _baseUrl == baseUrl && _accessToken == accessToken) {
      debugPrint('[LIVE_SOCKET][CONNECT_SKIP] Already connected to same server');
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

    debugPrint('[LIVE_SOCKET][NEW_INSTANCE] path=/social/socket.io/social-media');
    debugPrint('[LIVE_SOCKET][CONFIG] url=$fullUrl path=/social/socket.io/social-media namespace=/live');
    debugPrint('[LIVE_SOCKET][AUTH] tokenPresent=${accessToken.trim().isNotEmpty} tokenLength=${accessToken.length}');
    debugPrint('[LIVE_SOCKET][CONNECTING] origin=$socketOrigin');

    _socket = IO.io(
      fullUrl,
      IO.OptionBuilder()
          .setPath('/social/socket.io/social-media')
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableForceNew()
          .setAuth({'token': accessToken})
          .setExtraHeaders({
            'Authorization': 'Bearer $accessToken',
          })
          .setReconnectionAttempts(5)
          .setReconnectionDelay(2000)
          .build(),
    );

    _setupListeners();
    _socket!.connect();
  }

  void _setupListeners() {
    if (_socket == null) return;

    _socket!.onConnect((_) {
      debugPrint('[LIVE_SOCKET][CONNECTED] socketId=${_socket!.id}');
      _connectionStatusController.add(LiveSocketConnectionState.connected);
      
      // Perform pending join if exists
      if (_pendingJoinLiveId != null) {
        _performJoin(_pendingJoinLiveId!);
      } else if (_currentRoomId != null) {
        _performJoin(_currentRoomId!);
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
        _statsController.add(LiveStatsEvent.fromJson(Map<String, dynamic>.from(data)));
      } catch (e) {
        debugPrint('[LIVE_SOCKET][STATS_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:viewer-joined');
    _socket!.on('live:viewer-joined', (data) {
      debugPrint('[LIVE_SOCKET][VIEWER_JOINED_RAW] data=$data');
      try {
        _viewerJoinedController.add(LiveViewerEvent.fromJson(Map<String, dynamic>.from(data)));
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
      debugPrint('[LIVE_SOCKET][COMMENT_RAW] runtimeType=${data.runtimeType} data=$data');
      try {
        final event = LiveCommentEvent.fromJson(Map<String, dynamic>.from(data));
        debugPrint('[LIVE_SOCKET][COMMENT_PARSED] commentId=${event.commentId} textLength=${event.commentText.length} userId=${event.userId}');
        _commentsController.add(event);
      } catch (e) {
        debugPrint('[LIVE_SOCKET][COMMENT_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:like');
    _socket!.on('live:like', (data) {
      debugPrint('[LIVE_SOCKET][LIKE_RAW] data=$data');
      try {
        _likesController.add(LiveLikeEvent.fromJson(Map<String, dynamic>.from(data)));
      } catch (e) {
        debugPrint('[LIVE_SOCKET][LIKE_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:gift');
    _socket!.on('live:gift', (data) {
      debugPrint('[LIVE_SOCKET][GIFT_RAW] data=$data');
      try {
        _giftsController.add(LiveGiftEvent.fromJson(Map<String, dynamic>.from(data)));
      } catch (e) {
        debugPrint('[LIVE_SOCKET][GIFT_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:viewer-muted');
    _socket!.on('live:viewer-muted', (data) {
      debugPrint('[LIVE_SOCKET][VIEWER_MUTED_RAW] data=$data');
      try {
        _viewerMutedController.add(LiveViewerMutedEvent.fromJson(Map<String, dynamic>.from(data)));
      } catch (e) {
        debugPrint('[LIVE_SOCKET][VIEWER_MUTED_PARSE_ERROR] error=$e');
      }
    });

    _socket!.off('live:ended');
    _socket!.on('live:ended', (data) {
      debugPrint('[LIVE_SOCKET][ENDED_RAW] data=$data');
      try {
        _liveEndedController.add(LiveEndedEvent.fromJson(Map<String, dynamic>.from(data)));
      } catch (e) {
        debugPrint('[LIVE_SOCKET][ENDED_PARSE_ERROR] error=$e');
      }
    });
  }

  @override
  Future<LiveSocketAck> joinLive({required String liveId}) async {
    _currentRoomId = liveId;
    if (_socket == null || !_socket!.connected) {
      _pendingJoinLiveId = liveId;
      debugPrint('[LIVE_SOCKET][JOIN_WAITING] Socket not connected. Will join on connect. liveId=$liveId');
      return LiveSocketAck(success: true, message: 'Join queued (waiting for connection)');
    }

    return _performJoin(liveId);
  }

  Future<LiveSocketAck> _performJoin(String liveId) async {
    _pendingJoinLiveId = null;
    _currentRoomId = liveId;

    // Try to parse liveId as int if possible, as backend example used a number
    dynamic finalLiveId = liveId;
    final numericId = int.tryParse(liveId);
    if (numericId != null) {
      finalLiveId = numericId;
    }

    final completer = Completer<LiveSocketAck>();
    debugPrint('[LIVE_SOCKET][JOIN_SEND] liveId=$finalLiveId type=${finalLiveId.runtimeType}');
    
    _socket!.emitWithAck('live:join', {'liveId': finalLiveId}, ack: (response) {
      debugPrint('[LIVE_SOCKET][JOIN_ACK] liveId=$finalLiveId response=$response');
      try {
        final ack = LiveSocketAck.fromJson(response);
        completer.complete(ack);
      } catch (e) {
        completer.complete(LiveSocketAck(success: false, message: 'Invalid ack format'));
      }
    });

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
    _currentRoomId = null;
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
    _liveEndedController.close();
    _connectionStatusController.close();
  }
}
