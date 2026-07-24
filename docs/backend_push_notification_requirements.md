# Backend Push Notification Requirements

This document defines the backend contract required for Firebase push delivery,
status-bar tap navigation, and synchronization with the Flutter notification inbox.

## 1. Mandatory FCM structure

Every user-visible push must contain both `notification` and top-level `data`.

```json
{
  "tokens": ["<FCM_DEVICE_TOKEN>"],
  "notification": {
    "title": "Reel Comment",
    "body": "Alex commented on your reel"
  },
  "data": {
    "notificationId": "124",
    "route": "/reel/456",
    "Real_Post_id": "456",
    "senderId": "88",
    "senderMongoId": "665e9f1234abcd5678ef0011",
    "actionType": "",
    "actionStatus": ""
  },
  "android": {
    "priority": "high",
    "notification": {
      "channelId": "default",
      "sound": "default"
    }
  },
  "apns": {
    "headers": {
      "apns-priority": "10"
    },
    "payload": {
      "aps": {
        "sound": "default",
        "badge": 1
      }
    }
  }
}
```

Critical rules:

- Do not send a data-only message for a user-visible status-bar notification.
- Do not put navigation fields inside `notification`.
- Do not nest navigation fields inside another `data` property.
- Every value inside FCM `data` must be a string. FCM does not accept `null`, objects,
  arrays, integers, or booleans as data values.
- Use an empty string when an optional value does not apply.
- Send `notification` and `data` in the same Firebase message.
- Use Android channel ID `default`, which is registered by the Flutter application.
- Send to every active FCM token registered for the recipient.

If `notification` is missing, Android may not create a system notification while the
app is backgrounded or terminated. If `data` is missing, the app can open but cannot
identify the destination after the user taps the notification.

## 2. Common data fields

| Field | Required | Description |
|---|---:|---|
| `notificationId` | Yes | Numeric ID of the matching persisted Notification row. |
| `route` | Yes | Backend navigation route. |
| `senderId` | When applicable | Sender's numeric `user_id`. |
| `senderMongoId` | When applicable | Sender's Mongo `_id`. |
| `actionType` | Yes | Action type or `""` for non-actionable pushes. |
| `actionStatus` | Yes | `pending`, `accepted`, `declined`, or `""`. |

The backend must always use the exact field casing shown in this document.

## 3. Navigation fields by notification category

| Category | Mandatory data | Tap destination |
|---|---|---|
| Reel/post activity | `Real_Post_id`, `route` | Exact reel/post |
| Direct message | `Conversation_id`, `otherUserId`, `route` | Exact chat |
| Group message | `Conversation_id`, `route` | Message inbox until a group-detail route is available |
| Live activity | `SocialMedia_Live_id`, `route` | Exact active live |
| New follower | `senderId`, `senderMongoId`, `route: "/follow"` | Follow screen |
| Friend request | `friendRequest_id`, action fields, `route` | Notification action screen |
| Host guest invitation | `SocialMedia_Live_id`, action fields, `route` | Notification action screen |
| Live join request | `SocialMedia_Live_id`, `senderMongoId`, action fields, `route` | Notification action screen |
| Moderator invitation | `SocialMedia_Live_id`, action fields, `route` | Notification action screen |

`Real_Post_id` must be the numeric post/reel ID used by the Flutter post screen.
`SocialMedia_Live_id` must be the Live document's Mongo `_id`, not its numeric display
ID. `otherUserId` must be the other chat user's numeric ID.

## 4. Actionable notification values

Only these action types are supported:

| Flow | `actionType` | Pending recipient |
|---|---|---|
| Host invites viewer as guest/co-host | `guest_invite` | Invited viewer |
| Viewer requests to join | `live_join_request` | Host |
| Host invites moderator | `moderator_invite` | Invited moderator |
| Friend request | `friend_request` | Request receiver |

The original notification must use `actionStatus: "pending"`. After an action is
resolved, update the persisted notification to `accepted` or `declined`. Follow-up
pushes must carry that resolved status and must not be sent as pending actions.

### Guest invitation example

```json
{
  "notification": {
    "title": "Live Invitation",
    "body": "Alex invited you to join their LIVE"
  },
  "data": {
    "notificationId": "127",
    "route": "/live/665e9f1234abcd5678ef0044",
    "SocialMedia_Live_id": "665e9f1234abcd5678ef0044",
    "senderId": "88",
    "senderMongoId": "665e9f1234abcd5678ef0011",
    "actionType": "guest_invite",
    "actionStatus": "pending"
  }
}
```

### Live join-request example

```json
{
  "notification": {
    "title": "Live Join Request",
    "body": "Alex requested to join your LIVE"
  },
  "data": {
    "notificationId": "128",
    "route": "/live/requests/665e9f1234abcd5678ef0044",
    "SocialMedia_Live_id": "665e9f1234abcd5678ef0044",
    "senderId": "105",
    "senderMongoId": "665e9f1234abcd5678ef0055",
    "actionType": "live_join_request",
    "actionStatus": "pending"
  }
}
```

`senderMongoId` is mandatory for join requests because the host accept/reject API
requires the requester's Mongo ObjectId.

## 5. Persisted notification requirement

Create the Notification document before sending FCM. The in-app notification page
uses the database record as its source of truth.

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
  "friendRequest_id": null,
  "sender_id": 88,
  "created_at": "2026-07-23T10:00:00.000Z"
}
```

The FCM payload and persisted row must contain matching notification IDs, routes,
entity IDs, action types, and action statuses.

## 6. Token management requirements

- Store multiple FCM tokens per user because the same account can use multiple devices.
- Add tokens idempotently when `/firebase/register-token` is called.
- Remove only the supplied device token on logout.
- Remove invalid/unregistered tokens reported by Firebase multicast responses.
- Never replace all of a user's tokens when registering one new device.

## 7. Backend verification checklist

For every push type:

1. Confirm the Notification document is created first.
2. Log the Firebase message ID and target user ID, but never log full device tokens.
3. Confirm Firebase reports at least one successful token delivery.
4. Inspect the outgoing message and verify `notification` and `data` are siblings.
5. Confirm every `data` value is a string.
6. Confirm the expected entity ID is present and non-empty.
7. Test tapping while the app is foregrounded, backgrounded, and terminated.
8. Confirm the Flutter log contains `[PUSH][TAP_RECEIVED]` with the expected route or ID.

If the notification appears but `[PUSH][TAP_RECEIVED]` is absent, verify that the
message was sent through FCM as a notification-plus-data message. If the tap log is
present but contains no route or entity ID, the backend payload is incomplete.

## 8. Minimum backend acceptance criteria

- Status-bar taps deliver the same navigation data in Android and iOS.
- Reel/post taps include `Real_Post_id` and open the exact content.
- Live taps include `SocialMedia_Live_id` and open the exact live session.
- Chat taps include `Conversation_id` and `otherUserId` for direct messages.
- Pending actions contain the exact supported `actionType` and `actionStatus` values.
- Every push has a matching persisted Notification row.
- Multicast failures are recorded and invalid tokens are cleaned up.
