# Backend Action Request: Live Join, Co-host Promotion, Leave, and End Synchronization

## Purpose

Please implement and verify the backend changes in this document. The mobile
team needs a completed verification report from the backend team before further
client-side changes are made.

This request is based on a real staging test where:

- Numeric live ID: `480`
- Canonical/Mongo live ID: `6a5e1028477adc07f18269e3`
- Agora channel: `roy_9315391681_ioqyrh`
- The client emitted `live:join` and received `live:stats`.
- The client did not receive a Socket.IO acknowledgement for `live:join`.
- The client remained in `LiveSessionStatus.starting`.

## Observed Client Evidence

```text
[LIVE_SOCKET][JOIN_SEND] liveId=480 type=int
[LIVE_SOCKET][RAW_EVENT] event=live:stats ...
[LIVE_VIEWER][SESSION_STATUS_CHANGED] status=LiveSessionStatus.starting
```

Missing evidence:

```text
[LIVE_SOCKET][JOIN_ACK]
```

This indicates that the socket is likely being added to a room, because it
receives stats, but the backend is not invoking the Socket.IO acknowledgement
callback expected by the mobile client.

## Required Backend Changes

### 1. Acknowledge `live:join`

Client event:

```text
live:join
```

Supported input forms:

```json
{"liveId": 480}
```

```json
{"liveId": "6a5e1028477adc07f18269e3"}
```

The backend handler must accept a Socket.IO acknowledgement callback and invoke
it on every success or failure path.

Required success acknowledgement:

```json
{
  "success": true,
  "code": "LIVE_JOINED",
  "message": "Joined live",
  "data": {
    "liveId": "6a5e1028477adc07f18269e3",
    "socialMediaLiveId": 480,
    "status": "active",
    "version": 12
  }
}
```

Required ended-live acknowledgement:

```json
{
  "success": false,
  "code": "LIVE_ENDED",
  "message": "Live has ended",
  "data": {
    "liveId": "6a5e1028477adc07f18269e3",
    "socialMediaLiveId": 480,
    "status": "ended",
    "version": 18
  }
}
```

Do not leave the acknowledgement callback unresolved. The mobile client waits a
maximum of five seconds.

### 2. Resolve Both Live IDs to One Canonical Socket Room

Numeric ID `480` and Mongo ID `6a5e1028477adc07f18269e3` must resolve to the
same live record and the same Socket.IO room.

This canonical-room resolution must be applied consistently to:

- `live:join`
- `live:leave`
- `live:stats`
- `live:session-snapshot`
- `live:guest-request-received`
- `live:guest-request-accepted`
- `live:guest-request-rejected`
- `live:cohost-joined`
- `live:cohost-left`
- `live:cohost-removed`
- `live:cohost-media-state`
- `live:participants-snapshot`
- `live:ended`

Do not create separate rooms for the numeric and Mongo identifiers.

Recommended internal room key:

```text
live:{canonicalMongoId}
```

Every outgoing event must contain both identifiers.

### 3. Deliver Co-host Acceptance to the Selected User

When the host accepts a guest/co-host request, emit:

```text
live:guest-request-accepted
```

Required payload:

```json
{
  "liveId": "6a5e1028477adc07f18269e3",
  "socialMediaLiveId": 480,
  "userId": "accepted-user-id",
  "seatIndex": 1,
  "acceptedBy": "host-user-id",
  "acceptedAt": "2026-07-20T12:00:00.000Z",
  "version": 13
}
```

Requirements:

1. Send the event directly to every active socket belonging to the accepted
   user.
2. Also broadcast it to the canonical live room if room synchronization needs
   it.
3. Authenticate the host before accepting the request.
4. Do not issue a broadcaster/co-host token if the live is not active.
5. Return a success response from the REST acceptance API only after the state
   is saved and the socket event is queued.

The mobile team must see this sequence:

```text
[LIVE_ACCEPT_VIEWER][EVENT_RECEIVED]
[LIVE_COHOST][PROMOTION_ENTERED]
[LIVE_COHOST][PROMOTION_SUCCESS]
```

### 4. Acknowledge and Broadcast `live:cohost-joined`

After the accepted user obtains an RTC broadcaster token, the client emits:

```text
live:cohost-joined
```

Backend requirements:

1. Authenticate the socket user.
2. Confirm that the user was accepted and the live is active.
3. Upsert the participant by `(canonicalLiveId, userId)`.
4. Broadcast `live:cohost-joined` to the canonical room.
5. Invoke the sender acknowledgement callback.

Required acknowledgement:

