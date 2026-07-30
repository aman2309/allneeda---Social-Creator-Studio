# Chat Module: Backend Contract and Flutter Integration Guide

Audit date: 2026-07-30

## Flutter integration update — 2026-07-31

The backend delta dated 2026-07-30 is now integrated in Flutter:

- persistent `scope=self|everyone` message deletion with optimistic rollback;
- paginated in-conversation search with 350 ms debounce and result navigation;
- server-backed archive/lock state, archived inbox loading, mark-all-read, and
  self-only bulk inbox removal;
- per-message `clientRequestId` generation and reconciliation, reusing the same
  ID when a timed-out socket send falls back to REST;
- `message:delivered`, `message:read:ack`, and `message:reaction` provider
  subscriptions with sent/delivered/read tick state.

The group edit/admin/member/ownership/invite APIs are described by the delta as
already implemented in an earlier endpoint table, but that table is not part of
the supplied delta. Its exact deployed route and payload shapes are still
needed before the remaining group-management dependency notices can safely be
replaced; the proposal paths later in this document must not be treated as the
deployed contract.

This document records what the Flutter chat module already integrates, what is
currently local/UI-only, and the contracts required from the backend team.
Paths for missing features are proposed and can be renamed if the final
OpenAPI/Socket.IO specification uses an equivalent contract.

## 1. Existing integration

Current REST base:

```text
https://api-dev.allneeda.com/chat/api/v2/chat
```

Current Socket.IO configuration:

```text
Origin: https://api-dev.allneeda.com/chat
Path:   /socket.io/chat
Auth:   token plus Authorization: Bearer <token>
```

### Integrated REST endpoints

| Method | Path | Flutter usage |
|---|---|---|
| GET | `/conversations?page&limit&search` | Paginated inbox/search |
| GET | `/conversations?archived=true&page&limit&search` | Paginated archived inbox |
| POST | `/conversations/oneToOne` | Create or resolve a direct chat |
| POST | `/conversations/group` | Create a group |
| POST | `/conversations/group` with `conversationId` | Add members using the same create-group API |
| GET | `/messages/{conversationId}?page&limit` | Paginated message history |
| GET | `/messages/{conversationId}/search?q&page&limit` | Paginated in-chat search |
| POST | `/messages` | REST fallback for text/media messages |
| DELETE | `/messages/{messageId}?scope=self\|everyone` | Per-user delete or global unsend |
| PATCH | `/messages/{conversationId}/read` | Mark a conversation read |
| PATCH | `/conversations/{conversationId}/mute` | Mute/unmute |
| PATCH | `/conversations/{conversationId}/pin` | Pin/unpin |
| POST | `/conversations/{conversationId}/report` | Report conversation |
| PATCH | `/conversations/{conversationId}/archive` | Archive/unarchive |
| PATCH | `/conversations/{conversationId}/lock` | Lock/unlock |
| PATCH | `/conversations/read` | Mark selected/all conversations read |
| DELETE | `/conversations/bulk` | Remove selected chats from caller inbox |
| GET | `/users/search?q&page&limit` | Search users/group members |

### Integrated Socket.IO events

Client emits:

```text
conversation:join
conversation:leave
message:send
message:typing
message:read
```

Client receives:

```text
message:new
conversation:updated
message:typing
message:read:ack
message:deleted
conversation:deleted
```

`SocketService` now forwards `message:reaction` and `message:delivered` through
the data source, repository, and provider.

### Implemented Flutter behavior

- Direct and group conversation list with REST loading and Socket.IO updates.
- Conversation pagination with page size 20 and duplicate merging.
- Message-history pagination with page size 30, duplicate merging, and scroll
  position preservation when older messages are prepended.
- Direct conversation creation and group creation.
- Add-more-members flow using the same group endpoint with `conversationId`.
- Text, emoji, reply, forward, image, video, document, and voice message send.
- Socket send with REST fallback when the socket is unavailable.
- Voice recording, permission handling, upload, send, and playback.
- Image preview.
- Inline video initialization, playback, pause, progress, and fullscreen view.
- Group message avatar/member taps navigate to user profile.
- Typing events, room join/leave, mute, pin, report, and mark-read.
- List, suggestion, initial-history, and older-history shimmers.
- Firebase support-chat and the shared `guest_device` path are removed.

