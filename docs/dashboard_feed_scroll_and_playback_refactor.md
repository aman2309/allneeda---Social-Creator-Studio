# Dashboard feed scroll and playback refactor

## Why this change was needed

The dashboard is kept inside an `IndexedStack`, so moving to Profile should
hide Home without destroying it. Two navigation behaviors were defeating that
design:

1. A bottom-navigation URL update recreated `DashboardPage` with a new
   `GlobalKey`. This discarded its `PageController` and returned the feed to a
   new state.
2. Selecting Home called the dashboard's full refresh method. That method
   intentionally jumps to page zero and reloads page one, so the visible post
   and feed ordering could change after a Profile round trip.

Video decoding also continued while the vertical `PageView` was moving. Native
video textures, playback progress, and audio work competed with the scroll
animation and could cause dropped frames on lower-end devices.

## What changed

- Dashboard configuration updates now reuse the stable dashboard key. Ordinary
  bottom-tab changes no longer replace the dashboard state.
- Returning to Home resumes the existing dashboard instead of refreshing it.
  Explicit refresh flows (pull-to-refresh, post creation, and refresh tokens)
  still use the existing refresh methods.
- Returning from Profile preserves the selected dashboard category, current
  feed data, and `PageController` page. A second tap while Home is already
  visible still retains the existing "For Me" shortcut behavior.
- The feed pauses playback during an active vertical swipe and resumes the
  settled card when scrolling ends. Nested horizontal media carousels are
  ignored.
- The feed `PageView` has a stable page-storage identity as an additional guard
  for restoring its page within the retained dashboard state.
- Friend-provider updates no longer rebuild and remap the entire feed. Creator
  chips continue to listen directly for follow-state changes.
- Follow success is synchronized using both the creator's numeric and Mongo
  identifiers, keeping every visible post from that creator consistent.
- Per-reel diagnostic logging was removed from the dashboard build path to
  avoid repeated string formatting and console I/O while loading or scrolling.

## Functionality intentionally unchanged

- Pagination thresholds and API requests
- Pull-to-refresh behavior
- Refresh after creating content
- Likes, comments, saves, shares, and challenge interactions
- Horizontal media carousels
- Video prefetching, retry behavior, audio rules, and picture-in-picture

## Expected result

Vertical swipes perform less playback work and feel smoother. Navigating from a
feed post to Profile and back returns to the same post with the same feed order,
unless an explicit refresh action was requested.

## Verification checklist

1. Scroll several posts down, open Profile, then return Home.
2. Confirm the same post and dashboard category remain visible.
3. Swipe vertically through image, video, audio, and carousel posts.
4. Confirm only the settled post plays and horizontal carousels still swipe.
5. Pull to refresh and confirm the feed still returns to the first refreshed
   post.
6. Create a post and confirm the explicit post-creation refresh still occurs.
