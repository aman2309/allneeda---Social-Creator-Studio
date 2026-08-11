# Allneeda Multi-Guest Live Video Architecture

## Overview
This document describes the implementation of multi-person video Live streaming in the Allneeda Social Live module using Agora RTC. It leverages a combination of REST APIs for authoritative state changes and Socket.IO for real-time signaling and UI synchronization.

## Live Session State Ownership
The `SocialMediaLiveProvider` is the authoritative source for the Live session state. It manages:
- **Session Status**: Tracked via `LiveSessionStatus` enum (preparing, active, paused, ended, etc.).
- **Live Clock**: Managed by `LiveSessionClock` to ensure synchronized duration across all clients.
- **Participant Registry**: Authoritative list of host and co-hosts, reconciled from Agora events, Socket metadata, and REST snapshots.
- **Viewer Count**: Real-time count synchronized via Socket events, with explicit initialization state to handle zero counts correctly.

## Session Pause and Resume
- **Trigger**: The host can pause/resume the Live via `SocialMediaLiveProvider.pauseLive()` / `resumeLive()`.
- **Signaling**: Backend emits `live:state-changed` socket event to all room members.
- **Host Behavior**: Mutes local audio/video publication and freezes UI timer.
- **Co-Host Behavior**: Automatically mutes local publication upon receiving the pause event, storing pre-pause media states to restore them on resume.
- **Viewer Behavior**: Shows "Live Paused" overlay and freezes UI timer.
- **Resume**: All broadcasters restore their individual pre-pause mic/camera states.

## Authoritative Timer
- The `LiveSessionClock` calculates duration based on `startedAt`, `pausedAt`, and `accumulatedPausedDuration`.
- Synchronized with `serverDuration` from socket `live:stats` events to prevent drift.
- Displayed via `LiveSessionTimer` widget to isolate rebuilds and ensure consistency.

## Viewer Count Synchronization
- Primary source: `live:viewer-joined` and `live:viewer-left` socket events.
- Reconciled with `live:stats` and REST `getLiveAudience` snapshots.
- Uses `int? _viewerCount` to distinguish between "uninitialized" and "zero viewers".

## Live End Terminal Cleanup
- Triggered by host action or `live:ended` socket event.
- `SocialMediaLiveProvider.handleLiveEnded()` performs idempotent cleanup:
  - Sets status to `ended`.
  - Stops local media publication.
  - Hides interactive UI (comment input, action buttons).
  - Closes keyboard and clears comment text.
  - Prevents further interactions via `sessionStatus.canInteract` guards.

## Host and Co-Host Reconnection
- **Host Offline**: If the host goes offline in Agora, viewers see a "reconnecting" state for a 10-second grace period before the Live is considered ended (or until confirmed by socket).
- **Socket Reconnect**: Auto-emits `live:join` and fetches `live:participants-snapshot` to restore UI grid and session state.

## Token Renewal
- Both `LiveStreamingService` (Host) and `LiveViewerRtcController` (Viewer/Co-Host) implement `onTokenPrivilegeWillExpire` and `onRequestToken`.
- Tokens are automatically refreshed via backend APIs without disconnecting the session.

## Participant Registry Ownership
- `SocialMediaLiveProvider` maintains the authoritative registry.
- `LiveViewerRtcController` and `LiveStreamingService` report transport-level events (Agora join/offline) to the provider.
- UI grid uses `Selector` to rebuild only when the participant list changes, ensuring stability during timer or viewer count updates.

## Socket Events (Namespace: `/live`)
- `live:join`: Sent by client to join a Live room.
- `live:state-changed`: Broadcast when session status (active/paused) changes.
- `live:ended`: Broadcast when host ends the session.
- `live:stats`: Periodic broadcast of viewer count and duration.
- `live:viewer-joined` / `live:viewer-left`: Real-time audience updates.
- `live:guest-request-received`: Notifies host of new requests.
- `live:guest-request-accepted`: Notifies target viewer of acceptance.
- `live:cohost-joined` / `live:cohost-left`: Metadata sync for broadcasters.
- `live:cohost-media-state`: Sync of mic/camera toggle states.
- `live:participants-snapshot`: Full state reconciliation for late joiners or reconnects.