```json
{
  "success": true,
  "code": "COHOST_JOINED",
  "data": {
    "liveId": "6a5e1028477adc07f18269e3",
    "socialMediaLiveId": 480,
    "userId": "cohost-user-id",
    "agoraUid": 2002,
    "seatIndex": 1,
    "version": 14
  }
}
```

### 5. Make Co-host Leave Idempotent

The client may notify leave through REST and socket during compatibility rollout.
Both paths must resolve to one idempotent backend operation.

REST endpoint currently used:

```http
POST /social/api/v2/SocialMedia_Live/guests/leave/{liveId}
Authorization: Bearer <cohost-token>
```

Socket event:

```text
live:cohost-left
```

Required broadcast:

```json
{
  "liveId": "6a5e1028477adc07f18269e3",
  "socialMediaLiveId": 480,
  "userId": "cohost-user-id",
  "leftAt": "2026-07-20T12:05:00.000Z",
  "version": 15
}
```

Duplicate REST/socket notifications must not fail and must not produce duplicate
logical participants or inconsistent participant counts.

### 6. Broadcast Authoritative `live:ended`

Existing host request:

```http
DELETE /social/api/v2/SocialMedia_Live/delete/{socialMediaLiveId}
Authorization: Bearer <host-token>
```

When the authenticated host ends the live, the backend must:

1. Resolve the supplied ID to the canonical live record.
2. Persist `status=ended`, `endedAt`, and `endedBy`.
3. Stop/finalize recording and external media pushes.
4. Mark all viewers and co-hosts inactive.
5. Broadcast `live:ended` to every socket in the canonical room.
6. Prevent new joins and new RTC broadcaster/co-host tokens.
7. Return HTTP success only after terminal state is persisted and the event is
   queued.

Required event:

```text
live:ended
```

Required payload:

```json
{
  "liveId": "6a5e1028477adc07f18269e3",
  "socialMediaLiveId": 480,
  "status": "ended",
  "endedBy": "host-user-id",
  "endedAt": "2026-07-20T12:10:00.000Z",
  "duration": "00:08:42",
  "version": 18,
  "recording": {
    "recordingId": "recording-id",
    "status": "processing"
  }
}
```

Important: `recording.status=processing` must not change the live status. The
live session remains `ended` while recording processing continues separately.

### 7. Return Authoritative Session Snapshot

Immediately after `live:join` and after every reconnect, emit:

```text
live:session-snapshot
```

Payload:

```json
{
  "liveId": "6a5e1028477adc07f18269e3",
  "socialMediaLiveId": 480,
  "status": "active",
  "startedAt": "2026-07-20T11:50:00.000Z",
  "pausedAt": null,
  "endedAt": null,
  "duration": "00:05:12",
  "version": 12,
  "participants": []
}
```

If the live ended while the client was disconnected, reject `live:join` with
`LIVE_ENDED` or return a snapshot with `status=ended`. Never return `active` from
stale room membership.

### 8. Reject Operations After End

After terminal state is persisted, reject the following with stable code
`LIVE_ENDED`:

- Viewer join
- Guest/co-host request
- Guest acceptance
- Co-host token generation or renewal
- Comment
- Like
- Gift
- Media-state update

The host DELETE operation must be idempotent. Repeating it should return the same
successful terminal result rather than an error.

## Required Backend Logging

For each relevant operation, record:

- Correlation/request ID
- Socket ID
- Authenticated user ID
- Canonical live ID
- Numeric live ID
- Canonical room name
- Previous and next status
- Event name
- Event version
- Number of recipient sockets
- Acknowledgement result
- Error code and stack trace when applicable

A terminal broadcast with zero recipients while active participants exist must
be logged as an error.

## Required Backend Verification Tests

Please execute all tests in staging.

### Test A: Join acknowledgement

1. Join using numeric ID.
2. Confirm acknowledgement arrives within one second.
3. Join using Mongo ID.
4. Confirm both sockets resolve to the same room.

### Test B: Co-host acceptance and promotion

1. Viewer joins the live.
2. Host accepts that viewer.
3. Verify the selected user's sockets receive `live:guest-request-accepted`.
4. Verify the co-host token endpoint succeeds.
5. Verify `live:cohost-joined` is stored, broadcast, and acknowledged.

### Test C: Host ends with two co-hosts and one viewer

1. Host starts a live.
2. Two co-hosts join and publish audio/video.
3. One viewer joins.
4. Host calls DELETE.
5. Verify database status is `ended` before the HTTP response.
6. Verify all four participant devices receive `live:ended`.
7. Verify recipient count in backend logs.
8. Verify new joins and token requests return `LIVE_ENDED`.