## 2. Common backend conventions

All protected requests:

```http
Authorization: Bearer <access-token>
Content-Type: application/json
X-Request-Id: <uuid>
```

Recommended success envelope:

```json
{
  "success": true,
  "message": "Optional message",
  "data": {},
  "meta": {
    "page": 1,
    "limit": 30,
    "total": 82,
    "hasNext": true,
    "nextCursor": null
  }
}
```

Recommended error envelope:

```json
{
  "success": false,
  "code": "CHAT_FORBIDDEN",
  "message": "Only a group admin can perform this action",
  "details": {
    "conversationId": 71
  },
  "requestId": "41e85c4a-8cec-4a98-8235-e8912b0d67ba"
}
```

Use `400` for malformed payloads, `401` for authentication, `403` for
membership/role failures, `404` for missing records, `409` for conflicts,
`413` for oversized media, `422` for validation, and `429` for rate limiting.

Every mutation and Socket.IO acknowledgement should accept a UUID
`clientRequestId`. Retrying the same ID must not create duplicate messages,
participants, reactions, or conversations. Use ISO 8601 UTC timestamps.

## 3. Canonical response models

### Conversation

```json
{
  "Conversation_id": 71,
  "type": "group",
  "isGroup": true,
  "groupName": "Product Team",
  "displayName": "Product Team",
  "displayImage": "https://cdn.allneeda.com/chat/groups/71.jpg",
  "createdBy": 12,
  "isOwner": true,
  "isAdmin": true,
  "isPinned": false,
  "isMuted": false,
  "isArchived": false,
  "isLocked": false,
  "unreadCount": 3,
  "lastMessage": {},
  "participants": [
    {
      "userId": 12,
      "role": "owner",
      "joinedAt": "2026-07-30T08:15:00.000Z",
      "profile": {
        "user_id": 12,
        "fullName": "Example User",
        "user_image": "https://cdn.allneeda.com/users/12.jpg"
      }
    }
  ],
  "created_at": "2026-07-30T08:15:00.000Z",
  "updated_at": "2026-07-30T08:20:00.000Z"
}
```

For direct chats, `displayName`, `displayImage`, participant role, unread count,
mute, pin, archive, and lock fields must be calculated for the authenticated
viewer.

### Message

```json
{
  "Message_id": 9081,
  "Conversation_id": 71,
  "clientRequestId": "2bd99942-4540-45a7-86ae-25e0a030946e",
  "senderId": 12,
  "type": "text",
  "text": "Hello",
  "mediaUrl": null,
  "thumbnailUrl": null,
  "mimeType": null,
  "mediaSize": null,
  "durationMs": null,
  "replyTo": 9064,
  "status": "sent",
  "deliveredAt": null,
  "readAt": null,
  "isDeleted": false,
  "deletedForMe": false,
  "reactions": [
    {
      "emoji": "❤️",
      "count": 2,
      "reactedByMe": true
    }
  ],
  "sender": {
    "user_id": 12,
    "fullName": "Example User",
    "user_image": "https://cdn.allneeda.com/users/12.jpg"
  },
  "created_at": "2026-07-30T08:20:00.000Z",
  "updated_at": "2026-07-30T08:20:00.000Z"
}
```

Required types are `text`, `emoji`, `image`, `video`, `audio`, `file`, and
`document`. Flutter currently also accepts `voice` and `voice_message`.

## 4. Required group APIs

### Edit group

```http
PATCH /conversations/{conversationId}/group
```

```json
{
  "name": "Updated Product Team",
  "avatarUrl": "https://cdn.allneeda.com/chat/groups/71-v2.jpg",
  "clientRequestId": "uuid"
}
```

Require owner/admin permission and at least one changed field. Return the full
updated conversation and emit:

```text
conversation:updated
```

```json
{
  "conversationId": 71,
  "changedFields": ["groupName", "displayImage"],
  "conversation": {}
}
```

### Add members using the existing create-group API

Flutter already sends:

```http
POST /conversations/group
```

```json
{
  "conversationId": 71,
  "name": "Product Team",
  "participantIds": [44, 45]
}
```

When `conversationId` is missing, create a group. When present, add only the
supplied users to the existing group. The operation must:

