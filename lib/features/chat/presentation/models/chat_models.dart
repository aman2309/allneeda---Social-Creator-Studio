import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/features/chat/domain/entities/chat_conversation.dart';

class SuggestedAccount {
  const SuggestedAccount({
    required this.mongoId,
    required this.userId,
    required this.name,
    required this.image,
  });

  factory SuggestedAccount.fromJson(Map<String, dynamic> json) {
    final nested = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : const <String, dynamic>{};
    final firstName =
        json['firstName']?.toString() ?? nested['firstName']?.toString() ?? '';
    final lastName =
        json['lastName']?.toString() ?? nested['lastName']?.toString() ?? '';
    final fullName = json['fullName']?.toString().trim();
    final name = fullName?.isNotEmpty == true
        ? fullName!
        : '$firstName $lastName'.trim();
    return SuggestedAccount(
      mongoId:
          json['_id']?.toString().trim() ??
          nested['_id']?.toString().trim() ??
          '',
      userId:
          int.tryParse(
            '${json['user_id'] ?? nested['user_id'] ?? json['userId'] ?? 0}',
          ) ??
          0,
      name: name.isEmpty ? 'User' : name,
      image:
          json['user_image']?.toString().trim() ??
          nested['user_image']?.toString().trim() ??
          '',
    );
  }

  final String mongoId;
  final int userId;
  final String name;
  final String image;

  String get trackingId => mongoId.isNotEmpty ? mongoId : 'user-$userId';
}

class ChatListState {
  const ChatListState({
    required this.error,
    required this.conversations,
    required this.hasLoaded,
    required this.isLoading,
    required this.isLoadingMore,
    required this.isConnecting,
    required this.isConnected,
  });

  final dynamic error;
  final List<ChatConversation> conversations;
  final bool hasLoaded;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isConnecting;
  final bool isConnected;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatListState &&
          runtimeType == other.runtimeType &&
          error == other.error &&
          identical(conversations, other.conversations) &&
          hasLoaded == other.hasLoaded &&
          isLoading == other.isLoading &&
          isLoadingMore == other.isLoadingMore &&
          isConnecting == other.isConnecting &&
          isConnected == other.isConnected;

  @override
  int get hashCode => Object.hash(
    error,
    conversations,
    hasLoaded,
    isLoading,
    isLoadingMore,
    isConnecting,
    isConnected,
  );
}

class SocialMessageData {
  const SocialMessageData({
    required this.conversationId,
    required this.name,
    required this.otherUserId,
    required this.subtitle,
    required this.timeLabel,
    this.avatarAsset,
    this.avatarInitials,
    this.avatarBackgroundColor = const Color(0xFF111111),
    this.avatarTextColor,
    this.unreadCount = 0,
    this.badgeLabel,
    this.badgeColor,
    this.muted = false,
    this.isOnline = false,
    this.isLocked = false,
    this.isGroup = false,
    this.isArchived = false,
    this.participants = const [],
  });

  final int conversationId;
  final String name;
  final int otherUserId;
  final String subtitle;
  final String timeLabel;
  final String? avatarAsset;
  final String? avatarInitials;
  final Color avatarBackgroundColor;
  final Color? avatarTextColor;
  final int unreadCount;
  final String? badgeLabel;
  final Color? badgeColor;
  final bool muted;
  final bool isOnline;
  final bool isLocked;
  final bool isGroup;
  final bool isArchived;
  final List<ChatParticipant> participants;
}
