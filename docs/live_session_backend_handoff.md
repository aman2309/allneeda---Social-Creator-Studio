# Live Session Synchronization — Backend Implementation Requirements

## Purpose

This document is the backend implementation contract required to keep the host,
co-hosts, and viewers synchronized during a live session. It specifically covers:

- Ending a live for every connected participant.
- Co-host join and leave synchronization.
- Reconnection and authoritative session state.
- Preventing co-hosts from continuing to publish after the host ends the live.

The mobile client uses Socket.IO namespace `/live`, Socket.IO path
`/social/socket.io/social-media`, and joins a live room using `live:join`.

## Priority 0: Authoritative Live End

### Existing mobile request

```http
DELETE /social/api/v2/SocialMedia_Live/delete/{socialMediaLiveId}
Authorization: Bearer <host-token>
```

`socialMediaLiveId` is currently the numeric database ID. The live record also has
a Mongo/document ID. The backend must resolve both IDs to one canonical live and
one canonical socket room.

### Required transaction/order

When the authenticated host calls the endpoint, the backend must perform these
operations atomically or in this exact order:

1. Verify that the requester is the host/owner.
2. Resolve the supplied ID to the canonical live record.
3. If already ended, return the existing terminal result successfully
   (idempotency).
4. Set the live status to `ended` and persist `endedAt` and `endedBy`.
5. Stop/finalize cloud recording and external media pushes as applicable.
6. Mark all active viewers/co-hosts as left or disconnected.
7. Broadcast `live:ended` to the room containing the host, every co-host, and
   every viewer.
8. Prevent new viewer/co-host tokens and new room joins for this live.
9. Return HTTP success only after the terminal state is persisted and the socket
   broadcast has been queued successfully.

Do not treat the host disconnecting from Agora/Ant Media as the live-end signal.
RTC membership and application session state are separate concerns.

### Required successful response

```json
{
  "success": true,
  "message": "Live ended",
  "data": {
    "liveId": "canonical-live-id",
    "socialMediaLiveId": 12345,
    "status": "ended",
    "endedBy": "host-user-id",
    "endedAt": "2026-07-20T12:30:00.000Z",
    "version": 18,
    "recording": {
      "recordingId": "optional-recording-id",
      "status": "processing"
    }
  }
}
```

The endpoint should return `200` for both the first successful request and an
idempotent repeated request. Do not return success while the database live status
is still active.

### Required `live:ended` broadcast

Event name:

```text
live:ended
```

Payload:

```json
{
  "liveId": "canonical-live-id",
  "socialMediaLiveId": 12345,
  "status": "ended",
  "endedBy": "host-user-id",
  "endedAt": "2026-07-20T12:30:00.000Z",
  "duration": "00:08:42",
  "version": 18,
  "recording": {
    "recordingId": "optional-recording-id",
    "status": "processing"
  }
}
```

Rules:

- Broadcast to all sockets in the canonical live room, including multiple
  devices belonging to the same user.
- `liveId` must always use the same canonical value used by socket snapshots and
  participant events.
- Always include `socialMediaLiveId` so older/numeric-ID clients can reconcile
  the event.
- Recording status must not replace the live status. The live remains `ended`
  even while recording status is `processing`.
- Emit only after the terminal state is persisted.

## Canonical Room and ID Resolution

The client may currently send either identifier:

```json
{"liveId": 12345}
```

or:

```json
{"liveId": "mongo-or-canonical-live-id"}
```

For every live socket operation, the backend must resolve either identifier to
the same canonical room key. Never create one room for the numeric ID and another
room for the Mongo ID.

The `live:join` acknowledgement must return both identifiers:

```json
{
  "success": true,
  "message": "Joined live",
  "data": {
    "liveId": "canonical-live-id",
    "socialMediaLiveId": 12345,
    "status": "active",
    "version": 12
  }
}
```

If the live is terminal, `live:join` must not add the socket to an active room:

```json
{
  "success": false,
  "code": "LIVE_ENDED",
  "message": "Live has ended",
  "data": {
    "liveId": "canonical-live-id",
    "socialMediaLiveId": 12345,
    "status": "ended",
    "version": 18
  }
}
```

## Session Snapshot and Reconnection

Immediately after a successful `live:join`, and after every socket reconnect,
emit `live:session-snapshot` to that socket.

```json
{
  "liveId": "canonical-live-id",
  "socialMediaLiveId": 12345,
  "status": "active",
  "startedAt": "2026-07-20T12:20:00.000Z",
  "pausedAt": null,
  "endedAt": null,
  "duration": "00:05:12",
  "version": 12,
  "participants": []
}
```

Allowed session statuses:

- `preparing`
- `active`
- `paused`
- `ending`
- `ended`
- `failed`

If the session ended while a client was disconnected, either reject `live:join`
with `LIVE_ENDED` or send a snapshot with `status: ended`. Never send `active`
based only on stale socket-room membership.

Every session mutation must increment the monotonic `version` value. A reconnect
snapshot is authoritative over locally cached state.

## Co-host Join

Event accepted from an authenticated co-host client:

```text
live:cohost-joined
```

Payload:

