# Live Module — Backend Requirements

Identified during the Live Module review/fix pass (see chat/PR for full context). Everything else requested in that review works correctly against the current API surface and required no backend changes — this is the one genuine gap found.

## 1. Persist "liked by me" status for a live session

**Feature:** Like button filled-heart state (outline → filled, stays filled).

**Current limitation:** There is no field anywhere in the live/session payloads (`SocialMedia_Live` details, live stats, etc.) indicating whether the current user has already liked/hearted this specific live session. The client can only track "liked" for the lifetime of the current `CommentManager` instance (i.e. for as long as the user stays in that live screen without the app being killed). If the app is killed and relaunched into a still-ongoing live the user already liked, or the same live is reopened in a later session, the heart icon shows as unfilled even though the user already liked it — the client has no source of truth to seed from.

**Why backend support is necessary:** The client cannot reconstruct historical "did this user already like this live" state from data it doesn't have. Faking it (e.g. assuming false, or inferring from local chat history) would misrepresent the user's real like state, which the review explicitly requires avoiding.

**Required endpoint/socket/model change:** Add an `isLikedByMe` (or similarly named) boolean to whichever endpoint the client already calls when opening/joining a live (e.g. the `SocialMedia_Live` "get by id" / join response), computed server-side from the like records for `(SocialMedia_Live_id, current user)`.

