import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/features/chat/data/models/chat_conversation_model.dart';
import 'package:mr_amani_customer_app/features/chat/data/models/chat_message_model.dart';

void main() {
  group('chat-service v2 contract', () {
    test('uses the configured REST and Socket.IO production locations', () {
      expect(
        AppConstants.chatApiBaseUrl,
        'https://api-dev.allneeda.com/chat/api/v2/chat',
      );
      expect(
        ApiEndpoints.chatConversations,
        'https://api-dev.allneeda.com/chat/api/v2/chat/conversations',
      );
      expect(AppConstants.chatSocketUrl, 'https://api-dev.allneeda.com/chat');
      expect(AppConstants.chatSocketPath, '/socket.io/chat');
      expect(
        ApiEndpoints.chatConversationMute(7),
        'https://api-dev.allneeda.com/chat/api/v2/chat/conversations/7/mute',
      );
      expect(
        ApiEndpoints.chatConversationPin(7),
        'https://api-dev.allneeda.com/chat/api/v2/chat/conversations/7/pin',
      );
      expect(
        ApiEndpoints.chatConversationReport(7),
        'https://api-dev.allneeda.com/chat/api/v2/chat/conversations/7/report',
      );
    });

    test('maps viewer-specific conversation fields and other participant', () {
      final conversation = ChatConversationModel.fromJson({
        'Conversation_id': 7,
        'isGroup': false,
        'participants': [
          {
            'userId': 12,
            'isActive': true,
            'profile': {
              'user_id': 12,
              'firstName': 'Current',
              'lastName': 'User',
            },
          },
          {
            'userId': 42,
            'isActive': true,
            'profile': {'user_id': 42, 'firstName': 'Jane', 'lastName': 'Doe'},
          },
        ],
        'displayName': 'Jane Doe',
        'displayImage': 'https://cdn.example/jane.jpg',
        'unreadCount': 3,
        'isPinned': true,
        'isMuted': true,
        'isOwner': false,
        'isAdmin': false,
        'lastMessage': {
          'text': 'Hello',
          'type': 'text',
          'senderId': 42,
          'sentAt': '2026-07-28T10:00:00.000Z',
        },
      }, currentUserId: 12);

      expect(conversation.conversationId, 7);
      expect(conversation.otherUserId, 42);
      expect(conversation.otherUserName, 'Jane Doe');
      expect(conversation.unreadCount, 3);
      expect(conversation.isPinned, isTrue);
      expect(conversation.muted, isTrue);
      expect(conversation.lastMessage?.conversationId, 7);
      expect(conversation.lastMessage?.textMessage, 'Hello');
    });

    test(
      'uses the real participant profile when display fields are absent',
      () {
        final conversation = ChatConversationModel.fromJson({
          'Conversation_id': 8,
          'isGroup': false,
          'participants': [
            {
              'userId': 12,
              'profile': {'user_id': 12, 'fullName': 'Current User'},
            },
            {
              'userId': 77,
              'profile': {
                'user_id': 77,
                'firstName': 'Real',
                'lastName': 'Person',
                'user_image': 'https://cdn.example/real-person.jpg',
              },
            },
          ],
        }, currentUserId: 12);

        expect(conversation.otherUserId, 77);
        expect(conversation.otherUserName, 'Real Person');
        expect(
          conversation.otherUserAvatar,
          'https://cdn.example/real-person.jpg',
        );
      },
    );

    test('maps group metadata and participants', () {
      final conversation = ChatConversationModel.fromJson({
        'Conversation_id': 18,
        'type': 'group',
        'groupName': 'Liam, Emma',
        'participants': [
          {
            'userId': 42,
            'role': 'owner',
            'profile': {
              'user_id': 42,
              'fullName': 'Liam Carter',
              'user_image': 'https://cdn.example/liam.jpg',
            },
          },
          {
            'userId': 43,
            'role': 'admin',
            'profile': {'user_id': 43, 'fullName': 'Emma Thompson'},
          },
        ],
      });

      expect(conversation.isGroup, isTrue);
      expect(conversation.otherUserName, 'Liam, Emma');
      expect(conversation.participants, hasLength(2));
      expect(conversation.participants.first.name, 'Liam Carter');
      expect(conversation.participants.first.isOwner, isTrue);
      expect(conversation.participants.last.isAdmin, isTrue);
    });

    test('maps the v2 message payload without legacy field names', () {
      final message = ChatMessageModel.fromJson({
        'Message_id': 231,
        'Conversation_id': 7,
        'senderId': 42,
        'type': 'image',
        'text': 'caption',
        'mediaUrl': 'https://cdn.example/image.jpg',
        'replyTo': 123,
        'isDeleted': false,
        'created_at': '2026-07-28T10:00:00.000Z',
        'sender': {'user_id': 42, 'firstName': 'Jane', 'lastName': 'Doe'},
      });

      expect(message.chatId, 231);
      expect(message.conversationId, 7);
      expect(message.userId, 42);
      expect(message.userName, 'Jane Doe');
      expect(message.type, 'image');
      expect(message.textMessage, 'caption');
      expect(message.fileImage, 'https://cdn.example/image.jpg');
      expect(message.replyTo, 123);
    });

    test('preserves media attachment message types', () {
      for (final type in ['video', 'file', 'audio']) {
        final message = ChatMessageModel.fromJson({
          'Message_id': switch (type) {
            'video' => 301,
            'file' => 302,
            _ => 303,
          },
          'Conversation_id': 7,
          'senderId': 42,
          'type': type,
          'text': type == 'file' ? 'project-brief.pdf' : null,
          'mediaUrl': 'https://cdn.example/attachment/$type',
          'created_at': '2026-07-28T10:00:00.000Z',
        });

        expect(message.type, type);
        expect(message.fileImage, 'https://cdn.example/attachment/$type');
        if (type == 'file') {
          expect(message.textMessage, 'project-brief.pdf');
        }
      }
    });
  });
}
