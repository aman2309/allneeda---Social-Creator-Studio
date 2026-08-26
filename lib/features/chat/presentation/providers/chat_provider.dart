import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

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
import '../../domain/usecases/search_chat_messages.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/send_typing_indicator.dart';
import '../../data/models/chat_message_model.dart';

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
    required SearchChatMessages searchChatMessages,
    required SendTypingIndicator sendTypingIndicator,
    int? initialCurrentUserId,
  }) : _repository = repository,
       _connectChat = connectChat,
       _createChatConversation = createChatConversation,
       _getConversations = getConversations,
       _sendMessage = sendMessage,
       _getChatHistory = getChatHistory,
       _manageChatConversation = manageChatConversation,
       _searchChatUsers = searchChatUsers,
       _searchChatMessages = searchChatMessages,
       _sendTypingIndicator = sendTypingIndicator,
       _currentUserId = initialCurrentUserId {
    print('[CHAT_PROVIDER] Constructor called');
  }

  final ChatRepository _repository;
  final ConnectChat _connectChat;
  final CreateChatConversation _createChatConversation;
  final GetConversations _getConversations;
  final SendMessage _sendMessage;
  final GetChatHistory _getChatHistory;
  final ManageChatConversation _manageChatConversation;
  final SearchChatUsers _searchChatUsers;
  final SearchChatMessages _searchChatMessages;
  final SendTypingIndicator _sendTypingIndicator;

  bool _isConnected = false;
  bool _isLoadingConversations = false;
  bool _isLoadingMoreConversations = false;
  bool _isConnecting = false;
  bool _hasLoadedConversations = false;
  Failure? _error;
  int? _currentUserId;
  int _conversationRequestId = 0;
  int _conversationPage = 1;
  bool _hasMoreConversations = true;
  String? _conversationSearch;
  bool _showingArchived = false;
  static const int _conversationPageSize = 20;
  static const int _historyPageSize = 30;
  final List<ChatConversation> _conversations = [];
  final Map<int, List<ChatMessage>> _messagesByConversationId = {};
  final Map<int, int> _historyPageByConversationId = {};
  final Map<int, bool> _hasOlderHistoryByConversationId = {};
  final Map<int, bool> _typingByConversationId = {};
  final Map<int, List<ChatMessage>> _searchResultsByConversationId = {};
  final Map<int, String> _searchQueryByConversationId = {};
  final Map<int, int> _searchPageByConversationId = {};
  final Map<int, bool> _hasMoreSearchResultsByConversationId = {};
  final Set<int> _searchingConversationIds = {};
  final Map<int, String> _messageReactions = {};
  final Random _random = Random.secure();
  final Set<int> _loadingHistoryIds = {};
  final Set<int> _loadingOlderHistoryIds = {};
  final Set<int> _sendingConversationIds = {};
  final Set<int> _joinedConversationIds = {};
  bool _listenersReady = false;
  bool _pendingNotify = false;
  bool _disposed = false;

  StreamSubscription<ChatMessage>? _messageSub;
  StreamSubscription<Map<String, dynamic>>? _conversationUpdatedSub;
  StreamSubscription<Map<String, dynamic>>? _typingSub;
  StreamSubscription<Map<String, dynamic>>? _messageDeletedSub;
  StreamSubscription<Map<String, dynamic>>? _messageDeliveredSub;
  StreamSubscription<Map<String, dynamic>>? _messageReactionSub;
  StreamSubscription<Map<String, dynamic>>? _readAckSub;
  StreamSubscription<Map<String, dynamic>>? _conversationDeletedSub;
  StreamSubscription<Map<String, dynamic>>? _roleChangedSub;
  StreamSubscription<Map<String, dynamic>>? _metadataUpdatedSub;
  StreamSubscription<bool>? _connectionSub;
  StreamSubscription<String>? _errorsSub;

  bool get isConnected => _isConnected;
  bool get isLoading => _isLoadingConversations;
  bool get isLoadingConversations => _isLoadingConversations;
  bool get isLoadingMoreConversations => _isLoadingMoreConversations;
  bool get hasMoreConversations => _hasMoreConversations;
  bool get showingArchived => _showingArchived;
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

  bool isLoadingOlderHistory(int conversationId) =>
      _loadingOlderHistoryIds.contains(conversationId);

  bool hasOlderHistory(int conversationId) =>
      _hasOlderHistoryByConversationId[conversationId] ?? true;

  bool isSending(int conversationId) =>
      _sendingConversationIds.contains(conversationId);

  bool isSearchingMessages(int conversationId) =>
      _searchingConversationIds.contains(conversationId);

  String messageSearchQuery(int conversationId) =>
      _searchQueryByConversationId[conversationId] ?? '';

  List<ChatMessage> messageSearchResults(int conversationId) =>
      List.unmodifiable(
        _searchResultsByConversationId[conversationId] ?? const <ChatMessage>[],
      );

  String? reactionForMessage(int messageId) => _messageReactions[messageId];

  Future<void> initialize({String? search}) async {
    if (kDebugMode) {
      debugPrint('[CHAT_PROVIDER] initialize() called');
    }
    await _loadCurrentUserId();
    if (kDebugMode) {
      debugPrint('[CHAT_PROVIDER] currentUserId: $_currentUserId');
    }
    await Future.wait([loadConversations(search: search), connect()]);
  }

  Future<void> _loadCurrentUserId() async {
    if (_currentUserId != null) return;
    final storedId = await TokenStorage.getUserId();
    _currentUserId = int.tryParse(storedId ?? '');
    if (_currentUserId != null) return;

    // Older app sessions may not have persisted the numeric user ID
    // separately, so fall back to the access-token payload.
    final token = await TokenStorage.getAccessToken();
    if (token == null) {
      if (kDebugMode) {
        debugPrint('[CHAT_PROVIDER] No access token found during ID load');
      }
      return;
    }
    final parts = token.split('.');
    if (parts.length < 2) return;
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
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[CHAT_PROVIDER] Error parsing JWT: $e');
      }
    }
  }

  Future<void> connect() async {
    if (kDebugMode) {
      debugPrint(
        '[CHAT_PROVIDER] connect() requested. State: isConnecting=$_isConnecting, isConnected=$_isConnected',
      );
    }
    if (_isConnecting || _isConnected) return;
    _setupStreamListeners();
    _isConnecting = true;
    _error = null;
    notifyListeners();

    if (kDebugMode) {
      debugPrint('[CHAT_PROVIDER] Calling _connectChat() use case');
    }
    final result = await _connectChat();
    result.fold(
      (failure) {
        print('[CHAT_PROVIDER] Connection use case FAILED: ${failure.message}');
        _error = failure;
        _isConnecting = false;
      },
      (_) {
        print('[CHAT_PROVIDER] Connection use case SUCCESS');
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
      if (kDebugMode) {
        debugPrint('[CHAT_PROVIDER] Socket connection status: $connected');
      }
      _isConnected = connected;
      _isConnecting = false;
      if (connected) {
        if (kDebugMode) {
          debugPrint(
            '[CHAT_PROVIDER] Re-joining ${_joinedConversationIds.length} active rooms',
          );
        }
        for (final id in _joinedConversationIds) {
          unawaited(_manageChatConversation.join(id));
        }
      }
      _scheduleNotify();
    });

    _messageSub = _repository.receiveMessage().listen((message) {
      if (kDebugMode) {
        debugPrint(
          '[CHAT_PROVIDER] Received message: ${message.chatId} for conv: ${message.conversationId}',
        );
      }
      _appendMessage(message);
      _scheduleNotify();
    });

    _conversationUpdatedSub = _repository.conversationUpdated().listen((data) {
      final conversationId = _asInt(
        data['Conversation_id'] ?? data['conversationId'],
      );
      if (conversationId == null) return;
      final index = _conversations.indexWhere(
        (item) => item.conversationId == conversationId,
      );
      final last = data['lastMessage'];
      ChatMessage? lastMessage;
      if (last is Map) {
        final parsed = ChatMessageModel.fromJson(
          Map<String, dynamic>.from(last),
        );
        lastMessage = parsed.conversationId == 0
            ? parsed.copyWith(conversationId: conversationId)
            : parsed;
      }
      if (index < 0) {
        unawaited(loadConversations());
        return;
      }
      final existing = _conversations[index];
      _conversations[index] = existing.copyWith(
        lastMessage: lastMessage,
        lastMessageTime: lastMessage?.createdAt,
        unreadCount: _asInt(data['unreadCount']) ?? existing.unreadCount,
      );
      _sortConversations();
      _scheduleNotify();
    });

    _typingSub = _repository.userTyping().listen((data) {
      final conversationId = _asInt(data['conversationId']);
      if (conversationId == null) return;
      _typingByConversationId[conversationId] =
          data['isTyping'] as bool? ?? false;
      _scheduleNotify();
    });

    _messageDeletedSub = _repository.messageDeleted().listen((data) {
      final conversationId = _asInt(data['Conversation_id']);
      final messageId = _asInt(data['Message_id']);
      if (conversationId == null || messageId == null) return;
      final messages = _messagesByConversationId[conversationId];
      final index = messages?.indexWhere((item) => item.chatId == messageId);
      if (messages != null && index != null && index >= 0) {
        messages[index] = messages[index].copyWith(isDeleted: true);
        _scheduleNotify();
      }
    });

    _messageDeliveredSub = _repository.messageDelivered().listen((data) {
      final conversationId = _asInt(
        data['Conversation_id'] ?? data['conversationId'],
      );
      final messageId = _asInt(data['Message_id'] ?? data['messageId']);
      final userIds =
          (data['userIds'] as List?)
              ?.map(_asInt)
              .whereType<int>()
              .toList(growable: false) ??
          const <int>[];
      final at = DateTime.tryParse(data['at']?.toString() ?? '');

      if (messageId != null) {
        final targetConvId =
            conversationId ?? _findConversationIdForMessage(messageId);
        if (targetConvId != null) {
          _updateMessageStatus(
            targetConvId,
            messageId,
            deliveredAt: at,
            deliveredUserIds: userIds,
          );
        }
      } else if (conversationId != null) {
        final messages = _messagesByConversationId[conversationId];
        if (messages != null) {
          for (var i = 0; i < messages.length; i++) {
            final m = messages[i];
            if (m.userId == _currentUserId) {
              messages[i] = m.copyWith(
                deliveredAt: at,
                deliveredUserIds: {...m.deliveredUserIds, ...userIds}.toList(),
              );
            }
          }
          _scheduleNotify();
        }
      }
    });

    _messageReactionSub = _repository.messageReaction().listen((data) {
      final messageId = _asInt(data['Message_id'] ?? data['messageId']);
      if (messageId == null) return;
      final action = data['action']?.toString();
      final emoji = data['emoji']?.toString();
      if (action == 'remove' || emoji == null || emoji.isEmpty) {
        _messageReactions.remove(messageId);
      } else {
        _messageReactions[messageId] = emoji;
      }
      _scheduleNotify();
    });

    _readAckSub = _repository.readAcknowledged().listen((data) {
      final conversationId = _asInt(
        data['Conversation_id'] ?? data['conversationId'],
      );
      final messageId = _asInt(data['Message_id'] ?? data['messageId']);
      final userId = _asInt(data['userId'] ?? data['User_id']);
      final at = DateTime.tryParse(data['at']?.toString() ?? '');

      final ids =
          (data['messageIds'] as List?)?.map(_asInt).whereType<int>().toSet() ??
          (messageId != null ? {messageId} : const <int>{});

      if (conversationId != null) {
        final messages = _messagesByConversationId[conversationId];
        if (messages != null) {
          for (var i = 0; i < messages.length; i++) {
            if (ids.isEmpty || ids.contains(messages[i].chatId)) {
              final m = messages[i];
              final currentReadIds = m.readUserIds;
              messages[i] = m.copyWith(
                readAt: at,
                readUserIds: userId != null && !currentReadIds.contains(userId)
                    ? [...currentReadIds, userId]
                    : currentReadIds,
              );
            }
          }
          _scheduleNotify();
        }
      } else if (messageId != null) {
        final targetConvId = _findConversationIdForMessage(messageId);
        if (targetConvId != null) {
          _updateMessageStatus(
            targetConvId,
            messageId,
            readAt: at,
            readUserIds: userId != null ? [userId] : null,
          );
        }
      }
    });

    _conversationDeletedSub = _repository.conversationDeleted().listen((data) {
      final id = _asInt(data['Conversation_id']);
      if (id == null) return;
      _conversations.removeWhere((item) => item.conversationId == id);
      _messagesByConversationId.remove(id);
      _historyPageByConversationId.remove(id);
      _hasOlderHistoryByConversationId.remove(id);
      _scheduleNotify();
    });

    _roleChangedSub = _repository.memberRoleChanged().listen((data) {
      final conversationId = _asInt(
        data['Conversation_id'] ?? data['conversationId'],
      );
      final userId = _asInt(data['userId']);
      final role = data['role']?.toString().toLowerCase();
      if (conversationId == null || userId == null || role == null) return;

      final index = _conversations.indexWhere(
        (item) => item.conversationId == conversationId,
      );
      if (index < 0) return;

      final existing = _conversations[index];
      final isAdmin = role == 'admin' || role == 'owner';
      final isOwner = role == 'owner';

      final updatedParticipants = existing.participants.map((p) {
        if (p.userId == userId) {
          return ChatParticipant(
            userId: p.userId,
            name: p.name,
            avatar: p.avatar,
            isAdmin: isAdmin,
            isOwner: isOwner,
          );
        }
        return p;
      }).toList();

      _conversations[index] = existing.copyWith(
        participants: updatedParticipants,
        isAdmin: userId == _currentUserId ? isAdmin : existing.isAdmin,
        isOwner: userId == _currentUserId ? isOwner : existing.isOwner,
      );
      _scheduleNotify();
    });

    _metadataUpdatedSub = _repository.groupMetadataUpdated().listen((data) {
      final conversationId = _asInt(
        data['Conversation_id'] ?? data['conversationId'],
      );
      if (conversationId == null) return;

      final index = _conversations.indexWhere(
        (item) => item.conversationId == conversationId,
      );
      if (index < 0) return;

      final existing = _conversations[index];
      _conversations[index] = existing.copyWith(
        otherUserName: data['groupName']?.toString() ?? data['name'],
        otherUserAvatar: data['groupImage']?.toString() ?? data['avatarUrl'],
        groupDescription:
            data['groupDescription']?.toString() ?? data['description'],
      );
      _scheduleNotify();
    });

    _errorsSub = _repository.errors().listen((message) {
      _error = NetworkFailure(message: message);
      _scheduleNotify();
    });
  }

  Future<void> loadConversations({
    String? search,
    bool archived = false,
  }) async {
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
    _isLoadingMoreConversations = false;
    _conversationPage = 1;
    _hasMoreConversations = true;
    _conversationSearch = search?.trim().isEmpty == true
        ? null
        : search?.trim();
    _showingArchived = archived;
    _error = null;
    notifyListeners();

    final result = await _getConversations(
      currentUserId: currentUserId,
      page: 1,
      limit: _conversationPageSize,
      search: _conversationSearch,
      archived: archived,
    );
    if (requestId != _conversationRequestId) return;
    result.fold((failure) => _error = failure, (items) {
      _conversations
        ..clear()
        ..addAll(items);
      _hasMoreConversations = items.length >= _conversationPageSize;
      _sortConversations();
    });
    _hasLoadedConversations = true;
    _isLoadingConversations = false;
    notifyListeners();
  }

  Future<bool> loadMoreConversations() async {
    if (_isLoadingConversations ||
        _isLoadingMoreConversations ||
        !_hasMoreConversations) {
      return false;
    }
    await _loadCurrentUserId();
    final currentUserId = _currentUserId;
    if (currentUserId == null) return false;
    final requestId = _conversationRequestId;
    final nextPage = _conversationPage + 1;
    _isLoadingMoreConversations = true;
    notifyListeners();
    final result = await _getConversations(
      currentUserId: currentUserId,
      page: nextPage,
      limit: _conversationPageSize,
      search: _conversationSearch,
      archived: _showingArchived,
    );
    if (requestId != _conversationRequestId) {
      _isLoadingMoreConversations = false;
      notifyListeners();
      return false;
    }
    final loaded = result.fold(
      (failure) {
        _error = failure;
        return false;
      },
      (items) {
        for (final conversation in items) {
          _upsertConversation(conversation);
        }
        _conversationPage = nextPage;
        _hasMoreConversations = items.length >= _conversationPageSize;
        return true;
      },
    );
    _isLoadingMoreConversations = false;
    notifyListeners();
    return loaded;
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

  Future<ChatConversation?> addGroupMembers({
    required int conversationId,
    required String groupName,
    required List<int> participantIds,
  }) async {
    await _loadCurrentUserId();
    final currentUserId = _currentUserId;
    if (currentUserId == null || participantIds.isEmpty) return null;
    _error = null;
    final result = await _createChatConversation.addGroupMembers(
      conversationId: conversationId,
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
        final existing = _conversations
            .where((item) => item.conversationId == conversationId)
            .firstOrNull;
        final responseName = conversation.otherUserName.trim();
        final normalized = ChatConversation(
          conversationId: conversationId,
          otherUserId: conversation.otherUserId > 0
              ? conversation.otherUserId
              : existing?.otherUserId ?? 0,
          otherUserName:
              responseName.isNotEmpty && responseName != 'Unknown user'
              ? responseName
              : existing?.otherUserName ?? groupName,
          otherUserAvatar:
              conversation.otherUserAvatar ?? existing?.otherUserAvatar,
          lastMessage: conversation.lastMessage ?? existing?.lastMessage,
          lastMessageTime:
              conversation.lastMessageTime ?? existing?.lastMessageTime,
          unreadCount: conversation.unreadCount,
          isOnline: conversation.isOnline,
          isLocked: conversation.isLocked,
          isArchived: conversation.isArchived,
          isGroup: true,
          muted: conversation.muted,
          isPinned: conversation.isPinned,
          isOwner: conversation.isOwner,
          isAdmin: conversation.isAdmin,
          participants: conversation.participants.isNotEmpty
              ? conversation.participants
              : existing?.participants ?? const [],
        );
        _upsertConversation(normalized);
        notifyListeners();
        return normalized;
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

  Future<bool> leaveGroup(int conversationId) async {
    final result = await _manageChatConversation.leaveGroup(conversationId);
    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        removeConversationLocally(conversationId);
        return true;
      },
    );
  }

  void removeConversationLocally(int conversationId) {
    closeConversation(conversationId);
    _conversations.removeWhere(
      (conversation) => conversation.conversationId == conversationId,
    );
    _messagesByConversationId.remove(conversationId);
    _historyPageByConversationId.remove(conversationId);
    _hasOlderHistoryByConversationId.remove(conversationId);
    notifyListeners();
  }

  void updateConversationLocally(
    int conversationId, {
    String? name,
    String? description,
    String? avatar,
  }) {
    final index = _conversations.indexWhere(
      (conversation) => conversation.conversationId == conversationId,
    );
    if (index < 0) return;
    _conversations[index] = _conversations[index].copyWith(
      otherUserName: name,
      groupDescription: description,
      otherUserAvatar: avatar,
    );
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
        _historyPageByConversationId[conversationId] = page;
        _hasOlderHistoryByConversationId[conversationId] =
            messages.length >= limit;
        return true;
      },
    );
    _loadingHistoryIds.remove(conversationId);
    notifyListeners();
    return loaded;
  }

  Future<bool> loadOlderChatHistory(int conversationId) async {
    if (_loadingHistoryIds.contains(conversationId) ||
        _loadingOlderHistoryIds.contains(conversationId) ||
        !hasOlderHistory(conversationId)) {
      return false;
    }
    final nextPage = (_historyPageByConversationId[conversationId] ?? 1) + 1;
    _loadingOlderHistoryIds.add(conversationId);
    notifyListeners();
    final result = await _getChatHistory(
      conversationId: conversationId,
      page: nextPage,
      limit: _historyPageSize,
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
        _historyPageByConversationId[conversationId] = nextPage;
        _hasOlderHistoryByConversationId[conversationId] =
            messages.length >= _historyPageSize;
        return true;
      },
    );
    _loadingOlderHistoryIds.remove(conversationId);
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
    final clientRequestId = _newClientRequestId();
    final optimistic = ChatMessage(
      chatId: -DateTime.now().microsecondsSinceEpoch,
      conversationId: conversationId,
      userName: '',
      userId: _currentUserId ?? 0,
      textMessage: trimmedText,
      fileImage: mediaUrl,
      createdAt: DateTime.now(),
      type: type,
      replyTo: replyTo,
      clientRequestId: clientRequestId,
    );
    _appendMessage(optimistic);
    notifyListeners();
    final result = await _sendMessage(
      conversationId: conversationId,
      type: type,
      text: trimmedText,
      mediaUrl: mediaUrl,
      replyTo: replyTo,
      clientRequestId: clientRequestId,
    );
    final sent = result.fold(
      (failure) {
        _messagesByConversationId[conversationId]?.removeWhere(
          (item) => item.clientRequestId == clientRequestId,
        );
        _error = failure;
        return false;
      },
      (restMessage) {
        if (restMessage != null) {
          _appendMessage(
            restMessage.userId == 0
                ? restMessage.copyWith(userId: _currentUserId ?? 0)
                : restMessage,
          );
        }
        return true;
      },
    );
    _sendingConversationIds.remove(conversationId);
    notifyListeners();
    return sent;
  }

  Future<bool> searchMessages(
    int conversationId,
    String query, {
    int page = 1,
  }) async {
    final trimmed = query.trim();
    _searchQueryByConversationId[conversationId] = trimmed;
    if (trimmed.isEmpty) {
      _searchResultsByConversationId.remove(conversationId);
      _searchPageByConversationId.remove(conversationId);
      _hasMoreSearchResultsByConversationId.remove(conversationId);
      _searchingConversationIds.remove(conversationId);
      notifyListeners();
      return true;
    }
    _searchingConversationIds.add(conversationId);
    notifyListeners();
    final result = await _searchChatMessages(
      conversationId: conversationId,
      query: trimmed,
      page: page,
      limit: _historyPageSize,
    );
    final success = result.fold(
      (failure) {
        _error = failure;
        return false;
      },
      (messages) {
        if (_searchQueryByConversationId[conversationId] == trimmed) {
          _searchResultsByConversationId[conversationId] = messages;
          _searchPageByConversationId[conversationId] = page;
          _hasMoreSearchResultsByConversationId[conversationId] =
              messages.length >= _historyPageSize;
        }
        return true;
      },
    );
    _searchingConversationIds.remove(conversationId);
    notifyListeners();
    return success;
  }

  Future<bool> loadMoreMessageSearch(int conversationId) async {
    final query = messageSearchQuery(conversationId);
    if (query.isEmpty ||
        isSearchingMessages(conversationId) ||
        _hasMoreSearchResultsByConversationId[conversationId] == false) {
      return false;
    }
    final nextPage = (_searchPageByConversationId[conversationId] ?? 1) + 1;
    _searchingConversationIds.add(conversationId);
    notifyListeners();
    final result = await _searchChatMessages(
      conversationId: conversationId,
      query: query,
      page: nextPage,
      limit: _historyPageSize,
    );
    final loaded = result.fold(
      (failure) {
        _error = failure;
        return false;
      },
      (messages) {
        final existing =
            _searchResultsByConversationId[conversationId] ?? <ChatMessage>[];
        _searchResultsByConversationId[conversationId] = _mergeMessages(
          existing,
          messages,
        );
        _searchPageByConversationId[conversationId] = nextPage;
        _hasMoreSearchResultsByConversationId[conversationId] =
            messages.length >= _historyPageSize;
        return true;
      },
    );
    _searchingConversationIds.remove(conversationId);
    notifyListeners();
    return loaded;
  }

  void includeSearchResultInHistory(ChatMessage message) {
    _appendMessage(message);
    notifyListeners();
  }

  Future<bool> deleteMessageForMe(int conversationId, int messageId) async {
    final messages = _messagesByConversationId[conversationId];
    if (messages == null) return false;
    final index = messages.indexWhere((item) => item.chatId == messageId);
    if (index < 0) return false;
    final removed = messages.removeAt(index);
    _messageReactions.remove(messageId);
    notifyListeners();
    final result = await _manageChatConversation.deleteMessage(
      messageId,
      scope: 'self',
    );
    return result.fold((failure) {
      messages.insert(index.clamp(0, messages.length), removed);
      _error = failure;
      notifyListeners();
      return false;
    }, (_) => true);
  }

  Future<bool> deleteMessageForEveryone(
    int conversationId,
    int messageId,
  ) async {
    final messages = _messagesByConversationId[conversationId];
    if (messages == null) return false;
    final index = messages.indexWhere((item) => item.chatId == messageId);
    if (index < 0) return false;
    final previous = messages[index];
    messages[index] = previous.copyWith(isDeleted: true);
    notifyListeners();
    final result = await _manageChatConversation.deleteMessage(
      messageId,
      scope: 'everyone',
    );
    return result.fold((failure) {
      messages[index] = previous;
      _error = failure;
      notifyListeners();
      return false;
    }, (_) => true);
  }

  Future<bool> setMessageReaction(int messageId, String? emoji) async {
    final previous = _messageReactions[messageId];
    if (emoji == null || emoji == previous) {
      _messageReactions.remove(messageId);
    } else {
      _messageReactions[messageId] = emoji;
    }
    notifyListeners();
    final result = emoji == null || emoji == previous
        ? await _manageChatConversation.removeReaction(messageId)
        : await _manageChatConversation.setReaction(messageId, emoji);
    return result.fold((failure) {
      if (previous == null) {
        _messageReactions.remove(messageId);
      } else {
        _messageReactions[messageId] = previous;
      }
      _error = failure;
      notifyListeners();
      return false;
    }, (_) => true);
  }

  Future<bool> setConversationArchived(
    int conversationId,
    bool archived, {
    bool keepArchivedOnNewMessage = false,
  }) async {
    final index = _conversations.indexWhere(
      (item) => item.conversationId == conversationId,
    );
    if (index < 0) return false;
    final previous = _conversations[index];
    _conversations[index] = previous.copyWith(isArchived: archived);
    if (_showingArchived != archived) _conversations.removeAt(index);
    notifyListeners();
    final result = await _manageChatConversation.setArchived(
      conversationId,
      archived,
      keepArchivedOnNewMessage: keepArchivedOnNewMessage,
    );
    return result.fold((failure) {
      _upsertConversation(previous);
      _error = failure;
      notifyListeners();
      return false;
    }, (_) => true);
  }

  Future<bool> setConversationLocked(int conversationId, bool locked) async {
    final index = _conversations.indexWhere(
      (item) => item.conversationId == conversationId,
    );
    if (index < 0) return false;
    final previous = _conversations[index];
    _conversations[index] = previous.copyWith(isLocked: locked);
    notifyListeners();
    final result = await _manageChatConversation.setLocked(
      conversationId,
      locked,
    );
    return result.fold((failure) {
      _conversations[index] = previous;
      _error = failure;
      notifyListeners();
      return false;
    }, (_) => true);
  }

  Future<bool> deleteConversation(int conversationId) async {
    final result = await _manageChatConversation.deleteConversation(
      conversationId,
    );
    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        removeConversationLocally(conversationId);
        return true;
      },
    );
  }

  Future<bool> markAllRead({List<int>? conversationIds}) async {
    final ids = conversationIds?.toSet();
    final previous = <int, int>{};
    for (var index = 0; index < _conversations.length; index++) {
      final conversation = _conversations[index];
      if (ids == null || ids.contains(conversation.conversationId)) {
        previous[conversation.conversationId] = conversation.unreadCount;
        _conversations[index] = conversation.copyWith(unreadCount: 0);
      }
    }
    notifyListeners();
    final result = await _manageChatConversation.markAllRead(
      conversationIds: conversationIds,
    );
    return result.fold((failure) {
      for (var index = 0; index < _conversations.length; index++) {
        final count = previous[_conversations[index].conversationId];
        if (count != null) {
          _conversations[index] = _conversations[index].copyWith(
            unreadCount: count,
          );
        }
      }
      _error = failure;
      notifyListeners();
      return false;
    }, (_) => true);
  }

  Future<bool> removeConversationsFromInbox(List<int> conversationIds) async {
    if (conversationIds.isEmpty) return false;
    final ids = conversationIds.toSet();
    final removed = _conversations
        .where((item) => ids.contains(item.conversationId))
        .toList(growable: false);
    _conversations.removeWhere((item) => ids.contains(item.conversationId));
    notifyListeners();
    final result = await _manageChatConversation.bulkDelete(conversationIds);
    return result.fold((failure) {
      for (final conversation in removed) {
        _upsertConversation(conversation);
      }
      _error = failure;
      notifyListeners();
      return false;
    }, (_) => true);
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
    result.fold((failure) {
      _error = failure;
      notifyListeners();
    }, (_) {});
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

  Future<bool> transferOwnership({
    required int conversationId,
    required int newOwnerId,
  }) async {
    final result = await _manageChatConversation.transferOwnership(
      conversationId: conversationId,
      newOwnerId: newOwnerId,
    );
    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        // Ownership transfer emits member_role_changed which will update the UI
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

  Future<bool> updateGroupInfo({
    required int conversationId,
    String? name,
    String? description,
    String? avatarUrl,
  }) async {
    final result = await _manageChatConversation.updateGroupInfo(
      conversationId: conversationId,
      name: name,
      description: description,
      avatarUrl: avatarUrl,
    );
    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        updateConversationLocally(
          conversationId,
          name: name,
          description: description,
          avatar: avatarUrl,
        );
        return true;
      },
    );
  }

  Future<bool> updateGroupSettings({
    required int conversationId,
    bool? canEditInfo,
    bool? canSendMessages,
    bool? canAddMembers,
    bool? requireAdminApproval,
    bool? allowLinkInvites,
  }) async {
    final result = await _manageChatConversation.updateGroupSettings(
      conversationId: conversationId,
      canEditInfo: canEditInfo,
      canSendMessages: canSendMessages,
      canAddMembers: canAddMembers,
      requireAdminApproval: requireAdminApproval,
      allowLinkInvites: allowLinkInvites,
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
            canEditInfo: canEditInfo,
            canSendMessages: canSendMessages,
            canAddMembers: canAddMembers,
            requireAdminApproval: requireAdminApproval,
            allowLinkInvites: allowLinkInvites,
          );
          notifyListeners();
        }
        return true;
      },
    );
  }

  Future<bool> updateMemberRole({
    required int conversationId,
    required int userId,
    required String role,
  }) async {
    final result = await _manageChatConversation.updateMemberRole(
      conversationId: conversationId,
      userId: userId,
      role: role,
    );
    return result.fold(
      (failure) {
        _error = failure;
        notifyListeners();
        return false;
      },
      (_) {
        // Role update emits member_role_changed which will update the UI
        return true;
      },
    );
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
    if (message.conversationId <= 0) return;

    final messages = _messagesByConversationId.putIfAbsent(
      message.conversationId,
      () => <ChatMessage>[],
    );

    final matchingIndex = messages.indexWhere(
      (item) =>
          (message.chatId > 0 && item.chatId == message.chatId) ||
          (message.clientRequestId != null &&
              item.clientRequestId == message.clientRequestId),
    );

    if (matchingIndex >= 0) {
      // Avoid unnecessary updates if the message is identical
      final existing = messages[matchingIndex];
      if (existing.chatId == message.chatId &&
          existing.isDeleted == message.isDeleted &&
          existing.textMessage == message.textMessage &&
          existing.deliveredAt == message.deliveredAt &&
          existing.readAt == message.readAt) {
        return;
      }
      messages[matchingIndex] = message;
    } else {
      messages.add(message);
    }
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

  String _newClientRequestId() {
    String hex(int length) => List.generate(
      length,
      (_) => _random.nextInt(16).toRadixString(16),
    ).join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-'
        '${(8 + _random.nextInt(4)).toRadixString(16)}${hex(3)}-${hex(12)}';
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

  void _updateMessageStatus(
    int conversationId,
    int messageId, {
    DateTime? deliveredAt,
    List<int>? deliveredUserIds,
    DateTime? readAt,
    List<int>? readUserIds,
  }) {
    final messages = _messagesByConversationId[conversationId];
    if (messages == null) return;
    final index = messages.indexWhere((m) => m.chatId == messageId);
    if (index < 0) return;

    final m = messages[index];
    messages[index] = m.copyWith(
      deliveredAt: deliveredAt ?? m.deliveredAt,
      deliveredUserIds: deliveredUserIds != null
          ? {...m.deliveredUserIds, ...deliveredUserIds}.toList()
          : m.deliveredUserIds,
      readAt: readAt ?? m.readAt,
      readUserIds: readUserIds != null
          ? {...m.readUserIds, ...readUserIds}.toList()
          : m.readUserIds,
    );
    _scheduleNotify();
  }

  int? _findConversationIdForMessage(int messageId) {
    for (final entry in _messagesByConversationId.entries) {
      if (entry.value.any((m) => m.chatId == messageId)) {
        return entry.key;
      }
    }
    return null;
  }

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  void _scheduleNotify() {
    if (_pendingNotify) return;
    _pendingNotify = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _pendingNotify = false;
      if (_disposed) return;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _messageSub?.cancel();
    _conversationUpdatedSub?.cancel();
    _typingSub?.cancel();
    _messageDeletedSub?.cancel();
    _messageDeliveredSub?.cancel();
    _messageReactionSub?.cancel();
    _readAckSub?.cancel();
    _conversationDeletedSub?.cancel();
    _roleChangedSub?.cancel();
    _metadataUpdatedSub?.cancel();
    _connectionSub?.cancel();
    _errorsSub?.cancel();
    unawaited(_connectChat.disconnect());
    super.dispose();
  }
}