**Suggested request:** No new endpoint required — extend the existing live-details/join response for the authenticated request already being made (send `SocialMedia_Live_id` + the authenticated user context that's already part of that call).

**Suggested response (additive field):**
```json
{
  "SocialMedia_Live_id": 123,
  "...": "...",
  "isLikedByMe": true
}
```

**Relevant IDs/fields:** `SocialMedia_Live_id`, authenticated user id (however the backend currently identifies the caller on this endpoint).

**Expected frontend behavior after integration:** `CommentManager.initializeForLive(...)` seeds `_isLikedByMe` from this field instead of defaulting to `false`, so the heart renders correctly filled immediately on load for a user who already liked the live in an earlier session.

**Priority:** Low. The feature works correctly for the common case (like within the current live session persists correctly, no fake/incorrect state is ever shown); this only affects re-entering an already-liked, still-ongoing live after an app restart.

## 2. Composite recording layout must mirror the live multi-guest grid

**Feature:** When a multi-person live (host + guests) is replayed as a saved video, the recording should show the same host/guest arrangement viewers saw during the live broadcast — not a single flat feed or an arbitrary Agora default layout.

**Current limitation:** Cloud recording is started by the client with no layout information at all:

```
POST /social/api/v2/SocialMedia_Live/{liveId}/recording/start
{ "channelName": "...", "hostAgoraUid": 12345, "mode": "composite" }
```

Whatever composition Agora produces from this call is fixed for the entire recording. The client has no further input once recording starts, and no way to influence it after the fact — by replay time the session is already a single flattened video file (played back client-side with a plain `VideoPlayerController`, see `RecordedLivePlayer`). This is purely a server-side/Agora Cloud Recording configuration gap; nothing in the Flutter app can fix it.

**Why backend support is necessary:** Agora's Cloud Recording service composites the final video server-side, before it ever reaches the client. The regions/layout used for that composite are set via Agora's Cloud Recording REST API (`start` and `updateLayout` calls), which only our backend talks to. The client only ever sees the finished file.

**Required change:** When starting cloud recording, and again every time a guest joins or leaves during the live (the backend already knows this in real time — it's the source of truth for `live:cohost-joined` / `live:cohost-left`), call Agora's Cloud Recording layout configuration with a custom layout (`mixedVideoLayout` = custom/region mode) using the region geometry below. This exactly mirrors the algorithm the app's own live grid uses today (`lib/features/live/presentation/widgets/multi_guest/adaptive_live_video_grid.dart`), so recording and live look identical.

**Layout selection rule:** Based only on the number of participants actually broadcasting (host + currently-joined guests) — call this `N`. Do **not** factor in the app's "open seat / invite" placeholder tiles; those are a live-viewer-only affordance with no video behind them and should never appear in a recording.

- `N == 1` (host only): host fills the whole canvas.
- `2 <= N <= 5`: **Rail-1** layout.
- `6 <= N <= 9`: **Rail-2** layout.
- `N == 10` (host + 9 guests, the current max): **Dual-host grid** layout.

Participant → region assignment order: host always first, then guests ordered by join order (oldest guest still on stage first) — same ordering the client uses (`role == host` sorts first, ties broken by ascending `seatIndex`).

All coordinates below are **fractions of the recording canvas (0.0–1.0)**, origin top-left, `(x, y, width, height)`. Confirm against your Agora Cloud Recording API version whether it expects fractional or pixel-based region coordinates (some versions differ) and convert accordingly — the geometry itself is what must match.

*Rail-1 (N = 2–5): host takes the left 62.5% of the canvas; the `N-1` guests stack in a single column on the right, each equal height.*

| N | Host region | Guest regions (top → bottom, each full rail width) |
|---|---|---|
| 2 | (0, 0, 0.625, 1.0) | G1: (0.625, 0, 0.375, 1.0) |
| 3 | (0, 0, 0.625, 1.0) | G1: (0.625, 0, 0.375, 0.5) · G2: (0.625, 0.5, 0.375, 0.5) |
| 4 | (0, 0, 0.625, 1.0) | G1–G3, each (0.625, i/3, 0.375, 1/3) for i = 0,1,2 |
| 5 | (0, 0, 0.625, 1.0) | G1–G4, each (0.625, i/4, 0.375, 0.25) for i = 0,1,2,3 |

*Rail-2 (N = 6–9): host takes the left 42.86% (3/7); guests fill the right 57.14% (4/7) in rows of 2 columns. If the guest count is odd, the last row's single tile spans the full rail width instead of half.*

| N | Guests (rows) | Row height | Column x (2-col rows) | Full-width row x |
|---|---|---|---|---|
| 6 | 5 → rows of 2,2,1 | 1/3 | 0.4286, 0.7143 | 0.4286 (width 0.5714) |
| 7 | 6 → rows of 2,2,2 | 1/3 | 0.4286, 0.7143 | — |
| 8 | 7 → rows of 2,2,2,1 | 1/4 | 0.4286, 0.7143 | 0.4286 (width 0.5714) |
| 9 | 8 → rows of 2,2,2,2 | 1/4 | 0.4286, 0.7143 | — |

Host region for all Rail-2 cases: `(0, 0, 0.4286, 1.0)`. Row `i` (0-indexed) has `y = i * rowHeight`; each 2-column cell is `(x, y, 0.2857, rowHeight)`.

*Dual-host grid (N = 10, the only case — host + 9 guests exactly fills it): host and the first guest sit side-by-side on top; the remaining 8 guests fill a fixed 4×2 grid below.*

| Tile | Region |
|---|---|
| Host | (0, 0, 0.5, 0.5556) |
| Guest 1 (promoted) | (0.5, 0, 0.5, 0.5556) |
| Guest 2 | (0, 0.5556, 0.25, 0.2222) |
| Guest 3 | (0.25, 0.5556, 0.25, 0.2222) |
| Guest 4 | (0.5, 0.5556, 0.25, 0.2222) |
| Guest 5 | (0.75, 0.5556, 0.25, 0.2222) |
| Guest 6 | (0, 0.7778, 0.25, 0.2222) |
| Guest 7 | (0.25, 0.7778, 0.25, 0.2222) |
| Guest 8 | (0.5, 0.7778, 0.25, 0.2222) |
| Guest 9 | (0.75, 0.7778, 0.25, 0.2222) |

Gaps between tiles are cosmetic-only (a few pixels in the app UI, well under 1% of screen size) — safe to omit or approximate with a 1% margin between regions; it will not be visually noticeable.

**Trigger points for calling Agora's `updateLayout`:**
1. On `recording/start`, using whatever `N` is true at that moment (usually `N = 1`, host only, since recording typically starts before guests join).
2. Every time a guest is added to or removed from the live (the same moments that currently fire `live:cohost-joined` / `live:cohost-left` to connected clients) — recompute `N` and push the matching layout.

Note: the host's guest-limit setting (`maxGuestSlots`, 0–9) does **not** affect this at all — it only controls how many guests are *allowed* to request to join, not how many are currently on stage. Layout is driven purely by the live `N`.

**Relevant IDs/fields:** `liveId`, Agora `channelName`, host's `agoraUid`, and the ordered list of currently-joined guest `agoraUid`s (already tracked server-side for `live:cohost-joined`/`live:cohost-left`).

**Expected frontend behavior after integration:** None required — `RecordedLivePlayer` already just plays back whatever video file `recording.playbackUrl` points to. Once the composite file itself has the correct layout baked in, replay will automatically look identical to what viewers saw live, with zero app changes.

**Priority:** Medium. Multi-guest replays currently play back with whatever default Agora layout was in effect (which may not visually distinguish guests correctly); this is a visual/product-parity gap, not a functional break.
