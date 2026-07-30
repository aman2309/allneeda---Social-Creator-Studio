import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../constants/app_constants.dart';
import '../utils/token_storage.dart';

/// Socket.IO connection dedicated to chat-service v2.
class SocketService {
  SocketService._();

  static SocketService? _instance;
  static SocketService get instance => _instance ??= SocketService._();

  io.Socket? _socket;
  bool _isConnected = false;
  bool _isConnecting = false;
  Completer<void>? _connectCompleter;

  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  final _conversationUpdatedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _typingController = StreamController<Map<String, dynamic>>.broadcast();
  final _readAckController = StreamController<Map<String, dynamic>>.broadcast();
  final _messageDeletedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _messageReactionController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _messageDeliveredController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _conversationDeletedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _connectionStatusController = StreamController<bool>.broadcast();
  final _errorController = StreamController<String>.broadcast();

  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  Stream<Map<String, dynamic>> get conversationUpdatedStream =>
      _conversationUpdatedController.stream;
  Stream<Map<String, dynamic>> get typingStream => _typingController.stream;
  Stream<Map<String, dynamic>> get readAckStream => _readAckController.stream;
  Stream<Map<String, dynamic>> get messageDeletedStream =>
      _messageDeletedController.stream;
  Stream<Map<String, dynamic>> get messageReactionStream =>
      _messageReactionController.stream;
  Stream<Map<String, dynamic>> get messageDeliveredStream =>
      _messageDeliveredController.stream;
  Stream<Map<String, dynamic>> get conversationDeletedStream =>
      _conversationDeletedController.stream;
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;
  Stream<String> get errorStream => _errorController.stream;

  bool get isConnected => _isConnected;

  /// Completes only after Socket.IO's `connect` event, preventing callers from
  /// emitting room/message events while the handshake is still in progress.
  Future<void> connect() async {
    if (_isConnected) return;
    if (_isConnecting) return _connectCompleter!.future;

    final token = await TokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      throw StateError('Access token is required');
    }

    _isConnecting = true;
    _connectCompleter = Completer<void>();

    final socket = io.io(
      AppConstants.chatSocketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setPath(AppConstants.chatSocketPath)
          .setAuth({'token': token})
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .enableForceNew()
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(5000)
          .build(),
    );
    _socket = socket;
    _registerListeners(socket);
    socket.connect();

    try {
      await _connectCompleter!.future.timeout(const Duration(seconds: 15));
    } on TimeoutException {
      _failConnection('Chat connection timed out');
      rethrow;
    }
  }

  void _registerListeners(io.Socket socket) {
    socket.onConnect((_) {
      _isConnected = true;
      _isConnecting = false;
      _connectionStatusController.add(true);
      if (!(_connectCompleter?.isCompleted ?? true)) {
        _connectCompleter!.complete();
      }
      if (kDebugMode) {
        debugPrint('Chat socket connected: ${socket.id}');
      }
    });

    socket.onDisconnect((_) {
      _isConnected = false;
      _isConnecting = false;
      _connectionStatusController.add(false);
    });

    socket.onConnectError((error) {
      _failConnection(_errorMessage(error));
    });
    socket.onError((error) => _errorController.add(_errorMessage(error)));

    _onMap(socket, 'message:new', _messageController);
    _onMap(socket, 'conversation:updated', _conversationUpdatedController);
    _onMap(socket, 'message:typing', _typingController);
    _onMap(socket, 'message:read:ack', _readAckController);
    _onMap(socket, 'message:deleted', _messageDeletedController);
    _onMap(socket, 'message:reaction', _messageReactionController);
    _onMap(socket, 'message:delivered', _messageDeliveredController);
    _onMap(socket, 'conversation:deleted', _conversationDeletedController);
  }

  void _onMap(
    io.Socket socket,
    String event,
    StreamController<Map<String, dynamic>> controller,
  ) {
    socket.on(event, (data) {
      if (data is Map) {
        controller.add(Map<String, dynamic>.from(data));
      }
    });
  }

  void _failConnection(String message) {
    _isConnected = false;
    _isConnecting = false;
    _connectionStatusController.add(false);
    _errorController.add(message);
    if (!(_connectCompleter?.isCompleted ?? true)) {
      _connectCompleter!.completeError(StateError(message));
    }
  }

  String _errorMessage(dynamic error) {
    if (error is Map && error['message'] != null) {
      return error['message'].toString();
    }
    return error?.toString() ?? 'Chat socket error';
  }

  Future<Map<String, dynamic>> emitWithAck(
    String event,
    Map<String, dynamic> payload,
  ) async {
    if (!_isConnected || _socket == null) {
      throw StateError('Chat socket is not connected');
    }
    final completer = Completer<Map<String, dynamic>>();
    _socket!.emitWithAck(
      event,
      payload,
      ack: (response) {
        if (completer.isCompleted) return;
        if (response is Map) {
          completer.complete(Map<String, dynamic>.from(response));
        } else {
          completer.completeError(
            StateError('Invalid acknowledgement for $event'),
          );
        }
      },
    );
    return completer.future.timeout(const Duration(seconds: 10));
  }

  void emit(String event, Map<String, dynamic> payload) {
    if (!_isConnected || _socket == null) {
      throw StateError('Chat socket is not connected');
    }
    _socket!.emit(event, payload);
  }

  Future<void> disconnect() async {
    final socket = _socket;
    _socket = null;
    _isConnected = false;
    _isConnecting = false;
    if (socket != null) {
      socket.disconnect();
      socket.dispose();
    }
    _connectionStatusController.add(false);
  }
}
