# Backend Requirements for Multi-Guest Live Video

This document outlines the required API endpoints and Socket.IO events necessary to support multi-person split-screen live streaming.

## 1. REST API Requirements

### A. Atomic Guest Acceptance
**Endpoint:** `POST /social/api/v2/SocialMedia_Live/acceptUser/{liveMongoId}`
**Description:** Host accepts a pending join request.
**Request Body:**
```json
{
  "userId": "string (Mongo ID of the guest)"
}
```
**Required Action:** 
1. Verify host permissions.
2. Check live capacity (max 5 guests).
3. Update request status to "accepted".
4. **CRITICAL:** Emit targeted socket event `live:guest-request-accepted` to the guest (see Section 2.A).

### B. Broadcaster Token Generation
**Endpoint:** `POST /social/api/v2/SocialMedia_Live/{liveId}/cohost-token`
**Description:** Allows an accepted guest to fetch a token with **Publisher** privileges.
**Request Body:**
```json
{
  "userId": "string (Mongo ID)",
  "agoraUid": "number (optional hint)"
}
```
**Response Body:**
```json
{
  "success": true,
  "data": {
    "token": "string (Agora Broadcaster Token)",
    "uid": 2002,
    "channelName": "string",
    "role": "publisher"
  }
}
```

### C. Active Participant Snapshot
**Endpoint:** `GET /social/api/v2/SocialMedia_Live/participants/{liveId}`
**Description:** Returns the authoritative list of current broadcasters for reconciliation on app resume or socket reconnect.
**Response:**
```json
{
  "success": true,
  "participants": [
    {
      "userId": "host_id",
      "agoraUid": 1001,
      "role": "host",
      "seatIndex": 0,
      "firstName": "John",
      "lastName": "Doe",
      "userImage": "url",
      "microphoneMuted": false,
      "cameraEnabled": true
    },
    ...
  ]
}
```

---

## 2. Socket.IO Requirements

**Namespace:** `/live`
**Path:** `/social/socket.io/social-media`

### A. Acceptance Notification (Targeted)
**Event:** `live:guest-request-accepted`
**Emit Target:** Room `user_{userId}` or specific Socket ID.
**Payload:**
```json
{
  "liveId": "string (Mongo ID)",
  "socialMediaLiveId": 123,
  "userId": "string (Mongo ID of accepted guest)",
  "seatIndex": 1,
  "hostAgoraUid": 1001
}
```

### B. Co-Host Joined (Broadcast)
**Event:** `live:cohost-joined`
**Emit Target:** All users in room `live_{liveId}`.
**Payload:**
```json
{
  "liveId": "string",
  "userId": "string",
  "agoraUid": 2002,
  "seatIndex": 1,
  "role": "coHost",
  "firstName": "string",
  "lastName": "string",
  "userImage": "string",
  "microphoneMuted": false,
  "cameraEnabled": true
}
```

### C. Media State Sync (Broadcast)
**Event:** `live:cohost-media-state`
**Emit Target:** All users in room `live_{liveId}`.
**Payload:**
```json
{
  "liveId": "string",
  "userId": "string",
  "microphoneMuted": true,
  "cameraEnabled": false
}
```

### D. Authority Snapshot
**Event:** `live:participants-snapshot`
**Description:** Emitted by server immediately after a user joins a live room or on significant changes.
**Payload:** Same array structure as Section 1.C.

---

## 3. Business Rules
1. **Capacity:** Maximum 6 broadcasters total (1 host + 5 guests).
2. **Persistence:** Participant roles must persist through socket disconnects unless an explicit "leave" or "remove" API is called.
3. **Targeting:** Acceptance events MUST be targeted to the guest. Broadcasting an Agora publisher token to the entire room is a security violation.
