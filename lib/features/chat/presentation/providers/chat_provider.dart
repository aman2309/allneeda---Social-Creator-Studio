import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/chat_conversation.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/online_user.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/check_user_online.dart';
import '../../domain/usecases/get_chat_history.dart';
import '../../domain/usecases/get_online_users.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/send_typing_indicator.dart';

/// Provider for chat functionality
class ChatProvider extends ChangeNotifier {
  ChatProvider({
    required ChatRepository repository,
    required SendMessage sendMessage,
    required GetChatHistory getChatHistory,
    required GetOnlineUsers getOnlineUsers,
    required CheckUserOnline checkUserOnline,
    required SendTypingIndicator sendTypingIndicator,
  }) : _repository = repository,
       _sendMessage = sendMessage,
       _getChatHistory = getChatHistory,
       _getOnlineUsers = getOnlineUsers,
       _checkUserOnline = checkUserOnline,
       _sendTypingIndicator = sendTypingIndicator;

  final ChatRepository _repository;
  final SendMessage _sendMessage;
  final GetChatHistory _getChatHistory;
  final GetOnlineUsers _getOnlineUsers;
  final CheckUserOnline _checkUserOnline;
  final SendTypingIndicator _sendTypingIndicator;

  // State
  bool _isConnected = false;
  bool _isLoading = false;
  bool _isConnecting = false;
  Failure? _error;
  List<ChatConversation> _conversations = [];
  Map<int, List<ChatMessage>> _messagesByUserId = {};
  List<OnlineUser> _onlineUsers = [];
  Map<int, bool> _typingUsers = {};
  Map<int, bool> _userOnlineStatus = {};

  // Stream subscriptions
  StreamSubscription<ChatMessage>? _receiveMessageSub;
  StreamSubscription<Map<String, dynamic>>? _userTypingSub;
  StreamSubscription<bool>? _connectionStatusSub;
  StreamSubscription<Map<String, dynamic>>? _userConnectedSub;
  StreamSubscription<Map<String, dynamic>>? _userDisconnectedSub;
  StreamSubscription<String>? _errorsSub;

  // Getters
  bool get isConnected => _isConnected;
  bool get isLoading => _isLoading;
  bool get isConnecting => _isConnecting;
  Failure? get error => _error;
  List<ChatConversation> get conversations => _conversations;
  List<OnlineUser> get onlineUsers => _onlineUsers;
  Map<int, bool> get typingUsers => _typingUsers;
  Map<int, bool> get userOnlineStatus => _userOnlineStatus;

  List<ChatMessage> getMessagesForUser(int userId) {
    return _messagesByUserId[userId] ?? [];
  }

  bool isUserTyping(int userId) {
    return _typingUsers[userId] ?? false;
  }

  bool isUserOnline(int userId) {
    return _userOnlineStatus[userId] ?? false;
  }

  /// Connect to chat server
  Future<void> connect() async {
    if (_isConnecting || _isConnected) {
      return;
    }

    _isConnecting = true;
    _error = null;
    notifyListeners();

    final result = await _repository.connect();

    result.fold(
      (failure) {
        _error = failure;
        _isConnecting = false;
        notifyListeners();
      },
      (_) {
        _setupStreamListeners();
      },
    );
  }

  /// Setup stream listeners
  void _setupStreamListeners() {
    // Connection status
    _connectionStatusSub = _repository.connectionStatus().listen((isConnected) {
      _isConnected = isConnected;
      _isConnecting = false;
      notifyListeners();
    });

    // Receive messages
    _receiveMessageSub = _repository.receiveMessage().listen((message) {
      int otherUserId = message.userId;
      final receiverId = message.receiverId;
      if (receiverId != null &&
          (_messagesByUserId.containsKey(receiverId) ||
              _conversations.any((c) => c.otherUserId == receiverId))) {
        otherUserId = receiverId;
      }

      _messagesByUserId[otherUserId] ??= [];
      _messagesByUserId[otherUserId]!.add(message);

      // Update conversation
      _updateConversationWithMessage(
        message,
        otherUserId: otherUserId,
        incrementUnread: true,
      );
      notifyListeners();
    });

    // User typing
    _userTypingSub = _repository.userTyping().listen((data) {
      final userId = data['userId'] as int?;
      final isTyping = data['isTyping'] as bool? ?? false;
      if (userId != null) {
        _typingUsers[userId] = isTyping;
        notifyListeners();
      }
    });

    // User connected
    _userConnectedSub = _repository.userConnected().listen((data) {
      final userId = data['userId'] as int?;
      if (userId != null) {
        _userOnlineStatus[userId] = true;
        notifyListeners();
      }
    });

    // User disconnected
    _userDisconnectedSub = _repository.userDisconnected().listen((data) {
      final userId = data['userId'] as int?;
      if (userId != null) {
        _userOnlineStatus[userId] = false;
        notifyListeners();
      }
    });

    // Errors
    _errorsSub = _repository.errors().listen((error) {
      _error = NetworkFailure(message: error);
      notifyListeners();
    });
  }

