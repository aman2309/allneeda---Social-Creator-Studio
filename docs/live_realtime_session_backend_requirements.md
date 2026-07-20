# Live Realtime Session Backend Requirements

To achieve full synchronization between host, co-hosts, and viewers, the backend must support the following socket events and logic.

## 1. Session State Events

### `live:state-changed` (Authoritative)
Emitted whenever the session status changes (e.g., paused, resumed).

**Payload Example:**
```json
{
  "liveId": "canonical-live-id",
  "status": "paused",
  "changedBy": "user-id",
  "pausedAt": "2026-07-19T10:30:00.000Z",
  "resumedAt": null,
  "duration": "00:02:25",
  "version": 12
}
```

### `live:ended`
Emitted when the host ends the Live session.

**Payload Example:**
```json
{
  "liveId": "canonical-live-id",
  "endedBy": "host-user-id",
  "endedAt": "2026-07-19T10:38:00.000Z",
  "duration": "00:08:00"
}
```

## 2. Reconnection & Snapshot

### `live:session-snapshot`
When a user joins a room (via `live:join` ack or a separate event immediately after), the backend should provide the current authoritative state.

**Payload Example:**
```json
{
  "liveId": "canonical-live-id",
  "status": "active",
  "duration": "00:05:12",
  "startedAt": "2026-07-19T10:20:00.000Z",
  "pausedAt": null,
  "version": 15,
  "participants": [
    {
      "userId": "host-id",
      "agoraUid": 1001,
      "role": "host",
      "seatIndex": 0,
      "firstName": "John",
      "lastName": "Doe",
      "userImage": "...",
      "cameraEnabled": true,
      "microphoneMuted": false
    }
  ]
}
```

## 3. Participant Media State

### `live:cohost-media-state`
Emitted when a co-host (or host) toggles their camera or microphone. This is separate from session-level pause.

**Payload Example:**
```json
{
  "liveId": "canonical-live-id",
  "userId": "user-id",
  "agoraUid": 2002,
  "cameraEnabled": false,
  "microphoneMuted": false,
  "updatedAt": "2026-07-19T10:35:00.000Z"
}
```

## 4. Logic Requirements

1. **Duration Authority**: The backend must track the live duration, freezing it when the session is paused and resuming it when active.
2. **Authorized Actions**: Only the host can pause/resume/end the complete session.
3. **Ghost Cleanup**: If a host disconnects without calling "End Live", the backend should allow a grace period (e.g., 30s) before automatically emitting `live:ended` and cleaning up the session.
4. **Idempotency**: Duplicate events should be handled gracefully by clients using the `version` field if provided.
