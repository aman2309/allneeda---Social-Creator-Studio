# Live Composite Recording Backend Requirements

To support high-quality replays of multi-person Live sessions, the backend must implement a composite cloud recording solution (e.g., using Agora Cloud Recording).

## 1. Recording Lifecycle

### 1.1 Start Recording
The mobile app will request the backend to start recording after the host joins the channel.

**Endpoint:** `POST /social/api/v2/SocialMedia_Live/{liveId}/recording/start`

**Request Payload:**
```json
{
  "channelName": "string",
  "hostAgoraUid": 12345,
  "mode": "composite",
  "config": {
    "width": 720,
    "height": 1280,
    "fps": 30,
    "bitrate": 2000
  }
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "recordingId": "string",
    "status": "recording"
  }
}
```

### 1.2 Update Layout
Whenever a co-host joins or leaves, the backend must update the Agora Cloud Recording layout to reflect the new adaptive grid.

The backend should track the `seatIndex` of each participant to maintain stable positions in the composite video.

**Layout Rules:**
- **1 person:** Host full screen.
- **2 persons:** Vertical split (Host top, Co-host bottom).
- **3 persons:** Host top full-width, 2 Co-hosts bottom side-by-side.
- **4 persons:** 2x2 Grid.
- **5 persons:** Host top full-width, 4 Co-hosts in 2x2 grid below.
- **6 persons:** 2 columns x 3 rows grid.

### 1.3 Stop and Finalize
Triggered when the host ends the Live.

**Endpoint:** `POST /social/api/v2/SocialMedia_Live/{liveId}/recording/stop`

**Response:**
```json
{
  "success": true,
  "data": {
    "recordingId": "string",
    "status": "processing"
  }
}
```

## 2. Terminal Live-End Synchronization

The backend must ensure that when a Live ends, all participants (Host, Co-hosts, Audience) are notified and disconnected.

### 2.1 Broadcast `live:ended`
When the `DELETE /social/api/v2/SocialMedia_Live/{liveId}` endpoint is called, the backend must:
1. Mark the Live as ended in the database.
2. Stop cloud recording if active.
3. Emit a `live:ended` socket event to the room.

**Socket Event Payload:**
```json
{
  "liveId": "string",
  "status": "ended",
  "endedAt": "ISO8601-Timestamp",
  "recording": {
    "recordingId": "string",
    "status": "processing"
  }
}
```

## 3. Storage and Playback
Finalized recordings should be stored in S3/DigitalOcean Spaces.
The `playbackUrl` must be updated on the `SocialMedia_Live` record (or associated recording record) once processing is complete.
