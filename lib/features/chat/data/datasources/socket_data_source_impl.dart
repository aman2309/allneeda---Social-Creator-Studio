import 'dart:async';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/socket_service.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/online_user.dart';
import '../models/chat_message_model.dart';
import '../models/online_user_model.dart';
import 'socket_data_source.dart';

/// Socket data source implementation
class SocketDataSourceImpl implements SocketDataSource {
  SocketDataSourceImpl(this._socketService);

  final SocketService _socketService;

  // Stream controllers for converting socket events to typed streams
  final _receiveMessageController = StreamController<ChatMessage>.broadcast();
  final _chatHistoryController =
      StreamController<List<ChatMessage>>.broadcast();
  final _onlineUsersController = StreamController<List<OnlineUser>>.broadcast();
  final _userOnlineStatusController = StreamController<bool>.broadcast();

  StreamSubscription<Map<String, dynamic>>? _receiveMessageSub;
  StreamSubscription<Map<String, dynamic>>? _chatHistorySub;
  StreamSubscription<Map<String, dynamic>>? _onlineUsersSub;
  StreamSubscription<Map<String, dynamic>>? _userOnlineStatusSub;

  bool _isInitialized = false;

  void _initializeListeners() {
    if (_isInitialized) return;
    _isInitialized = true;

    // Listen to receive_message events
    _receiveMessageSub = _socketService.receiveMessageStream.listen((data) {
      try {
        final message = ChatMessageModel.fromJson(data);
        _receiveMessageController.add(message);
      } catch (e) {
        _receiveMessageController.addError(e);
      }
    });

    // Listen to chat_history events
    _chatHistorySub = _socketService.chatHistoryStream.listen((data) {
      try {
        if (data['success'] == true && data['data'] != null) {
          final messages = (data['data'] as List<dynamic>)
              .map(
                (item) =>
                    ChatMessageModel.fromJson(item as Map<String, dynamic>),
              )
              .toList();
          _chatHistoryController.add(messages);
        }
      } catch (e) {
        _chatHistoryController.addError(e);
      }
    });

    // Listen to online_users events
    _onlineUsersSub = _socketService.onlineUsersStream.listen((data) {
      try {
        if (data['success'] == true && data['data'] != null) {
          final users = (data['data'] as List<dynamic>)
              .map(
                (item) =>
                    OnlineUserModel.fromJson(item as Map<String, dynamic>),
              )
              .toList();
          _onlineUsersController.add(users);
        }
      } catch (e) {
        _onlineUsersController.addError(e);
      }
    });

    // Listen to user_online_status events
    _userOnlineStatusSub = _socketService.userOnlineStatusStream.listen((data) {
      try {
        final isOnline = data['isOnline'] as bool? ?? false;
        _userOnlineStatusController.add(isOnline);
      } catch (e) {
        _userOnlineStatusController.addError(e);
      }
    });
  }

  @override
  Future<void> connect() async {
    try {
      await _socketService.connect();
      _initializeListeners();
    } catch (e) {
      throw NetworkException(
        'Failed to connect to chat server: ${e.toString()}',
      );
    }
  }

  @override
  Future<void> disconnect() async {
    await _receiveMessageSub?.cancel();
    await _chatHistorySub?.cancel();
    await _onlineUsersSub?.cancel();
    await _userOnlineStatusSub?.cancel();
    _socketService.disconnect();
    _isInitialized = false;
  }

  @override
  Future<void> sendMessage({
    required int receiverId,
    String? message,
    String? fileImage,
    String? emozi,
  }) async {
    if (!_socketService.isConnected) {
      throw NetworkException('Not connected to chat server');
    }

    if (message == null && fileImage == null && emozi == null) {
      throw ValidationException('Message, file image, or emoji is required');
    }

    _socketService.emit('send_message', {
      'receiverId': receiverId,
      'message': message,
      'fileImage': fileImage,
      'emozi': emozi,
    });
  }

  @override
  Future<void> sendTypingIndicator({
    required int receiverId,
    required bool isTyping,
  }) async {
    if (!_socketService.isConnected) {
      throw NetworkException('Not connected to chat server');
    }

    _socketService.emit('typing', {
      'receiverId': receiverId,
      'isTyping': isTyping,
    });
  }

  @override
  Future<void> getChatHistory({
    required int otherUserId,
    int page = 1,
    int limit = 50,
  }) async {
    if (!_socketService.isConnected) {
      throw NetworkException('Not connected to chat server');
    }

    _socketService.emit('get_chat_history', {
      'otherUserId': otherUserId,
      'page': page,
      'limit': limit,
    });
  }

  @override
  Future<void> getOnlineUsers() async {
    if (!_socketService.isConnected) {
      throw NetworkException('Not connected to chat server');
    }

    _socketService.emit('get_online_users');
  }

  @override
  Future<void> checkUserOnline(int userId) async {
    if (!_socketService.isConnected) {
      throw NetworkException('Not connected to chat server');
    }

    _socketService.emit('check_user_online', {'userId': userId});
  }

  @override
  Stream<ChatMessage> receiveMessage() {
    _initializeListeners();
    return _receiveMessageController.stream;
  }

  @override
  Stream<Map<String, dynamic>> userTyping() {
    return _socketService.userTypingStream;
  }

  @override
  Stream<bool> connectionStatus() {
    return _socketService.connectionStatusStream;
  }

  @override
  Stream<Map<String, dynamic>> userConnected() {
    return _socketService.userConnectedStream;
  }

  @override
  Stream<Map<String, dynamic>> userDisconnected() {
    return _socketService.userDisconnectedStream;
  }

  @override
  Stream<String> errors() {
    return _socketService.errorStream;
  }

  @override
  Stream<List<ChatMessage>> chatHistory() {
    _initializeListeners();
    return _chatHistoryController.stream;
  }

  @override
  Stream<List<OnlineUser>> onlineUsers() {
    _initializeListeners();
    return _onlineUsersController.stream;
  }

  @override
  Stream<bool> userOnlineStatus() {
    _initializeListeners();
    return _userOnlineStatusController.stream;
  }
}