  void _updateConversationWithMessage(
    ChatMessage message, {
    required int otherUserId,
    required bool incrementUnread,
  }) {
    final existingIndex = _conversations.indexWhere(
      (c) => c.otherUserId == otherUserId,
    );

    if (existingIndex >= 0) {
      final existing = _conversations[existingIndex];
      _conversations[existingIndex] = ChatConversation(
        otherUserId: existing.otherUserId,
        otherUserName: existing.otherUserName,
        otherUserAvatar: existing.otherUserAvatar,
        lastMessage: message,
        lastMessageTime: message.createdAt,
        unreadCount: incrementUnread
            ? existing.unreadCount + 1
            : existing.unreadCount,
        isOnline: existing.isOnline,
        isLocked: existing.isLocked,
        isArchived: existing.isArchived,
        isGroup: existing.isGroup,
        muted: existing.muted,
      );
    } else {
      // Create new conversation
      _conversations.add(
        ChatConversation(
          otherUserId: otherUserId,
          otherUserName: message.userName,
          lastMessage: message,
          lastMessageTime: message.createdAt,
          unreadCount: incrementUnread ? 1 : 0,
        ),
      );
    }
  }

  /// Disconnect from chat server
  Future<void> disconnect() async {
    await _receiveMessageSub?.cancel();
    await _userTypingSub?.cancel();
    await _connectionStatusSub?.cancel();
    await _userConnectedSub?.cancel();
    await _userDisconnectedSub?.cancel();
    await _errorsSub?.cancel();

    await _repository.disconnect();
    _isConnected = false;
    _isConnecting = false;
    notifyListeners();
  }

  /// Send a message
  Future<void> sendMessage({
    required int receiverId,
    String? message,
    String? fileImage,
    String? emozi,
  }) async {
    _error = null;
    notifyListeners();

    final result = await _sendMessage(
      receiverId: receiverId,
      message: message,
      fileImage: fileImage,
      emozi: emozi,
    );

    result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
      },
      (_) {
        final optimisticMessage = ChatMessage(
          chatId: DateTime.now().millisecondsSinceEpoch,
          userName: 'You',
          userId: 0,
          textMessage: message,
          fileImage: fileImage,
          emozi: emozi,
          receiverId: receiverId,
          createdAt: DateTime.now(),
        );
        _messagesByUserId[receiverId] ??= [];
        _messagesByUserId[receiverId]!.add(optimisticMessage);
        _updateConversationWithMessage(
          optimisticMessage,
          otherUserId: receiverId,
          incrementUnread: false,
        );
        notifyListeners();
      },
    );
  }

  /// Load chat history for a user
  Future<void> loadChatHistory({
    required int otherUserId,
    int page = 1,
    int limit = 50,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getChatHistory(
      otherUserId: otherUserId,
      page: page,
      limit: limit,
    );

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
        notifyListeners();
      },
      (messages) {
        _messagesByUserId[otherUserId] = messages;
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Get online users
  Future<void> loadOnlineUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getOnlineUsers();

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
        notifyListeners();
      },
      (users) {
        _onlineUsers = users;
        // Update online status map
        for (final user in users) {
          _userOnlineStatus[user.userId] = true;
        }
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Check if a user is online
  Future<void> checkUserOnlineStatus(int userId) async {
    final result = await _checkUserOnline(userId);

    result.fold(
      (failure) {
        // Silently fail for online status checks
      },
      (isOnline) {
        _userOnlineStatus[userId] = isOnline;
        notifyListeners();
      },
    );
  }

  /// Send typing indicator
  Future<void> sendTypingIndicator({
    required int receiverId,
    required bool isTyping,
  }) async {
    await _sendTypingIndicator(receiverId: receiverId, isTyping: isTyping);
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