- require owner/admin authorization;
- be idempotent for users already in the group;
- preserve existing participants;
- reject blocked/deleted/ineligible users with a documented error code;
- return the complete updated conversation and participant list;
- notify current members with `conversation:updated`;
- notify new members so the conversation appears immediately.

Recommended response:

```json
{
  "success": true,
  "data": {
    "conversation": {},
    "addedParticipantIds": [44, 45],
    "alreadyPresentParticipantIds": []
  }
}
```

### Manage members and roles

```http
DELETE /conversations/{conversationId}/participants/{userId}
PATCH  /conversations/{conversationId}/participants/{userId}/role
```

```json
{
  "role": "admin",
  "clientRequestId": "uuid"
}
```

Roles: `member`, `admin`, `owner`. Ownership transfer must be atomic. Prevent
owner removal until ownership is transferred. Return the complete participant
list and emit `conversation:updated`.

### Leave, delete, and clear

```http
POST   /conversations/{conversationId}/leave
DELETE /conversations/{conversationId}
DELETE /conversations/{conversationId}/messages
```

Leaving removes only the authenticated user. If the owner leaves, accept a
`newOwnerId` or apply a documented deterministic transfer. Document whether
clear-history applies only to the caller or everyone.

The current Flutter leave action removes the item from local memory. It must be
changed to call the API first and remove locally only after success.

### Group invite link

```http
POST   /conversations/{conversationId}/invite-link
DELETE /conversations/{conversationId}/invite-link
POST   /conversations/join-by-link
```

Create request:

```json
{
  "expiresAt": "2026-08-06T08:20:00.000Z",
  "maxUses": 50
}
```

Join request:

```json
{
  "token": "opaque-single-purpose-token"
}
```

Use opaque, revocable, expiring tokens rather than raw conversation IDs.
Flutter can replace the current generic share text with the returned deep link.

## 5. Message actions

### Reactions

```http
PUT    /messages/{messageId}/reaction
DELETE /messages/{messageId}/reaction
```

Set/replace request:

```json
{
  "emoji": "❤️",
  "clientRequestId": "uuid"
}
```

Return aggregate reactions and emit:

```text
message:reaction
```

```json
{
  "conversationId": 71,
  "messageId": 9081,
  "userId": 12,
  "emoji": "❤️",
  "action": "set",
  "reactions": [
    {
      "emoji": "❤️",
      "count": 2
    }
  ],
  "updatedAt": "2026-07-30T08:22:00.000Z"
}
```

The reaction slider/local state remains in `social_chat_detail_page.dart`.
Flutter must expose `messageReactionStream` through `SocketDataSource` and
`ChatRepository`, add reactions to `ChatMessage`, and implement provider
optimistic update plus rollback.

### Delete for me/everyone

```http
DELETE /messages/{messageId}?scope=self
DELETE /messages/{messageId}?scope=everyone
```

`self` must persist the hidden state for that authenticated account/device set
without affecting other members. `everyone` requires sender/moderator
authorization and a documented time limit.

```json
{
  "success": true,
  "data": {
    "messageId": 9081,
    "conversationId": 71,
    "scope": "self",
    "deletedAt": "2026-07-30T08:24:00.000Z"
  }
}
```

Emit `message:deleted` for global deletion. Flutter currently keeps
**Delete for me** only in local session memory; replace it with an optimistic
provider call and rollback if the API fails.

### Delivery/read status

Message send acknowledgement must return the complete created message, or at
least `Message_id`, `clientRequestId`, `status`, and `created_at`.

Required events:

```text
message:delivered
message:read:ack
```

```json
{
  "conversationId": 71,
  "messageIds": [9081, 9082],
  "userId": 44,
  "status": "read",
  "at": "2026-07-30T08:25:00.000Z"
}
```

For groups, return recipient counts and define whether `read` means any or all
recipients. Flutter can then drive the existing tick from authoritative state.

### Search in conversation

```http
GET /messages/{conversationId}/search?q=invoice&limit=30&cursor=...
```

Return matching messages, surrounding context, and a cursor. Verify active
membership. The group Search control already opens chat detail with
`showSearchBar`; the detail page needs search UI state, debounce, result
navigation, repository/provider methods, and tests.

## 6. Conversation actions

```http
PATCH  /conversations/{conversationId}/archive
PATCH  /conversations/{conversationId}/lock
PATCH  /conversations/read
DELETE /conversations/bulk
```

