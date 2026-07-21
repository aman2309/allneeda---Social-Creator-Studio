# Inbox and Notification UI Refactor

## 1. Existing implementation review

The social bottom navigation uses `SocialInboxPage` at index 1. Before this change,
that page displayed only the notification API feed. The existing conversation inbox
was `SocialMessagesPage`, with chat state supplied by `ChatProvider`. A separate
`SocialNotificationPage` also remains available at `/social/notifications`; it was not
removed or redirected because other callers may still rely on that public route.

Chat follows the existing feature structure under `features/chat`: socket data source,
repository, domain entities/use cases, and `ChatProvider`. It connects once, listens to
message/presence/typing streams, maintains conversations and unread counts, and opens
`AppRoutes.socialMessageDetail` from an inbox row.

Notifications already follow Clean MVVM under `features/notifications`: remote data
source, models, repository, entities, use cases, and `NotificationProvider`. The
provider owns first-page loading, pagination, refresh, read state, deletion, errors,
and the in-memory list. Notification actions and deep navigation remain in the
existing social inbox page.

Existing state behavior preserved:

- Notification first-page shimmer, empty state, retry state, pull-to-refresh, and
  pagination footer.
- Notification read/update, hide/delete, friend request actions, live invite actions,
  profile navigation, post navigation, and comment deep navigation.
- Chat connection/loading/error state, conversation unread count, filters in the
  standalone messages screen, and conversation navigation.
- Bottom-navigation page state and public routes.

## 2. APIs already integrated

| Purpose | Transport / endpoint | Request | Response / owner | Changed |
|---|---|---|---|---|
| List notifications | `GET user/api/v2/Notification/getByAuth?page={page}&limit={limit}` | Page and limit | `NotificationResponseModel` through `NotificationRemoteDataSourceImpl`, `NotificationRepositoryImpl`, `GetNotifications`, `NotificationProvider` | No |
| Mark/update notification | `PUT /api/v2/Notification/update/{notificationId}` | Optional `isRead`, `routes` | `NotificationModel` through `UpdateNotification` and `NotificationProvider` | No |
| Hide/delete notification | `DELETE /api/v2/Notification/delete/{notificationId}` | Path ID | Empty success through `DeleteNotification` and `NotificationProvider` | No |
| Connect chat | Existing shared chat Socket.IO service | Auth handled by shared socket service | Connection stream through `SocketDataSourceImpl` and `ChatProvider` | No |
| Send message | Socket event `send_message` | Receiver ID plus text/image/emoji | Receive-message stream / optimistic local conversation update | No |
| Chat history | Socket event `get_chat_history` | Other user ID and pagination values | Typed `ChatMessage` list | No |
| Online users | Socket event `get_online_users` | None | Typed `OnlineUser` list | No |
| Presence check | Socket event `check_user_online` | User ID | Presence stream | No |
| Typing state | Socket event `typing` | User ID and typing flag | Typing stream | No |

Live-invitation and friend-request actions still call their existing services/providers.
No endpoint, model, repository, payload, or backend contract was renamed or replaced.

## 3. UI changes made

- Refactored the existing social inbox into one safe-area-aware page with persistent
  `Messages` and `Notifications` tabs.
- Added the centered Inbox status pill and responsive gradient selected-tab treatment.
- Added unread badges using the existing chat and notification state.
- Hosted the existing `SocialMessagesPage` in an embedded mode rather than creating a
  replacement screen. Its standalone mode remains unchanged.
- Added compact message search/add controls in embedded mode.
- Added notification search while retaining the existing feed, actions, pagination,
  pull-to-refresh, shimmer, empty state, and error retry.
- Used `ScreenUtil`, flexible rows, constrained badges, and ellipsis on tab labels to
  remain usable on narrow screens and at larger text sizes.
- Used `IndexedStack` so switching tabs preserves scroll/widget state and does not
  recreate either screen.
- Notification data is loaded lazily on the first visit to its tab. Repeated tab
  switching does not issue another first-page request.

Modified files:

- `lib/core/presentation/pages/social/inbox/social_inbox_page.dart`
- `lib/core/presentation/pages/social/chat/social_messages_page.dart`

No Notification feature files were created because the required Clean MVVM layers
already exist and duplicating them would violate the project architecture.

## 4. Architecture changes

`SocialInboxPage` is now the presentation-level tab coordinator. It owns only selected
tab state, lazy notification initialization, and the notification search query.
Business state remains in `ChatProvider` and `NotificationProvider`.

`SocialMessagesPage` gained an optional `embedded` presentation mode. It continues to
use the same provider, repository, use cases, models, socket connection, and routes.
No dependency-injection registration changed.

## 5. Push notification audit

Status: **partially configured, remote push notifications are not integrated**.

Evidence found:

- `firebase_core` and Android `android/app/google-services.json` exist.
- Android declares `POST_NOTIFICATIONS`.
- The onboarding permission flow requests `Permission.notification`.
- `flutter_local_notifications` is present, but its active use is the upload-progress
  notification service, not social remote push delivery.

Missing for a complete remote push implementation:

- No `firebase_messaging` (or alternate remote push provider) dependency or runtime
  service.
- No foreground `onMessage` handler, background top-level handler, terminated-state
  `getInitialMessage`, or notification-tap `onMessageOpenedApp` handler.
- No FCM/APNs token generation, refresh registration, backend registration endpoint,
  logout cleanup, or multi-account token ownership.
- No social notification deep-link dispatcher or read synchronization from a push tap.
- No duplicate-delivery prevention policy.
- No iOS `GoogleService-Info.plist`, push entitlement, or explicit APNs setup was found.
- `ios/Runner/AppDelegate.swift` contains only standard plugin registration.

Recommendation: implement push delivery as a separate scoped task after backend token
registration and payload/deep-link contracts are agreed. Do not couple that work to
this UI refactor.

## 6. Regression-safety review

- Existing API/data/domain files were not modified.
- Existing routes were not renamed or removed.
- Both tabs reuse their existing providers and business actions.
- `IndexedStack` preserves state when switching tabs.
- Notification pagination still uses the existing scroll controller and
  `loadMoreNotifications()` guard.
- Read/unread updates still use the existing update API and provider list replacement.
- Existing chat socket connection guard prevents duplicate connects.
- Push-related files and behavior were not modified.

## 7. Validation and remaining recommendations

Validation performed:

- Ran `dart format` on both modified Dart files.
- Ran targeted `flutter analyze` on both modified files: no errors were reported.
- Analyzer reported 19 pre-existing infos/warnings in these large screens (deprecated
  loader/opacity usage, unused optional badge parameters, naming style, and async
  context lint). The refactor introduced no compile error.

Manual device verification still required:

1. Verify Messages loads when the bottom-nav Inbox is first opened.
2. Switch tabs repeatedly and confirm only the first Notifications visit loads page 1.
3. Verify notification refresh, pagination, search, empty/error states, and read state.
4. Verify chat navigation and incoming unread-count updates.
5. Verify notification profile/post/comments/live/friend-request actions.
6. Check narrow and large devices, keyboard dismissal, and supported themes.
7. Confirm whether the separate `/social/notifications` route should eventually open
   this combined page with Notifications preselected; this was intentionally left
   unchanged for route safety.

