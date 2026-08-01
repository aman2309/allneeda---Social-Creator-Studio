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
  String? _lastToken;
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
  final _memberRoleChangedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _groupMetadataUpdatedController =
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
  Stream<Map<String, dynamic>> get memberRoleChangedStream =>
      _memberRoleChangedController.stream;
  Stream<Map<String, dynamic>> get groupMetadataUpdatedStream =>
      _groupMetadataUpdatedController.stream;
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;
  Stream<String> get errorStream => _errorController.stream;

  bool get isConnected => _isConnected;

  /// Completes only after Socket.IO's `connect` event, preventing callers from
  /// emitting room/message events while the handshake is still in progress.
  Future<void> connect() async {
    print('[CHAT_SOCKET] Starting connect sequence...');

    final token = await TokenStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      print('[CHAT_SOCKET] Aborting: No access token');
      throw StateError('Access token is required');
    }

    if (_isConnected && _lastToken == token) {
      print('[CHAT_SOCKET] Skipping: Already connected');
      return;
    }
    if (_isConnecting && _lastToken == token) {
      return _connectCompleter!.future;
    }

    if (_socket != null) {
      print('[CHAT_SOCKET] Cleaning up old socket');
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
    }

    _lastToken = token;
    _isConnecting = true;
    _connectCompleter = Completer<void>();

    // Backend configuration:
    // Origin: https://api-dev.allneeda.com/chat
    // Path: /socket.io/chat
    // Namespace: /chat
    
    final String socketBaseUrl;
    final String socketPath;
    
    if (AppConstants.useServerApi) {
      // Host + Namespace. Use a clean origin to avoid port 0 parsing issues.
      socketBaseUrl = 'https://api-dev.allneeda.com/chat'; 
      socketPath = '/chat/socket.io/chat'; 
    } else {
      socketBaseUrl = AppConstants.chatSocketUrl; 
      socketPath = '/socket.io/chat';
    }

    print('[CHAT_SOCKET] URL: $socketBaseUrl');
    print('[CHAT_SOCKET] Path: $socketPath');

    final socket = io.io(
      socketBaseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setPath(socketPath)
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
    
    print('[CHAT_SOCKET] Invoking socket.connect()');
    socket.connect();

    try {
      await _connectCompleter!.future.timeout(const Duration(seconds: 15));
      print('[CHAT_SOCKET] Handshake completed successfully');
    } on TimeoutException {
      print('[CHAT_SOCKET] Connection timed out after 15s');
      _failConnection('Chat connection timed out');
      rethrow;
    } catch (e) {
      print('[CHAT_SOCKET] Fatal connection error: $e');
      _failConnection(e.toString());
      rethrow;
    }
  }

  void _registerListeners(io.Socket socket) {
    socket.onConnect((_) {
      print('[CHAT_SOCKET] onConnect: socketId=${socket.id}');
      _isConnected = true;
      _isConnecting = false;
      _connectionStatusController.add(true);
      if (!(_connectCompleter?.isCompleted ?? true)) {
        _connectCompleter!.complete();
      }
    });

    socket.onReconnect((_) {
      print('[CHAT_SOCKET] onReconnect');
      _isConnected = true;
      _connectionStatusController.add(true);
    });

    socket.onAny((event, data) {
      print('[CHAT_SOCKET][RAW_EVENT] event=$event data=$data');
    });

    socket.onDisconnect((reason) {
      print('[CHAT_SOCKET] onDisconnect: reason=$reason');
      _isConnected = false;
      _isConnecting = false;
      _connectionStatusController.add(false);
    });

    socket.onConnectError((error) {
      print('[CHAT_SOCKET] onConnectError: $error');
      _failConnection(_errorMessage(error));
    });

    socket.onError((error) {
      print('[CHAT_SOCKET] onError: $error');
      _errorController.add(_errorMessage(error));
    });

    // Message events
    _onMap(socket, 'message:new', _messageController);

    // Conversation events
    _onMap(socket, 'conversation:updated', _conversationUpdatedController);

    // Typing events
    _onMap(socket, 'message:typing', _typingController);

    // Read acknowledgement events
    _onMap(socket, 'message:read:ack', _readAckController);
    _onMap(socket, 'message_read', _readAckController);

    // Message status events
    _onMap(socket, 'message:delivered', _messageDeliveredController);
    _onMap(socket, 'message:deleted', _messageDeletedController);

    // Reaction events
    _onMap(socket, 'message:reaction', _messageReactionController);
    _onMap(socket, 'reaction_added', _messageReactionController);

    // Administrative events
    _onMap(socket, 'conversation:deleted', _conversationDeletedController);
    _onMap(socket, 'member_role_changed', _memberRoleChangedController);
    _onMap(socket, 'group_metadata_updated', _groupMetadataUpdatedController);
  }

  void _onMap(
    io.Socket socket,
    String event,
    StreamController<Map<String, dynamic>> controller,
  ) {
    socket.on(event, (data) {
      if (kDebugMode) {
        debugPrint('Chat socket event: $event, data: $data');
      }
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
    print('[CHAT_SOCKET] emitWithAck: event=$event');
    if (!_isConnected || _socket == null) {
      print('[CHAT_SOCKET] emitWithAck FAILED: Not connected');
      throw StateError('Chat socket is not connected');
    }
    final completer = Completer<Map<String, dynamic>>();
    _socket!.emitWithAck(
      event,
      payload,
      ack: (response) {
        print('[CHAT_SOCKET] ACK received for $event: $response');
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
