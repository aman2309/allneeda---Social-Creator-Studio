import '../../domain/entities/chat_conversation.dart';
import '../../domain/entities/chat_message.dart';
import 'chat_message_model.dart';

/// Chat conversation data model
class ChatConversationModel extends ChatConversation {
  const ChatConversationModel({
    required super.conversationId,
    required super.otherUserId,
    required super.otherUserName,
    super.otherUserAvatar,
    super.groupDescription,
    super.lastMessage,
    super.lastMessageTime,
    super.unreadCount = 0,
    super.isOnline = false,
    super.isLocked = false,
    super.isArchived = false,
    super.isGroup = false,
    super.muted = false,
    super.isPinned = false,
    super.isOwner = false,
    super.isAdmin = false,
    super.canEditInfo = false,
    super.canSendMessages = true,
    super.canAddMembers = true,
    super.requireAdminApproval = false,
    super.allowLinkInvites = true,
    super.participants = const [],
  });

  factory ChatConversationModel.fromJson(
    Map<String, dynamic> json, {
    int? currentUserId,
  }) {
    ChatMessage? parseLastMessage(dynamic value) {
      if (value == null) return null;
      if (value is Map) {
        final last = Map<String, dynamic>.from(value);
        last.putIfAbsent('Conversation_id', () => json['Conversation_id']);
        last.putIfAbsent('Message_id', () => 0);
        last.putIfAbsent('created_at', () => last['sentAt']);
        return ChatMessageModel.fromJson(last);
      }
      return null;
    }

    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          return null;
        }
      }
      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return null;
    }

    final otherParticipant = _otherParticipant(json, currentUserId);
    final profile = otherParticipant?['profile'] is Map
        ? Map<String, dynamic>.from(otherParticipant!['profile'] as Map)
        : const <String, dynamic>{};
    final participants = _participants(json);
    final profileName = _displayName(profile, otherParticipant);

    return ChatConversationModel(
      conversationId:
          _asInt(json['Conversation_id']) ??
          _asInt(json['conversationId']) ??
          0,
      otherUserId:
          _asInt(profile['user_id']) ??
          _asInt(otherParticipant?['userId']) ??
          _asInt(json['otherUserId']) ??
          0,
      otherUserName:
          _firstNonEmpty([
            json['displayName'],
            json['groupName'],
            profileName,
            json['otherUserName'],
            json['userName'],
          ]) ??
          'Unknown user',
      otherUserAvatar: _firstNonEmpty([
        json['displayImage'],
        json['groupImage'],
        json['avatarUrl'],
        profile['user_image'],
        profile['profileImage'],
        profile['profile_image'],
        profile['avatar'],
        otherParticipant?['userImage'],
        otherParticipant?['avatar'],
        json['otherUserAvatar'],
        json['avatar'],
      ]),
      groupDescription:
          json['groupDescription']?.toString() ??
          json['description']?.toString(),
      lastMessage: parseLastMessage(json['lastMessage']),
      lastMessageTime: parseDateTime(
        json['lastMessageTime'] ??
            json['lastMessage']?['sentAt'] ??
            json['lastMessage']?['created_at'],
      ),
      unreadCount: json['unreadCount'] as int? ?? 0,
      isOnline: json['isOnline'] as bool? ?? false,
      isLocked: json['isLocked'] as bool? ?? false,
      isArchived: json['isArchived'] as bool? ?? false,
      isGroup:
          json['isGroup'] as bool? ??
          json['groupName'] != null ||
              json['type']?.toString().toLowerCase() == 'group',
      muted: json['isMuted'] as bool? ?? json['muted'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
      isOwner: json['isOwner'] as bool? ?? false,
      isAdmin: json['isAdmin'] as bool? ?? false,
      canEditInfo:
          json['canEditInfo'] as bool? ??
          json['can_edit_info'] as bool? ??
          false,
      canSendMessages:
          json['canSendMessages'] as bool? ??
          json['can_send_messages'] as bool? ??
          true,
      canAddMembers:
          json['canAddMembers'] as bool? ??
          json['can_add_members'] as bool? ??
          true,
      requireAdminApproval:
          json['requireAdminApproval'] as bool? ??
          json['require_admin_approval'] as bool? ??
          false,
      allowLinkInvites:
          json['allowLinkInvites'] as bool? ??
          json['allow_link_invites'] as bool? ??
          true,
      participants: participants,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static String? _firstNonEmpty(Iterable<dynamic> values) {
    for (final value in values) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty && text.toLowerCase() != 'null') return text;
    }
    return null;
  }

  static String? _displayName(
    Map<String, dynamic> profile,
    Map<String, dynamic>? participant,
  ) {
    final direct = _firstNonEmpty([
      profile['fullName'],
      profile['displayName'],
      participant?['name'],
    ]);
    if (direct != null) return direct;
    final first = _firstNonEmpty([
      profile['firstName'],
      profile['first_name'],
      participant?['firstName'],
    ]);
    final last = _firstNonEmpty([
      profile['lastName'],
      profile['last_name'],
      participant?['lastName'],
    ]);
    final combined = '${first ?? ''} ${last ?? ''}'.trim();
    return combined.isEmpty ? null : combined;
  }

  static Map<String, dynamic>? _otherParticipant(
    Map<String, dynamic> json,
    int? currentUserId,
  ) {
    final raw = json['participants'];
    if (raw is! List) return null;
    final participants = raw
        .whereType<Map>()
        .map(Map<String, dynamic>.from)
        .where((p) => p['isActive'] != false)
        .toList();
    if (participants.isEmpty) return null;
    return participants.firstWhere(
      (p) {
        final profile = p['profile'] is Map
            ? Map<String, dynamic>.from(p['profile'] as Map)
            : null;
        final pid =
            _asInt(p['userId']) ??
            _asInt(p['user_id']) ??
            _asInt(profile?['user_id']);
        return pid != currentUserId;
      },
      orElse: () => participants.first,
    );
  }

  static List<ChatParticipant> _participants(Map<String, dynamic> json) {
    final raw = json['participants'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((value) {
          final row = Map<String, dynamic>.from(value);
          final profile = row['profile'] is Map
              ? Map<String, dynamic>.from(row['profile'] as Map)
              : const <String, dynamic>{};
          final firstName =
              profile['firstName']?.toString() ??
              row['firstName']?.toString() ??
              '';
          final lastName =
              profile['lastName']?.toString() ??
              row['lastName']?.toString() ??
              '';
          final fullName =
              profile['fullName']?.toString().trim().isNotEmpty == true
              ? profile['fullName'].toString().trim()
              : (row['name']?.toString().trim().isNotEmpty == true
                    ? row['name'].toString().trim()
                    : '$firstName $lastName'.trim());
          return ChatParticipant(
            userId:
                _asInt(profile['user_id']) ??
                _asInt(row['userId']) ??
                _asInt(row['user_id']) ??
                0,
            name: fullName.isEmpty ? 'Member' : fullName,
            avatar:
                profile['user_image']?.toString() ??
                row['userImage']?.toString() ??
                row['avatar']?.toString(),
            isOwner: row['role']?.toString().toLowerCase() == 'owner',
            isAdmin:
                row['role']?.toString().toLowerCase() == 'admin' ||
                row['isAdmin'] == true,
          );
        })
        .toList(growable: false);
  }

  Map<String, dynamic> toJson() {
    return {
      'otherUserId': otherUserId,
      'Conversation_id': conversationId,
      'otherUserName': otherUserName,
      'otherUserAvatar': otherUserAvatar,
      'lastMessage': lastMessage != null
          ? (lastMessage as ChatMessageModel).toJson()
          : null,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'unreadCount': unreadCount,
      'isOnline': isOnline,
      'isLocked': isLocked,
      'isArchived': isArchived,
      'isGroup': isGroup,
      'muted': muted,
      'isPinned': isPinned,
      'isOwner': isOwner,
      'isAdmin': isAdmin,
      'canEditInfo': canEditInfo,
      'canSendMessages': canSendMessages,
      'canAddMembers': canAddMembers,
      'requireAdminApproval': requireAdminApproval,
      'allowLinkInvites': allowLinkInvites,
      'groupDescription': groupDescription,
      'participants': participants
          .map(
            (member) => {
              'userId': member.userId,
              'name': member.name,
              'avatar': member.avatar,
              'isOwner': member.isOwner,
              'isAdmin': member.isAdmin,
            },
          )
          .toList(growable: false),
    };
  }
}