Archive request:

```json
{
  "archived": true,
  "keepArchivedOnNewMessage": true
}
```

Bulk request:

```json
{
  "conversationIds": [71, 72],
  "clientRequestId": "uuid"
}
```

Clarify whether lock state is server-synchronized or encrypted device-only
metadata. Locked chats must not expose message previews through push
notifications. Existing Flutter locked/archive filters, biometric gate, edit
menus, selection state, and action bars can be connected to these APIs.

## 7. Media contract

The shared upload service must accept:

```text
image/jpeg, image/png, image/webp
video/mp4, video/quicktime
audio/mp4, audio/aac, audio/mpeg
application/pdf and approved document MIME types
```

Recommended upload response:

```json
{
  "success": true,
  "data": {
    "url": "https://cdn.allneeda.com/chat/media/file.m4a",
    "thumbnailUrl": null,
    "mimeType": "audio/mp4",
    "size": 184202,
    "durationMs": 12400,
    "width": null,
    "height": null
  }
}
```

Backend must document maximum sizes/durations, signed URL expiry, supported
codecs, malware scanning, authorization, thumbnail/transcoding lifecycle, and
cleanup of uploads that never become messages.

## 8. Support chat without Firebase

Firebase chat and `guest_device` are intentionally removed. A real support chat
requires:

```http
POST /support/conversations
GET  /support/conversations/{id}/messages?page&limit
POST /support/conversations/{id}/messages
POST /support/conversations/{id}/close
```

It also needs join/new-message/typing/read Socket.IO events, attachment upload,
server-issued guest session tokens, strict guest isolation, session expiry,
rate limiting, moderation, retention, and agent assignment/escalation state.
Until supplied, the former route opens Help & Support.

## 9. Chat preferences

Recommended preference endpoints:

```http
GET   /chat/preferences
PATCH /chat/preferences
GET   /conversations/{conversationId}/preferences
PATCH /conversations/{conversationId}/preferences
```

Cover notification previews/sound/vibration, read receipts, last-seen/online
visibility, group-invite permissions, auto-download, archive behavior, and
wallpaper sync if cross-device wallpaper is intended.

## 10. Flutter integration workflow

For every new REST feature:

1. Add the endpoint to `lib/core/network/api_endpoints.dart`.
2. Add the method to `ChatRemoteDataSource` and
   `ChatRemoteDataSourceImpl`.
3. Add the domain contract to `ChatRepository` and implement failure mapping in
   `ChatRepositoryImpl`.
4. Add/extend a use case.
5. Add loading, success, rollback, and error state to `ChatProvider`.
6. Replace the current local/dependency-notice widget callback.
7. Add data-source payload, repository failure, provider state, and widget
   interaction tests.

For every new Socket.IO event:

1. Register it in `SocketService`.
2. Expose a typed stream from `SocketDataSource`.
3. Forward the stream through `ChatRepository`.
4. Subscribe once in `ChatProvider`.
5. Deduplicate by server ID/client request ID and handle out-of-order events.
6. Rejoin active rooms after reconnect.
7. Test acknowledgement errors, reconnect, duplicate, and ordering behavior.

Backend delivery should include:

- OpenAPI specification and Socket.IO event catalogue;
- Postman collection;
- development, staging, and production origins/paths;
- test accounts for member/admin/owner/blocked cases;
- authorization matrix;
- media limits and supported codecs;
- rate limits and retry behavior;
- pagination ordering guarantees;
- sample direct/group/message payloads;
- database migration and backward-compatibility notes.

## 11. Readiness summary

The folder contains 21 presentation files: four main chat screens and seventeen
ancillary settings/contact screens. The inbox, chat detail,
create/add-member flow, and group info have real repository integration. Many
ancillary screens are UI-only or locally stateful.

The visible controls are intentionally retained. Until their contracts above
are delivered, reactions and delete-for-me are local-session behavior, group
edit/manage show dependency notices, group share uses generic text, group leave
removes only local state, and several settings/archive/lock actions are not
persisted.

The core flow is suitable for authenticated staging verification, but
production sign-off requires production URLs, live contract verification,
stable pagination metadata, media validation on Android/iOS, authoritative
delivery/read state, and backend persistence for the retained actions.
