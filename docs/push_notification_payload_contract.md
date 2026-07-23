# Push Notification Payload Contract

This document defines the Firebase Cloud Messaging payload expected by the Flutter
app for each notification type. Backend services should use these keys consistently
for precise navigation and notification actions.

## General FCM format

```json
{
  "notification": {
    "title": "<notification type>",
    "body": "<human-readable message>"
  },
  "data": {
    "notificationId": "123",
    "route": "/destination",
    "senderId": "88",
    "senderMongoId": "665e9f1234abcd5678ef0011"
  },
  "android": {
    "priority": "high",
    "notification": {
      "channelId": "default",
      "sound": "default"
    }
  },
  "apns": {
    "payload": {
      "aps": {
        "sound": "default",
        "badge": 1
      }
    }
  }
}
```

Important rules:

- All values inside the FCM `data` object must be strings.
- `notification.title` should contain the notification type, not a custom sentence.
- `notification.body` should contain the text displayed to the user.
- Use `channelId: "default"` on Android.
- Always include `notificationId` so the app can match the push with the persisted
  notification row.
- Prefer Mongo IDs for API operations and include numeric IDs only as additional
  profile identifiers.
- `route` should also be saved in the Notification document as `routes`.

## Required common data

| Key | Required | Purpose |
|---|---:|---|
| `notificationId` | Yes | ID of the persisted Notification record. |
| `route` | Recommended | Precise app destination. |
| `senderId` | Recommended | Sender's numeric `user_id`. |
| `senderMongoId` | Recommended | Sender's Mongo `_id`; required for APIs that accept ObjectIds. |
| `actionType` | Action notifications | Identifies which Accept/Decline workflow to use. |
| `actionStatus` | Action notifications | `pending`, `accepted`, or `declined`. |

## Chat message

Titles: `New Message`, `Group Message`

```json
{
  "notification": {
    "title": "New Message",
    "body": "Alex sent you a message"
  },
  "data": {
    "notificationId": "123",
    "Conversation_id": "42",
    "otherUserId": "77",
    "senderMongoId": "665e9f1234abcd5678ef0011",
    "route": "/chat/42"
  }
}
```

`otherUserId` should be included because the current chat-detail screen needs the
other user's ID, while `Conversation_id` alone can only safely open the message inbox.

## Reel and post notifications

Titles include:

- `Reel Like`
- `Reel Comment`
- `Reel Comment Reply`
- `Reel Comment Like`
- Post/reel share notifications

```json
{
  "notification": {
    "title": "Reel Comment",
    "body": "Alex commented on your reel"
  },
  "data": {
    "notificationId": "124",
    "Real_Post_id": "456",
    "Reel_id": "665e9f1234abcd5678ef0022",
    "senderId": "88",
    "senderMongoId": "665e9f1234abcd5678ef0011",
    "route": "/reel/456"
  }
}
```

`Real_Post_id` is the preferred navigation ID. Include `Reel_id` as a fallback when
available.

## New follower or friend request

Title: `New Follower` or the applicable friend-request type.

```json
{
  "notification": {
    "title": "New Follower",
    "body": "Alex started following you"
  },
  "data": {
    "notificationId": "125",
    "senderId": "88",
    "senderMongoId": "665e9f1234abcd5678ef0011",
    "friendRequest_id": "665e9f1234abcd5678ef0033",
    "route": "/follow"
  }
}
```

`friendRequest_id` is required when the notification card must show friend-request
Accept/Decline buttons.

## Live started, like, or comment

Titles include:

- `Live Started`
- `Live Like`
- `Live Comment`
- `Live Comment Reply`

```json
{
  "notification": {
    "title": "Live Started",
    "body": "Alex started a LIVE"
  },
  "data": {
    "notificationId": "126",
    "SocialMedia_Live_id": "665e9f1234abcd5678ef0044",
    "socialMediaLiveNumericId": "1024",
    "hostUserId": "88",
    "hostMongoUserId": "665e9f1234abcd5678ef0011",
    "route": "/live/665e9f1234abcd5678ef0044"
  }
}
```

`SocialMedia_Live_id` must be the Live document's Mongo `_id`, not its numeric display
ID.

## Host invites a user to join the LIVE

Recipient: invited viewer.

Canonical action type: `guest_invite`.

