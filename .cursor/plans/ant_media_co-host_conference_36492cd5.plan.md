---
name: Ant Media Co-Host Conference
overview: Switch the Ant Media live streaming from single-publish mode to conference mode, enabling host + co-host to share camera in the same room, and viewers to watch both feeds as a composite stream.
todos:
  - id: entity-model
    content: Add antmediaRoomId to SocialMediaLive entity and SocialMediaLiveModel (parse antmedia_roomId from JSON)
    status: completed
  - id: create-api
    content: Update createAntMediaLive() to generate roomId and send antmedia_roomId in POST body; store on LiveStreamingService
    status: completed
  - id: host-conference
    content: Switch host from AntMediaService.publish() to joinConference() in social_create_page.dart for both video and audio flows
    status: completed
  - id: host-ui
    content: Add split-screen UI on host page to show remote conference participants when co-host joins
    status: completed
  - id: invite-api
    content: Update _inviteFriendToLive() to send roomId and antmedia_roomId in addUser API body
    status: completed
  - id: cohost-join
    content: Update joinAsCohost() to detect Ant Media platform and use AntMediaService.joinConference() instead of Agora
    status: completed
  - id: cohost-navigation
    content: Update inbox _handleAcceptLive and social_create_page co-host init to handle Ant Media conference mode
    status: completed
  - id: viewer-roomid
    content: Update SocialLiveStreamsPage to pass antmediaRoomId as the stream ID for viewers watching conference streams
    status: completed
isProject: false
---

# Ant Media Conference Mode Co-Hosting

## Current State

- Host goes live via `AntMediaService.publish()` using `AntMediaType.Publish` (single stream, no room)
- Co-host flow only works for Agora (`LiveStreamingService.joinAsCohost()` joins an Agora channel)
- `AntMediaService.joinConference()` exists but is **not wired** to any UI flow
- Create API sends `platform: "antmedia"` and `antmedia_streamId` but no `antmedia_roomId`
- Viewer plays a single `streamId` via `AntMediaType.Play`

## Architecture Change

The core change is switching from **Publish mode** to **Conference mode** for Ant Media streams:

```mermaid
flowchart TD
    subgraph hostFlow [Host Flow]
        H1["Host taps Go Live"] --> H2["Generate streamId + roomId"]
        H2 --> H3["POST /create with antmedia_roomId"]
        H3 --> H4["AntMediaService.joinConference\n(publishes + plays room)"]
    end

    subgraph cohostFlow [Co-Host Flow]
        C1["Co-host accepts notification"] --> C2["GET /getById\n(returns antmedia_roomId)"]
        C2 --> C3["Generate own streamId"]
        C3 --> C4["AntMediaService.joinConference\n(same roomId, different streamId)"]
    end

    subgraph viewerFlow [Viewer Flow]
        V1["Viewer opens live"] --> V2["AntMediaService.play\n(streamId = roomId)"]
        V2 --> V3["Sees composite of\nhost + co-host"]
    end
```



- **Host**: `AntMediaType.Conference` — publishes own stream with `mainTrack: roomId` + plays room composite
- **Co-host**: Same — `AntMediaType.Conference` with a different streamId, same roomId
- **Viewer**: `AntMediaType.Play` with `streamId = roomId` — Ant Media SFU returns composite of all publishers in that room

---

## File Changes

### 1. Entity and Model — Add `antmediaRoomId`

`**[lib/features/social_media_live/domain/entities/social_media_live.dart](lib/features/social_media_live/domain/entities/social_media_live.dart)`**

- Add `final String? antmediaRoomId;` field
- Add to constructor, `props`

`**[lib/features/social_media_live/data/models/social_media_live_model.dart](lib/features/social_media_live/data/models/social_media_live_model.dart)`**

- Add `super.antmediaRoomId` to constructor
- Parse `json['antmedia_roomId']` in `fromJson()`

### 2. Create API — Send `antmedia_roomId`

`**[lib/core/services/live_streaming_service.dart](lib/core/services/live_streaming_service.dart)`** — `createAntMediaLive()` method (line ~399)

- Generate `roomId = 'room_${streamId}'` (matches backend pattern `room_26_timestamp`)
- Add `'antmedia_roomId': roomId` to the POST body
- Return `roomId` in the result record: `({int liveId, String mongoId, String antMediaStreamId, String antMediaRoomId})`
- Store `_currentAntMediaRoomId` on the service for later use by invite flow

### 3. Host Flow — Switch to Conference Mode

`**[lib/core/presentation/pages/social/posts/social_create_page.dart](lib/core/presentation/pages/social/posts/social_create_page.dart)`**

In `_startAntMediaLiveStreaming()` (line ~1370):

