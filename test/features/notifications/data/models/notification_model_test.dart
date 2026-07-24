import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/notifications/data/models/notification_model.dart';

void main() {
  group('NotificationModel actionable live fields', () {
    test('parses a pending moderator invitation', () {
      final model = NotificationModel.fromJson({
        '_id': 'notification-mongo-id',
        'Notification_id': 42,
        'Notification_type_id': 7,
        'SocialMedia_Live_id': '665e9f1234abcd5678ef0012',
        'user_id': 105,
        'sender_id': 88,
        'Notification': 'Liam invited you to be a moderator in their LIVE',
        'routes': '/live/moderators/1024',
        'isRead': false,
        'actionType': 'moderator_invite',
        'actionStatus': 'pending',
        'created_at': '2026-07-21T09:12:44.000Z',
        'updated_at': '2026-07-21T09:12:44.000Z',
      });

      expect(model.socialMediaLiveId, '665e9f1234abcd5678ef0012');
      expect(model.senderUserId, 88);
      expect(model.actionType, 'moderator_invite');
      expect(model.actionStatus, 'pending');
      expect(model.hasPendingAction, isTrue);
    });

    test('does not expose controls for a resolved action', () {
      final model = NotificationModel.fromJson({
        'Notification_id': 43,
        'actionType': 'live_join_request',
        'actionStatus': 'accepted',
      });

      expect(model.hasPendingAction, isFalse);
    });
  });

  group('NotificationModel read state', () {
    test('parses supported backend read-state keys and value types', () {
      final cases = <Map<String, dynamic>>[
        {'isRead': true},
        {'is_read': 1},
        {'IsRead': 'true'},
        {'read': 'read'},
        {'read_status': 'yes'},
      ];

      for (final json in cases) {
        expect(
          NotificationModel.fromJson(json).isRead,
          isTrue,
          reason: 'Expected $json to represent a read notification',
        );
      }
    });

    test('keeps explicit unread values unread', () {
      final cases = <Map<String, dynamic>>[
        {'isRead': false},
        {'is_read': 0},
        {'IsRead': 'false'},
        {'read': 'unread'},
      ];

      for (final json in cases) {
        expect(
          NotificationModel.fromJson(json).isRead,
          isFalse,
          reason: 'Expected $json to represent an unread notification',
        );
      }
    });
  });
}
