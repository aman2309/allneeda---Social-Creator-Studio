import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/token_storage.dart';
import '../../domain/entities/chat_conversation.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/online_user.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/connect_chat.dart';
import '../../domain/usecases/create_chat_conversation.dart';
import '../../domain/usecases/get_chat_history.dart';
import '../../domain/usecases/get_conversations.dart';
import '../../domain/usecases/manage_chat_conversation.dart';
import '../../domain/usecases/search_chat_users.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/send_typing_indicator.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider({
    required ChatRepository repository,
    required ConnectChat connectChat,
    required CreateChatConversation createChatConversation,
    required GetConversations getConversations,
    required SendMessage sendMessage,
    required GetChatHistory getChatHistory,
    required ManageChatConversation manageChatConversation,
    required SearchChatUsers searchChatUsers,
    required SendTypingIndicator sendTypingIndicator,
  }) : _repository = repository,
       _connectChat = connectChat,
       _createChatConversation = createChatConversation,
       _getConversations = getConversations,
       _sendMessage = sendMessage,
       _getChatHistory = getChatHistory,
       _manageChatConversation = manageChatConversation,
       _searchChatUsers = searchChatUsers,
       _sendTypingIndicator = sendTypingIndicator;

  final ChatRepository _repository;
  final ConnectChat _connectChat;
  final CreateChatConversation _createChatConversation;
  final GetConversations _getConversations;
  final SendMessage _sendMessage;
  final GetChatHistory _getChatHistory;
  final ManageChatConversation _manageChatConversation;
  final SearchChatUsers _searchChatUsers;
  final SendTypingIndicator _sendTypingIndicator;

  bool _isConnected = false;
  bool _isLoadingConversations = false;
  bool _isConnecting = false;
  bool _hasLoadedConversations = false;
  Failure? _error;
  int? _currentUserId;
  int _conversationRequestId = 0;
  final List<ChatConversation> _conversations = [];
  final Map<int, List<ChatMessage>> _messagesByConversationId = {};
  final Map<int, bool> _typingByConversationId = {};
  final Set<int> _loadingHistoryIds = {};
  final Set<int> _sendingConversationIds = {};
  final Set<int> _joinedConversationIds = {};
  bool _listenersReady = false;

  StreamSubscription<ChatMessage>? _messageSub;
  StreamSubscription<Map<String, dynamic>>? _conversationUpdatedSub;
  StreamSubscription<Map<String, dynamic>>? _typingSub;
  StreamSubscription<Map<String, dynamic>>? _messageDeletedSub;
  StreamSubscription<Map<String, dynamic>>? _conversationDeletedSub;
  StreamSubscription<bool>? _connectionSub;
  StreamSubscription<String>? _errorsSub;

  bool get isConnected => _isConnected;
  bool get isLoading => _isLoadingConversations;
  bool get isLoadingConversations => _isLoadingConversations;
  bool get isConnecting => _isConnecting;
  bool get hasLoadedConversations => _hasLoadedConversations;
  Failure? get error => _error;
  int? get currentUserId => _currentUserId;
  List<ChatConversation> get conversations => List.unmodifiable(_conversations);

  List<ChatMessage> getMessagesForConversation(int conversationId) =>
      List.unmodifiable(
        _messagesByConversationId[conversationId] ?? const <ChatMessage>[],
      );

  bool isConversationTyping(int conversationId) =>
      _typingByConversationId[conversationId] ?? false;

  bool isLoadingHistory(int conversationId) =>
      _loadingHistoryIds.contains(conversationId);

  bool isSending(int conversationId) =>
      _sendingConversationIds.contains(conversationId);

  Future<void> initialize({String? search}) async {
    await _loadCurrentUserId();
    await Future.wait([loadConversations(search: search), connect()]);
  }

  Future<void> _loadCurrentUserId() async {
    if (_currentUserId != null) return;
    _currentUserId = int.tryParse(await TokenStorage.getUserId() ?? '');
    if (_currentUserId != null) return;

    // Older app sessions may not have persisted the numeric user ID
    // separately, so fall back to the access-token payload.
    final token = await TokenStorage.getAccessToken();
    final parts = token?.split('.');
    if (parts == null || parts.length < 2) return;
    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      if (payload is Map) {
        _currentUserId = _asInt(
          payload['user_id'] ??
              payload['userId'] ??
              payload['id'] ??
              payload['sub'],
        );
      }
    } catch (_) {
      // The missing ID is surfaced by loadConversations with a user-safe error.
    }
  }

  Future<void> connect() async {
    if (_isConnecting || _isConnected) return;
    _setupStreamListeners();
    _isConnecting = true;
    _error = null;
    notifyListeners();

    final result = await _connectChat();
    result.fold(
      (failure) {
        _error = failure;
        _isConnecting = false;
      },
      (_) {
        _isConnected = _connectChat.isConnected;
        _isConnecting = false;
      },
    );
    notifyListeners();
  }

  void _setupStreamListeners() {
    if (_listenersReady) return;
    _listenersReady = true;

    _connectionSub = _repository.connectionStatus().listen((connected) {
      _isConnected = connected;
      _isConnecting = false;
      if (connected) {
        for (final id in _joinedConversationIds) {
          unawaited(_manageChatConversation.join(id));
        }
      }
      notifyListeners();
    });

    _messageSub = _repository.receiveMessage().listen((message) {
      _appendMessage(message);
      notifyListeners();
    });

    _conversationUpdatedSub = _repository.conversationUpdated().listen((data) {
      final conversationId = _asInt(
        data['Conversation_id'] ?? data['conversationId'],
      );
      if (conversationId == null) return;
      final index = _conversations.indexWhere(
        (item) => item.conversationId == conversationId,
      );
      if (index < 0) {
        unawaited(loadConversations());
        return;
      }
      final existing = _conversations[index];
      final last = data['lastMessage'];
      ChatMessage? lastMessage;
      if (last is Map) {
        final json = Map<String, dynamic>.from(last);
        lastMessage = ChatMessage(
          chatId: _asInt(json['Message_id']) ?? 0,
          conversationId: conversationId,
          userName: '',
          userId: _asInt(json['senderId']) ?? 0,
          textMessage: json['text']?.toString(),
          fileImage: json['mediaUrl']?.toString(),
          createdAt:
              DateTime.tryParse(json['sentAt']?.toString() ?? '') ??
              DateTime.now(),
          type: json['type']?.toString() ?? 'text',
        );
      }
      _conversations[index] = existing.copyWith(
        lastMessage: lastMessage,
        lastMessageTime: lastMessage?.createdAt,
        unreadCount: _asInt(data['unreadCount']) ?? existing.unreadCount,
      );
      _sortConversations();
      notifyListeners();
    });

    _typingSub = _repository.userTyping().listen((data) {
      final conversationId = _asInt(data['conversationId']);
      if (conversationId == null) return;
      _typingByConversationId[conversationId] =
          data['isTyping'] as bool? ?? false;
      notifyListeners();
    });

    _messageDeletedSub = _repository.messageDeleted().listen((data) {
      final conversationId = _asInt(data['Conversation_id']);
      final messageId = _asInt(data['Message_id']);
      if (conversationId == null || messageId == null) return;
      final messages = _messagesByConversationId[conversationId];
      final index = messages?.indexWhere((item) => item.chatId == messageId);
      if (messages != null && index != null && index >= 0) {
        messages[index] = messages[index].copyWith(isDeleted: true);
        notifyListeners();
      }
    });

    _conversationDeletedSub = _repository.conversationDeleted().listen((data) {
      final id = _asInt(data['Conversation_id']);
      if (id == null) return;
      _conversations.removeWhere((item) => item.conversationId == id);
      _messagesByConversationId.remove(id);
      notifyListeners();
    });

    _errorsSub = _repository.errors().listen((message) {
      _error = NetworkFailure(message: message);
      notifyListeners();
    });
  }

  Future<void> loadConversations({String? search}) async {
    final requestId = ++_conversationRequestId;
    await _loadCurrentUserId();
    final currentUserId = _currentUserId;
    if (currentUserId == null) {
      _error = const ValidationFailure(message: 'Missing current user ID');
      _isLoadingConversations = false;
      notifyListeners();
      return;
    }
    _isLoadingConversations = true;
    _error = null;
    notifyListeners();

    final result = await _getConversations(
      currentUserId: currentUserId,
      search: search?.trim().isEmpty == true ? null : search?.trim(),
    );
    if (requestId != _conversationRequestId) return;
    result.fold((failure) => _error = failure, (items) {
      _conversations
        ..clear()
        ..addAll(items);
      _sortConversations();
    });
    _hasLoadedConversations = true;
    _isLoadingConversations = false;
    notifyListeners();
  }

  Future<ChatConversation?> createOneToOne(int participantId) async {
    await _loadCurrentUserId();
    final currentUserId = _currentUserId;
    if (currentUserId == null) return null;
    _error = null;
    final result = await _createChatConversation.oneToOne(
      participantId: participantId,
      currentUserId: currentUserId,
    );
    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return null;
      },
      (conversation) {
        _upsertConversation(conversation);
        notifyListeners();
        return conversation;
      },
    );
  }

  Future<ChatConversation?> createGroup({
    required String groupName,
    required List<int> participantIds,
  }) async {
    await _loadCurrentUserId();
    final currentUserId = _currentUserId;
    if (currentUserId == null || participantIds.length < 2) return null;
    _error = null;
    final result = await _createChatConversation.group(
      groupName: groupName,
      participantIds: participantIds,
      currentUserId: currentUserId,
    );
    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return null;
      },
      (conversation) {
        _upsertConversation(conversation);
        notifyListeners();
        return conversation;
      },
    );
  }

  Future<List<OnlineUser>> searchUsers(String query) async {
    if (query.trim().isEmpty) return const [];
    final result = await _searchChatUsers(query: query.trim());
    return result.fold((failure) {
      _error = failure;
      notifyListeners();
      return const [];
    }, (users) => users);
  }

  Future<bool> openConversation(int conversationId) async {
    await _loadCurrentUserId();
    _joinedConversationIds.add(conversationId);
    if (!_isConnected) await connect();
    if (!_isConnected) {
      // REST history and sending fallback still work when the live channel is
      // temporarily unavailable. The room is joined after reconnection.
      return true;
    }
    final result = await _manageChatConversation.join(conversationId);
    return result.fold((failure) {
      _error = failure;
      notifyListeners();
      return false;
    }, (_) => true);
  }

  void closeConversation(int conversationId) {
    _joinedConversationIds.remove(conversationId);
    _typingByConversationId.remove(conversationId);
    _manageChatConversation.leave(conversationId);
  }

  void removeConversationLocally(int conversationId) {
    closeConversation(conversationId);
    _conversations.removeWhere(
      (conversation) => conversation.conversationId == conversationId,
    );
    _messagesByConversationId.remove(conversationId);
    notifyListeners();
  }

  Future<bool> loadChatHistory({
    required int conversationId,
    int page = 1,
    int limit = 30,
  }) async {
    if (_loadingHistoryIds.contains(conversationId)) return false;
    _loadingHistoryIds.add(conversationId);
    _error = null;
    notifyListeners();
    final result = await _getChatHistory(
      conversationId: conversationId,
      page: page,
      limit: limit,
    );
    final loaded = result.fold(
      (failure) {
        _error = failure;
        return false;
      },
      (messages) {
        final existing =
            _messagesByConversationId[conversationId] ?? <ChatMessage>[];
        _messagesByConversationId[conversationId] = _mergeMessages(
          messages,
          existing,
        );
        return true;
      },
    );
    _loadingHistoryIds.remove(conversationId);
    notifyListeners();
    return loaded;
  }

  Future<bool> sendMessage({
    required int conversationId,
    String type = 'text',
    String? text,
    String? mediaUrl,
    int? replyTo,
  }) async {
    final trimmedText = text?.trim();
    if ((trimmedText == null || trimmedText.isEmpty) &&
        (mediaUrl == null || mediaUrl.trim().isEmpty)) {
      return false;
    }
    if (_sendingConversationIds.contains(conversationId)) return false;
    _sendingConversationIds.add(conversationId);
    _error = null;
    notifyListeners();
    final result = await _sendMessage(
      conversationId: conversationId,
      type: type,
      text: trimmedText,
      mediaUrl: mediaUrl,
      replyTo: replyTo,
    );
    final sent = result.fold(
      (failure) {
        _error = failure;
        return false;
      },
      (restMessage) {
        if (restMessage != null) _appendMessage(restMessage);
        return true;
      },
    );
    _sendingConversationIds.remove(conversationId);
    notifyListeners();
    return sent;
  }

  Future<void> markRead(int conversationId) async {
    final index = _conversations.indexWhere(
      (item) => item.conversationId == conversationId,
    );
    if (index >= 0 && _conversations[index].unreadCount > 0) {
      _conversations[index] = _conversations[index].copyWith(unreadCount: 0);
      notifyListeners();
    }
    final result = await _manageChatConversation.markRead(conversationId);
    result.fold((failure) => _error = failure, (_) {});
    notifyListeners();
  }

  Future<bool> setConversationMuted(int conversationId, bool muted) async {
    final result = await _manageChatConversation.setMuted(
      conversationId,
      muted,
    );
    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        final index = _conversations.indexWhere(
          (item) => item.conversationId == conversationId,
        );
        if (index >= 0) {
          _conversations[index] = _conversations[index].copyWith(muted: muted);
        }
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> setConversationPinned(int conversationId, bool pinned) async {
    final result = await _manageChatConversation.setPinned(
      conversationId,
      pinned,
    );
    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        final index = _conversations.indexWhere(
          (item) => item.conversationId == conversationId,
        );
        if (index >= 0) {
          _conversations[index] = _conversations[index].copyWith(
            isPinned: pinned,
          );
          _sortConversations();
        }
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> reportConversation(
    int conversationId, {
    required String reason,
    String? description,
  }) async {
    final result = await _manageChatConversation.report(
      conversationId: conversationId,
      reason: reason,
      description: description,
    );
    return result.fold((failure) {
      _error = failure;
      notifyListeners();
      return false;
    }, (_) => true);
  }

  Future<void> sendTypingIndicator({
    required int conversationId,
    required bool isTyping,
  }) async {
    await _sendTypingIndicator(
      conversationId: conversationId,
      isTyping: isTyping,
    );
  }

  void _appendMessage(ChatMessage message) {
    final messages = _messagesByConversationId.putIfAbsent(
      message.conversationId,
      () => <ChatMessage>[],
    );
    if (message.chatId > 0 &&
        messages.any((item) => item.chatId == message.chatId)) {
      return;
    }
    messages.add(message);
    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final conversationIndex = _conversations.indexWhere(
      (item) => item.conversationId == message.conversationId,
    );
    if (conversationIndex >= 0) {
      final conversation = _conversations[conversationIndex];
      _conversations[conversationIndex] = conversation.copyWith(
        lastMessage: message,
        lastMessageTime: message.createdAt,
        unreadCount:
            message.userId == _currentUserId ||
                _joinedConversationIds.contains(message.conversationId)
            ? conversation.unreadCount
            : conversation.unreadCount + 1,
      );
      _sortConversations();
      if (_joinedConversationIds.contains(message.conversationId) &&
          message.userId != _currentUserId) {
        unawaited(markRead(message.conversationId));
      }
    }
  }

  List<ChatMessage> _mergeMessages(
    List<ChatMessage> older,
    List<ChatMessage> existing,
  ) {
    final byId = <int, ChatMessage>{};
    final withoutId = <ChatMessage>[];
    for (final message in [...older, ...existing]) {
      if (message.chatId > 0) {
        byId[message.chatId] = message;
      } else {
        withoutId.add(message);
      }
    }
    return [...byId.values, ...withoutId]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  void _upsertConversation(ChatConversation conversation) {
    final index = _conversations.indexWhere(
      (item) => item.conversationId == conversation.conversationId,
    );
    if (index < 0) {
      _conversations.add(conversation);
    } else {
      _conversations[index] = conversation;
    }
    _sortConversations();
  }

  void _sortConversations() {
    _conversations.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      final aTime = a.lastMessageTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.lastMessageTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
  }

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    _conversationUpdatedSub?.cancel();
    _typingSub?.cancel();
    _messageDeletedSub?.cancel();
    _conversationDeletedSub?.cancel();
    _connectionSub?.cancel();
    _errorsSub?.cancel();
    unawaited(_connectChat.disconnect());
    super.dispose();
  }
}