## UI Grid & Capacity
- **Capacity**: Host-configurable via the "Invite guests" sheet (0-9 guest seats, i.e. up to 10 total broadcasters including the host). Enforced both in `SocialMediaLiveProvider.acceptGuestRequest` and in how many open "+Request" seats the grid shows.
- **Layout**: `AdaptiveLiveVideoGrid` supports 1 to 10 tiles with stable seat assignments.
- **Placeholders**: Shows connecting/reconnecting states for participants, plus empty "+Request" seats (viewer-only, no video) for any guest slots the host has opened but not yet filled.

## Live Replay and Recording
### Overview
The Live Replay feature allows hosts to save and publish their ended Live sessions as recorded videos. This transitions a Live session from an interactive real-time experience to a static video post.

### Live Recording Ownership
- **Client-Side**: Local MP4 recording is captured by the host's device using Agora's `MediaRecorder`. Recommended for single-host sessions.
- **Server-Side**: Cloud recording (Agora Cloud Recording) is required for multi-host sessions to ensure all participants are captured in the final composite replay.

### End Live and Replay Publication Flow
1. **Trigger**: Host taps "End Live".
2. **Confirmation**: Host confirms ending the Live.
3. **Session Termination**: Active Live ends for all participants immediately. `SocialMediaLiveProvider` transitions to `ended`.
4. **Recording Finalization**: 
   - Cloud recording is stopped via `recording/stop` API.
   - Local fallback recording (if used) is finalized on the host device.
5. **Publish Decision**: Host is presented with a dialog to "Post Replay" or "Discard".
6. **Publication**:
   - If "Post Replay" is selected: Mobile app uploads the local file or calls the backend `recording/publish` endpoint for the composite cloud recording.
   - If "Discard" is selected: Cloud/Local recording is discarded.

### Active Live versus Recorded Replay
The audience discovery list distinguishes between these using `LiveContentType`:
- **Active Live**: Standard Live streaming UI with real-time interactions (Agora RTC).
- **Recorded Replay**: Static video playback UI (Video Player) with interaction controls (comments, gifts) disabled.

### Replay Player Lifecycle
Recorded replays use the standard `VideoPlayerController`. They do NOT initialize Agora RTC or Socket Live rooms. This minimizes resource usage and ensures a smooth playback experience similar to Reels.

### Multi-Person Recording Implementation
- **Architecture**: Host and co-host Agora streams → Agora channel → Backend-controlled cloud recorder → Composite participant layout → Final server recording.
- **Layout Management**: Not yet implemented — today `recording/start` is called with no layout info (`channelName`, `hostAgoraUid`, `mode: composite` only), so the composite uses whatever Agora's default layout is, which does not match the 1-to-10 person adaptive grid shown to viewers. Full geometry spec + trigger points for fixing this are in [`LIVE_MODULE_BACKEND_REQUIREMENTS.md`](../LIVE_MODULE_BACKEND_REQUIREMENTS.md) §2.
- **Capabilities (once §2 is implemented)**: Replays of multi-person Lives will include synchronized audio and a split-screen video layout of all broadcasters, matching the live grid exactly.

### Failure Recovery
- If publication fails, the host can retry the upload.
- The backend should handle processing (transcoding) asynchronously and update the recording status to `published` once ready.

## Backend Requirements
... (existing content) ...
- Endpoints for `publishLiveReplay`, `discardLiveRecording`, and `getLiveRecordingStatus`.
- Support for `contentType` and `recording` metadata in the Live entity.

## Known Limitations
- UI is optimized for up to 6 simultaneous tiles; backend supports up to 20 broadcasters, but additional tiles will currently not be rendered.
- Mirror mode is enabled for local broadcaster preview only.
