# Live Socket.IO Implementation

## Overview
This document describes the Socket.IO integration for real-time updates in the Live module. The system is receive-only for events like comments, likes, and gifts; sending these actions is handled via existing REST APIs.

## Verified Configuration
The following configuration has been verified using Postman and is implemented in the Flutter app:

- **Namespace URL**: `https://api-dev.allneeda.com/live`
- **Handshake Path**: `/social/socket.io/social-media`
- **Transport**: `websocket` (only)
- **Protocol Version**: v4 (Engine.IO)

## Implementation Details

### Connection URL Construction
The socket connection uses a dedicated origin builder (`AppConstants.liveSocketOrigin`) to avoid the "port 0" handshake bug. It strips trailing slashes and only includes a port if it is non-standard (not 80 or 443).

### Handshake Path
The `setPath` option is strictly set to `/social/socket.io/social-media`. This is required by the reverse proxy to correctly route the WebSocket connection to the social media service.

### Authentication
Authentication is handled via two mechanisms in the `OptionBuilder`:
1.  **Auth Payload**: `{'token': accessToken}` (Raw JWT)
2.  **Extra Headers**: `{'Authorization': 'Bearer $accessToken'}`

### Room Join Flow
1.  **Normalization**: The room ID (Live ID) is normalized to an `int` if it is a numeric string.
2.  **Queued Join**: If `joinLive` is called before the socket is connected, the room ID is stored in `_pendingJoinLiveId` and emitted automatically upon successful connection.
3.  **Acknowledgement**: The `live:join` event is emitted with an acknowledgement handler to verify successful server-side entry.

## Events Listened
- `live:stats`: Viewer count, duration, and gift goals.
- `live:comment`: New comments from host or viewers.
- `live:like`: Reactions/hearts.
- `live:gift`: Virtual gift transactions.
- `live:viewer-joined`: User entered the stream.
- `live:viewer-left`: User exited the stream.
- `live:viewer-muted`: User mute status changes.
- `live:ended`: The stream has been terminated by the host.

## Important Note
**Do not emit comments, likes, or gifts directly over Socket.IO.**
The Flutter app must continue to use the existing REST APIs for these "write" operations. The backend will broadcast the resulting events to the socket room upon successful database storage.
