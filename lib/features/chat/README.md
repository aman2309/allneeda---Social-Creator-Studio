# Chat feature

The Flutter chat feature integrates with chat-service v2.

## Structure

- `data/` owns REST, Socket.IO, models, and the repository implementation.
- `domain/` owns chat entities, the repository contract, and focused use cases.
- `presentation/providers/` owns race-safe UI state for conversation lists,
  history, sending, typing, read state, and reconnection.
- `presentation/pages/` owns every social chat screen.
- `presentation/widgets/` owns reusable chat UI such as cached profile images
  with an initials fallback.

## Service configuration

- REST base: `https://api-dev.allneeda.com/chat/api/v2/chat`
- Socket.IO URL/namespace: `https://api-dev.allneeda.com/chat`
- Socket.IO path: `/socket.io/chat`
- Authentication: the stored access token is added as
  `Authorization: Bearer <token>` for REST and `auth.token` for Socket.IO.

The values are centralized in `AppConstants`. Local development uses the chat
service on port 3004.

## Data flow

- The inbox is loaded with `GET /conversations`.
- Search uses the same endpoint's `search` query.
- History is loaded with `GET /messages/:Conversation_id`.
- Opening a chat joins `conversation:<id>` through `conversation:join`.
- Sending prefers the acknowledged `message:send` socket event and falls back
  to `POST /messages` when the socket is unavailable.
- Read state uses `message:read`, with `PATCH /messages/:id/read` as fallback.
- Attachments are uploaded through the app's shared upload service first; only
  the returned public URL is sent to chat-service.

## Real-time events

The provider consumes:

- `message:new`
- `conversation:updated`
- `message:typing`
- `message:read:ack`
- `message:deleted`
- `conversation:deleted`

Message IDs are de-duplicated because REST sends can also be echoed over the
socket. Conversation rooms are rejoined after reconnect.

Conversation search ignores stale responses, history and inbox loading are
tracked separately, and live messages are merged with in-flight history
responses so new messages are not lost.

## Identifier rules

Use numeric `Conversation_id` and `Message_id` throughout Flutter. Mongo `_id`
values are not used for message routes or socket payloads.