```json
{
  "liveId": "canonical-live-id",
  "userId": "cohost-user-id",
  "agoraUid": 2002,
  "seatIndex": 1,
  "role": "coHost",
  "firstName": "Jane",
  "lastName": "Doe",
  "userImage": "https://...",
  "microphoneMuted": false,
  "cameraEnabled": true
}
```

Backend requirements:

1. Authenticate the socket user; do not trust `userId` from the payload alone.
2. Verify that the host accepted/invited that user and the live is active.
3. Resolve the live ID to the canonical room.
4. Upsert the participant idempotently by `(liveId, userId)`.
5. Broadcast `live:cohost-joined` to the room.
6. Acknowledge the sender.

Required acknowledgement:

```json
{
  "success": true,
  "code": "COHOST_JOINED",
  "data": {
    "liveId": "canonical-live-id",
    "socialMediaLiveId": 12345,
    "userId": "cohost-user-id",
    "version": 13
  }
}
```

Reject with a stable code such as `LIVE_ENDED`, `NOT_ACCEPTED`, `SEAT_TAKEN`, or
`UNAUTHORIZED`. Do not issue an RTC broadcaster token if the live is terminal.

## Co-host Leave

The existing REST leave endpoint and socket event must produce identical state:

```http
POST /social/api/v2/SocialMedia_Live/guests/leave/{liveId}
```

```text
live:cohost-left
```

Payload:

```json
{
  "liveId": "canonical-live-id",
  "userId": "cohost-user-id"
}
```

For either input path, the backend must:

1. Derive the leaving user from authentication.
2. Mark/remove that participant idempotently.
3. Revoke or invalidate any renewable co-host broadcaster authorization.
4. Broadcast `live:cohost-left` exactly once logically. Duplicate REST/socket
   notifications must remain safe and may return success without rebroadcasting.
5. Return/acknowledge success with the canonical IDs and new session version.

Broadcast payload:

```json
{
  "liveId": "canonical-live-id",
  "socialMediaLiveId": 12345,
  "userId": "cohost-user-id",
  "leftAt": "2026-07-20T12:28:00.000Z",
  "version": 17
}
```

The same requirements apply to host removal using `live:cohost-removed`, with
both the removed client and the remaining room receiving the event.

## Participant Snapshot

After join/reconnect and whenever participant state may be uncertain, emit:

```text
live:participants-snapshot
```

It must contain only currently active host/co-host participants. A participant
that left, was removed, disconnected beyond the grace period, or belongs to an
ended live must not remain in the snapshot.

## Disconnect and Ghost Cleanup

- Track socket presence separately from RTC presence.
- If a co-host disconnects unexpectedly, allow a short grace period, then mark
  them left and broadcast `live:cohost-left` unless they reconnect.
- If the host disconnects unexpectedly, allow a documented grace period (30
  seconds recommended). If the host does not reconnect, end the live using the
  same authoritative end transaction and broadcast `live:ended`.
- Once ended, reject comments, gifts, likes, co-host requests, co-host tokens,
  and media-state mutations with `LIVE_ENDED`.

## Delivery and Reliability Requirements

- Use Socket.IO acknowledgements for client-originated state mutations.
- State mutations must be idempotent.
- Persist state before broadcasting it.
- Include `liveId`, `socialMediaLiveId`, and `version` in every session and
  participant event.
- Log the request ID/correlation ID, canonical live ID, numeric live ID, actor
  user ID, previous status, next status, room name, recipient socket count, and
  event version.
- A socket broadcast reporting zero recipients while active participants exist
  must be logged as an error.

## Backend Acceptance Tests

### Test 1: Host ends with two co-hosts and viewers

1. Host starts live.
2. Two co-hosts join and publish audio/video.
3. At least one viewer joins.
4. Host calls DELETE.
5. Assert database status is `ended` before response.
6. Assert every connected socket receives one logical `live:ended` event.
7. Assert new `live:join` and co-host token requests return `LIVE_ENDED`.
8. Assert participants are no longer active.

### Test 2: Duplicate end

Call DELETE twice. Both calls must return terminal success, only one logical state
transition should occur, and clients must remain ended.

### Test 3: Numeric/Mongo ID compatibility

Join one client using numeric ID and another using Mongo ID. End using the numeric
DELETE endpoint. Both clients must receive the same canonical `live:ended` event.

### Test 4: End during client disconnection

Disconnect a viewer/co-host socket, end the live, then reconnect. The reconnecting
client must receive/recover terminal state and must not rejoin RTC as a broadcaster.

### Test 5: Co-host leaves normally

Call the REST leave endpoint and/or emit `live:cohost-left`. All remaining clients
must remove that participant, and a reconnect snapshot must not contain them.

### Test 6: Host network loss

Disconnect the host without DELETE. After the configured grace period, assert the
backend performs the same terminal transition and broadcasts `live:ended`.

## Definition of Done

Backend work is complete when:

- Host DELETE always produces an authoritative, persisted terminal state.
- Every co-host and viewer receives or recovers that terminal state.
- Co-hosts cannot continue or renew broadcasting after the live ends.
- Numeric and Mongo identifiers resolve to one socket room.
- Join/leave/end operations are acknowledged and idempotent.
- All six acceptance tests pass in staging with three or more real devices.
