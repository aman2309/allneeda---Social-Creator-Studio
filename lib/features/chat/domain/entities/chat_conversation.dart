import 'chat_message.dart';

class ChatParticipant {
  const ChatParticipant({
    required this.userId,
    required this.name,
    this.avatar,
    this.isOwner = false,
    this.isAdmin = false,
  });

  final int userId;
  final String name;
  final String? avatar;
  final bool isOwner;
  final bool isAdmin;
}

/// Chat conversation entity
class ChatConversation {
  const ChatConversation({
    required this.conversationId,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserAvatar,
    this.groupDescription,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
    this.isOnline = false,
    this.isLocked = false,
    this.isArchived = false,
    this.isGroup = false,
    this.muted = false,
    this.isPinned = false,
    this.isOwner = false,
    this.isAdmin = false,
    this.canEditInfo = false,
    this.canSendMessages = true,
    this.canAddMembers = true,
    this.requireAdminApproval = false,
    this.allowLinkInvites = true,
    this.participants = const [],
  });

  final int conversationId;
  final int otherUserId;
  final String otherUserName;
  final String? otherUserAvatar;
  final String? groupDescription;
  final ChatMessage? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final bool isOnline;
  final bool isLocked;
  final bool isArchived;
  final bool isGroup;
  final bool muted;
  final bool isPinned;
  final bool isOwner;
  final bool isAdmin;
  final bool canEditInfo;
  final bool canSendMessages;
  final bool canAddMembers;
  final bool requireAdminApproval;
  final bool allowLinkInvites;
  final List<ChatParticipant> participants;

  ChatConversation copyWith({
    String? otherUserName,
    String? otherUserAvatar,
    String? groupDescription,
    ChatMessage? lastMessage,
    DateTime? lastMessageTime,
    int? unreadCount,
    bool? muted,
    bool? isPinned,
    bool? isLocked,
    bool? isArchived,
    bool? isOwner,
    bool? isAdmin,
    bool? canEditInfo,
    bool? canSendMessages,
    bool? canAddMembers,
    bool? requireAdminApproval,
    bool? allowLinkInvites,
    List<ChatParticipant>? participants,
  }) {
    return ChatConversation(
      conversationId: conversationId,
      otherUserId: otherUserId,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserAvatar: otherUserAvatar ?? this.otherUserAvatar,
      groupDescription: groupDescription ?? this.groupDescription,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline,
      isLocked: isLocked ?? this.isLocked,
      isArchived: isArchived ?? this.isArchived,
      isGroup: isGroup,
      muted: muted ?? this.muted,
      isPinned: isPinned ?? this.isPinned,
      isOwner: isOwner ?? this.isOwner,
      isAdmin: isAdmin ?? this.isAdmin,
      canEditInfo: canEditInfo ?? this.canEditInfo,
      canSendMessages: canSendMessages ?? this.canSendMessages,
      canAddMembers: canAddMembers ?? this.canAddMembers,
      requireAdminApproval: requireAdminApproval ?? this.requireAdminApproval,
      allowLinkInvites: allowLinkInvites ?? this.allowLinkInvites,
      participants: participants ?? this.participants,
    );
  }
}
