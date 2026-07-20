import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../constants/app_constants.dart';
import '../utils/token_storage.dart';

/// Socket.IO service for managing real-time connections
class SocketService {
  SocketService._();

  static SocketService? _instance;
  static SocketService get instance {
    _instance ??= SocketService._();
    return _instance!;
  }

  IO.Socket? _socket;
  bool _isConnected = false;
  bool _isConnecting = false;

  // Stream controllers for socket events
  final _connectedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _receiveMessageController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _messageSentController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _userTypingController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _chatHistoryController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _onlineUsersController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _userOnlineStatusController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _userConnectedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _userDisconnectedController =
      StreamController<Map<String, dynamic>>.broadcast();
  final _errorController = StreamController<String>.broadcast();
  final _connectionStatusController = StreamController<bool>.broadcast();

  // Public streams
  Stream<Map<String, dynamic>> get connectedStream =>
      _connectedController.stream;
  Stream<Map<String, dynamic>> get receiveMessageStream =>
      _receiveMessageController.stream;
  Stream<Map<String, dynamic>> get messageSentStream =>
      _messageSentController.stream;
  Stream<Map<String, dynamic>> get userTypingStream =>
      _userTypingController.stream;
  Stream<Map<String, dynamic>> get chatHistoryStream =>
      _chatHistoryController.stream;
  Stream<Map<String, dynamic>> get onlineUsersStream =>
      _onlineUsersController.stream;
  Stream<Map<String, dynamic>> get userOnlineStatusStream =>
      _userOnlineStatusController.stream;
  Stream<Map<String, dynamic>> get userConnectedStream =>
      _userConnectedController.stream;
  Stream<Map<String, dynamic>> get userDisconnectedStream =>
      _userDisconnectedController.stream;
  Stream<String> get errorStream => _errorController.stream;
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;

  bool get isConnected => _isConnected;
  IO.Socket? get socket => _socket;

  /// Connect to Socket.IO server
  Future<void> connect() async {
    if (_isConnecting || _isConnected) {
      if (kDebugMode) {
        debugPrint('SocketService: Already connected or connecting');
      }
      return;
    }

    _isConnecting = true;

    try {
      final token = await TokenStorage.getAccessToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found');
      }

      if (kDebugMode) {
        debugPrint('SocketService: Connecting to ${AppConstants.baseUrl}');
      }

      _socket = IO.io(
        AppConstants.baseUrl,
        IO.OptionBuilder()
            .setTransports(['websocket', 'polling'])
            .setAuth({'token': token})
            .setExtraHeaders({'Authorization': 'Bearer $token'})
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionAttempts(5)
            .setReconnectionDelay(1000)
            .setReconnectionDelayMax(5000)
            .build(),
      );

      _setupEventListeners();
    } catch (e) {
      _isConnecting = false;
      if (kDebugMode) {
        debugPrint('SocketService: Connection error: $e');
      }
      _errorController.add(e.toString());
      rethrow;
    }
  }

  /// Setup event listeners
  void _setupEventListeners() {
    if (_socket == null) return;

    _socket!.onConnect((_) {
      _isConnected = true;
      _isConnecting = false;
      if (kDebugMode) {
        debugPrint('SocketService: Connected with ID: ${_socket!.id}');
      }
      _connectionStatusController.add(true);
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      _isConnecting = false;
      if (kDebugMode) {
        debugPrint('SocketService: Disconnected');
      }
      _connectionStatusController.add(false);
    });

    _socket!.onConnectError((error) {
      _isConnected = false;
      _isConnecting = false;
      if (kDebugMode) {
        debugPrint('SocketService: Connection error: $error');
      }
      _errorController.add(error.toString());
      _connectionStatusController.add(false);
    });

    _socket!.onError((error) {
      if (kDebugMode) {
        debugPrint('SocketService: Error: $error');
      }
      _errorController.add(error.toString());
    });

    // Chat events
    _socket!.on('connected', (data) {
      if (kDebugMode) {
        debugPrint('SocketService: Received connected event: $data');
      }
      _connectedController.add(
        data is Map ? Map<String, dynamic>.from(data) : {'data': data},
      );
    });

    _socket!.on('receive_message', (data) {
      if (kDebugMode) {
        debugPrint('SocketService: Received message: $data');
      }
      _receiveMessageController.add(
        data is Map ? Map<String, dynamic>.from(data) : {'data': data},
      );
    });

    _socket!.on('message_sent', (data) {
      if (kDebugMode) {
        debugPrint('SocketService: Message sent: $data');
      }
      _messageSentController.add(
        data is Map ? Map<String, dynamic>.from(data) : {'data': data},
      );
    });

    _socket!.on('user_typing', (data) {
      if (kDebugMode) {
        debugPrint('SocketService: User typing: $data');
      }
      _userTypingController.add(
        data is Map ? Map<String, dynamic>.from(data) : {'data': data},
      );
    });

    _socket!.on('chat_history', (data) {
      if (kDebugMode) {
        debugPrint('SocketService: Chat history: $data');
      }
      _chatHistoryController.add(
        data is Map ? Map<String, dynamic>.from(data) : {'data': data},
      );
    });

    _socket!.on('online_users', (data) {
      if (kDebugMode) {
        debugPrint('SocketService: Online users: $data');
      }
      _onlineUsersController.add(
        data is Map ? Map<String, dynamic>.from(data) : {'data': data},
      );
    });

    _socket!.on('user_online_status', (data) {
      if (kDebugMode) {
        debugPrint('SocketService: User online status: $data');
      }
      _userOnlineStatusController.add(
        data is Map ? Map<String, dynamic>.from(data) : {'data': data},
      );
    });

    _socket!.on('user_connected', (data) {
      if (kDebugMode) {
        debugPrint('SocketService: User connected: $data');
      }
      _userConnectedController.add(
        data is Map ? Map<String, dynamic>.from(data) : {'data': data},
      );
    });

    _socket!.on('user_disconnected', (data) {
      if (kDebugMode) {
        debugPrint('SocketService: User disconnected: $data');
      }
      _userDisconnectedController.add(
        data is Map ? Map<String, dynamic>.from(data) : {'data': data},
      );
    });

    _socket!.on('error', (data) {
      final errorMessage = data is Map
          ? (data['message'] ?? data.toString())
          : data.toString();
      if (kDebugMode) {
        debugPrint('SocketService: Server error: $errorMessage');
      }
      _errorController.add(errorMessage);
    });
  }

  /// Emit an event to the server
  void emit(String event, [dynamic data]) {
    if (!_isConnected || _socket == null) {
      if (kDebugMode) {
        debugPrint('SocketService: Cannot emit - not connected');
      }
      return;
    }

    if (kDebugMode) {
      debugPrint('SocketService: Emitting $event with data: $data');
    }

    _socket!.emit(event, data);
  }

  /// Disconnect from server
  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
      _isConnecting = false;
      if (kDebugMode) {
        debugPrint('SocketService: Disconnected and disposed');
      }
    }
  }

  /// Dispose all resources
  void dispose() {
    disconnect();
    _connectedController.close();
    _receiveMessageController.close();
    _messageSentController.close();
    _userTypingController.close();
    _chatHistoryController.close();
    _onlineUsersController.close();
    _userOnlineStatusController.close();
    _userConnectedController.close();
    _userDisconnectedController.close();
    _errorController.close();
    _connectionStatusController.close();
  }
}