- Call `_antMediaService.joinConference()` instead of `_antMediaService.publish()`
- Pass the generated `roomId` and `streamId`
- Handle `onUpdateConferenceUser` callback to track remote participant streams
- Store remote streams in state for split-screen UI

In `_startAntMediaAudioLiveStreaming()` (line ~1684): Same pattern with `isAudioOnly: true`

**Host UI update** (line ~2788):

- When `_antMediaRemoteStreams` is not empty (co-host joined), switch from full-screen local preview to a split layout (local camera + remote cameras grid)
- Reuse the pattern from Agora multi-host (similar to how `remoteUids` is handled)

### 4. Invite Flow — Send `roomId` and `antmedia_roomId`

`**[lib/core/presentation/pages/social/posts/social_create_page.dart](lib/core/presentation/pages/social/posts/social_create_page.dart)`** — `_inviteFriendToLive()` (line ~1545)

- Add `'roomId'` and `'antmedia_roomId'` to the POST body when streaming via Ant Media:

```dart
data: {
  'userId': userMongoId,
  if (_provider.useAntMedia) ...{
    'roomId': _currentAntMediaRoomId,
    'antmedia_roomId': _currentAntMediaRoomId,
  },
},
```

### 5. Co-Host Flow — Ant Media Conference Join

`**[lib/core/services/live_streaming_service.dart](lib/core/services/live_streaming_service.dart)**` — `joinAsCohost()` (line ~595)

- After `getById`, check `liveData['platform']` for `"antmedia"`
- If Ant Media: extract `antmedia_roomId` from response, generate a co-host `streamId`, call `AntMediaService.joinConference(roomId: antmediaRoomId, streamId: cohostStreamId)`
- Add new fields to track: `_isAntMediaCohost`, `_currentAntMediaRoomId`
- Skip Agora token fetch and Agora channel join for Ant Media streams
- Return `true` on successful conference join

`**[lib/core/presentation/pages/social/inbox/social_inbox_page.dart](lib/core/presentation/pages/social/inbox/social_inbox_page.dart)**` — `_handleAcceptLive()` (line ~166)

- Pass `isAntMedia: true` flag in navigation extras when platform is `"antmedia"`
- Navigation extras: `{'cohost': true, 'liveMongoId': ..., 'isAudioOnly': ..., 'isAntMedia': true, 'antMediaRoomId': ...}`

`**[lib/core/presentation/pages/social/posts/social_create_page.dart](lib/core/presentation/pages/social/posts/social_create_page.dart)**` — co-host initState (line ~355)

- When `cohost=true` AND `isAntMedia=true`: set `_provider.setUseAntMedia(true)`, use Ant Media conference state instead of Agora

### 6. Viewer Flow — Play Room Composite

`**[lib/core/presentation/pages/social/explore/social_live_streams_page.dart](lib/core/presentation/pages/social/explore/social_live_streams_page.dart)**` (line ~246)

- Parse `antmediaRoomId` from `liveStream` model
- Pass `antMediaStreamId: antMediaRoomId ?? antMediaStreamId` to `LiveViewerWidget` — for conference streams, the viewer plays the roomId (which is the composite stream)

`**[lib/core/presentation/pages/social/widgets/ant_media_video_content.dart](lib/core/presentation/pages/social/widgets/ant_media_video_content.dart)**`

- No code changes needed — it already calls `_antMediaService.play(streamId: widget.streamId)`. The parent just passes the roomId as the streamId.

`**[lib/core/presentation/pages/social/widgets/ant_media_viewer_widget.dart](lib/core/presentation/pages/social/widgets/ant_media_viewer_widget.dart)**`

- Same — no changes needed, the caller passes the appropriate ID.

### 7. AntMediaService — Minor Adjustments

`**[lib/core/services/ant_media_service.dart](lib/core/services/ant_media_service.dart)**`

- In `publish()` method (line ~46): Pass `roomId` as `mainTrack` parameter in the delayed `publish()` call (currently sends empty string). This ensures even in Publish mode the stream is associated with the room.
- Actually, since we are switching host to use `joinConference()`, the existing `publish()` method may remain as-is for backward compatibility. The conference method already handles the room association via `AntMediaFlutter.connect()` with `AntMediaType.Conference`.

### 8. LiveStreamingService — Store Ant Media Room State

`**[lib/core/services/live_streaming_service.dart](lib/core/services/live_streaming_service.dart)**`

- Add fields: `String? _currentAntMediaRoomId`, `String? _currentAntMediaStreamId`, `bool _isAntMediaCohost = false`
- Expose getters: `antMediaRoomId`, `antMediaStreamId`, `isAntMediaCohost`
- In `createAntMediaLive()`: store `_currentAntMediaRoomId`
- In `joinAsCohost()`: store for Ant Media path
- In `reset()`/`stopStreaming()`: clear these fields