### Test D: Numeric/Mongo compatibility

1. Join one socket using the numeric ID.
2. Join another socket using the Mongo ID.
3. End using the numeric DELETE endpoint.
4. Verify both sockets receive the same canonical terminal event.

### Test E: Reconnect after end

1. Disconnect a co-host socket.
2. End the live.
3. Reconnect the co-host.
4. Verify it receives terminal state and cannot obtain/renew a broadcaster token.

### Test F: Co-host leave

1. Join as co-host.
2. Call the REST leave endpoint and socket leave event.
3. Verify the operation is idempotent.
4. Verify one logical `live:cohost-left` transition.
5. Verify the participant is absent from the next snapshot.

## Verification Report Required From Backend Team

Please return a completed copy of the following report. Do not respond only with
“fixed” or “working.” Include staging evidence.

### Environment

```text
Environment:
Backend branch/commit:
Deployment/build ID:
Deployment timestamp:
Socket server version/instance:
Database used:
Test date and timezone:
Backend engineer:
```

### Identifier and Room Resolution

```text
Numeric live ID tested:
Mongo/canonical live ID tested:
Resolved canonical room name:
Proof that both IDs joined the same room:
```

### Event/Endpoint Results

| Requirement | Pass/Fail | Measured result | Evidence/log reference |
|---|---|---|---|
| `live:join` acknowledged within 1 second |  |  |  |
| Numeric/Mongo IDs resolve to one room |  |  |  |
| `live:session-snapshot` sent after join |  |  |  |
| Accepted user receives `live:guest-request-accepted` |  |  |  |
| `live:cohost-joined` acknowledged and broadcast |  |  |  |
| Co-host leave is idempotent |  |  |  |
| DELETE persists `ended` before response |  |  |  |
| Every participant receives `live:ended` |  |  |  |
| Reconnect after end returns terminal state |  |  |  |
| Co-host tokens rejected after end |  |  |  |
| Duplicate DELETE returns terminal success |  |  |  |

### Exact Payloads Returned by Staging

Please include sanitized copies of:

```text
1. live:join request and acknowledgement
2. live:session-snapshot
3. live:guest-request-accepted
4. live:cohost-joined request, acknowledgement, and broadcast
5. live:cohost-left broadcast
6. DELETE response
7. live:ended broadcast
8. LIVE_ENDED rejection after termination
```

### Recipient Evidence for End Test

```text
Host socket ID and event timestamp:
Co-host 1 socket ID and event timestamp:
Co-host 2 socket ID and event timestamp:
Viewer socket ID and event timestamp:
Backend-reported room recipient count:
Database endedAt timestamp:
DELETE response timestamp:
```

### Failure Details

For every failed or partially passing test, provide:

```text
Requirement/test:
Observed behavior:
Expected behavior:
Relevant logs:
Root cause:
Planned fix:
Owner:
Expected delivery date:
```

### Backend Confirmation

```text
We confirm that the database state is authoritative for live status: Yes/No
We confirm numeric and Mongo IDs resolve to one room: Yes/No
We confirm every client-originated mutation is acknowledged: Yes/No
We confirm live:ended reaches host, co-hosts, and viewers: Yes/No
We confirm co-host token issuance stops after end: Yes/No
We confirm all six verification tests passed: Yes/No

Backend engineer name:
Date:
```

## Mobile Team Retest Criteria

After receiving the completed backend report, the mobile team will verify this
same-device sequence:

```text
[LIVE_SOCKET][JOIN_ACK]
[LIVE_ACCEPT_VIEWER][EVENT_RECEIVED]
[LIVE_COHOST][PROMOTION_ENTERED]
[LIVE_COHOST][PROMOTION_SUCCESS]
[LIVE_SOCKET][ENDED_RAW]
[LIVE_SESSION][STATUS_TERMINAL]
[LIVE_VIEWER][SESSION_STATUS_CHANGED] status=LiveSessionStatus.ended
[LIVE_RTC][TERMINAL_END]
[LIVE_RTC][LEAVE_START] enginePresent=true role=coHost joined=true
[LIVE_RTC][LEAVE_COMPLETE]
```

For inbox-invited co-hosts, the terminal sequence is:

```text
[LIVE_SESSION][STATUS_TERMINAL]
[LIVE_COHOST_PAGE][TERMINAL_RECEIVED]
LiveStreamingService: RTC media torn down
[LIVE_COHOST_PAGE][RTC_TEARDOWN_COMPLETE]
```

Backend verification is considered incomplete until the requested report and
staging payload evidence are returned.