```json
{
  "notification": {
    "title": "Live Invitation",
    "body": "Alex invited you to join their LIVE"
  },
  "data": {
    "notificationId": "127",
    "SocialMedia_Live_id": "665e9f1234abcd5678ef0044",
    "senderId": "88",
    "senderMongoId": "665e9f1234abcd5678ef0011",
    "actionType": "guest_invite",
    "actionStatus": "pending",
    "route": "/live/665e9f1234abcd5678ef0044"
  }
}
```

The persisted Notification document must contain the same `actionType`,
`actionStatus`, `SocialMedia_Live_id`, sender identifiers, and route. On acceptance,
the app opens the viewer screen and promotes the invited user to co-host with camera
and microphone enabled.

For backward compatibility, the app also recognizes `live_invite`, but new backend
payloads should use `guest_invite` consistently.

## Viewer requests to join the LIVE

Recipient: live host.

```json
{
  "notification": {
    "title": "Live Join Request",
    "body": "Alex requested to join your LIVE"
  },
  "data": {
    "notificationId": "128",
    "SocialMedia_Live_id": "665e9f1234abcd5678ef0044",
    "senderId": "105",
    "senderMongoId": "665e9f1234abcd5678ef0055",
    "actionType": "live_join_request",
    "actionStatus": "pending",
    "route": "/live/requests/665e9f1234abcd5678ef0044"
  }
}
```

`senderMongoId` is required for the host's Accept/Decline API body. If it is omitted,
the Flutter app must make an additional profile lookup using numeric `senderId`.

## Join request accepted or declined

Recipient: viewer who requested to join.

```json
{
  "notification": {
    "title": "Live Join Request Accepted",
    "body": "Alex accepted your request to join the LIVE"
  },
  "data": {
    "notificationId": "129",
    "SocialMedia_Live_id": "665e9f1234abcd5678ef0044",
    "actionType": "live_join_request",
    "actionStatus": "accepted",
    "seatIndex": "1",
    "route": "/live/665e9f1234abcd5678ef0044"
  }
}
```

For a decline, use title `Live Join Request Declined` and
`actionStatus: "declined"`. Resolved notifications must not show action buttons.

## Moderator invitation

Recipient: invited moderator.

```json
{
  "notification": {
    "title": "Moderator Invite",
    "body": "Alex invited you to be a moderator in their LIVE"
  },
  "data": {
    "notificationId": "130",
    "SocialMedia_Live_id": "665e9f1234abcd5678ef0044",
    "senderId": "88",
    "senderMongoId": "665e9f1234abcd5678ef0011",
    "actionType": "moderator_invite",
    "actionStatus": "pending",
    "route": "/live/moderators/665e9f1234abcd5678ef0044"
  }
}
```

## Moderator accepted or declined

Recipient: live host.

```json
{
  "notification": {
    "title": "Moderator Accepted",
    "body": "Alex accepted your moderator invitation"
  },
  "data": {
    "notificationId": "131",
    "SocialMedia_Live_id": "665e9f1234abcd5678ef0044",
    "senderId": "105",
    "senderMongoId": "665e9f1234abcd5678ef0055",
    "actionType": "moderator_invite",
    "actionStatus": "accepted",
    "route": "/live/moderators/665e9f1234abcd5678ef0044"
  }
}
```

For a decline, use title `Moderator Declined` and `actionStatus: "declined"`.

## Persisted Notification document

Every push must also have a matching Notification document returned by
`GET /api/v2/Notification/getByAuth`:

```json
{
  "Notification_id": 127,
  "Notification_type_id": 7,
  "Notification": "Alex invited you to join their LIVE",
  "routes": "/live/665e9f1234abcd5678ef0044",
  "isRead": false,
  "actionType": "guest_invite",
  "actionStatus": "pending",
  "SocialMedia_Live_id": "665e9f1234abcd5678ef0044",
  "sender_id": 88,
  "created_at": "2026-07-22T10:00:00.000Z"
}
```

The inbox uses the persisted document as its source of truth. FCM delivery alone is
not enough to make a notification appear in the Notification tab.

## Backend checklist

1. Create the Notification document before sending FCM.
2. Use the same `notificationId`, route, IDs, and action state in both places.
3. Send IDs in FCM `data` as strings.
4. Send `SocialMedia_Live_id` as the Mongo Live `_id`.
5. Send `senderMongoId` for join requests and other ObjectId-based actions.
6. Use `actionStatus: "pending"` only when buttons should be displayed.
7. Change the same persisted notification to `accepted` or `declined` when resolved.
8. Send to every registered FCM token belonging to the recipient.
