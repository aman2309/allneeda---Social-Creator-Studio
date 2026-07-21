# Firebase Push Notification Implementation

## Status

Flutter client implementation is code-complete for Android and for the shared Dart
layer. iOS requires the Firebase/Apple project files and signing capabilities listed
under **iOS completion requirements** before it can receive real pushes.

The implementation follows the backend contract supplied on 2026-07-21. The existing
notification list API, models, repository, use cases, provider, and UI were preserved.

## Implemented behavior

- Firebase initializes idempotently with the existing generated
  `firebase_options.dart`, reusing Android's native `[DEFAULT]` app when
  `google-services.json` has already created it.
- A top-level background isolate handler is registered before `runApp`.
- Notification permission is requested through Firebase Messaging.
- Android channel `default` is created with high importance, matching the backend
  `channelId` exactly.
- Foreground FCM messages are displayed with `flutter_local_notifications`.
- Background notification taps are handled with `onMessageOpenedApp`.
- Terminated-state notification taps are retained until the router is mounted.
- Status-bar taps from both native FCM notifications and locally rendered foreground
  notifications are handled, including a local notification that launches a
  previously terminated app.
- FCM token registration runs on authenticated app startup, OTP login, social login,
  and every Firebase token refresh.
- Token unregister runs before the bearer token is cleared on logout, account deletion,
  and account deactivation.
- Registration and unregister failures are logged and do not block login/logout.
- Tokens are never printed; logs expose only a six-character suffix.
- Identical foreground messages are deduplicated for two minutes.
- Live foreground banners are suppressed while a live viewing/creation route is open,
  preventing the common socket-event plus FCM double-notification case.

## Files changed

- `pubspec.yaml` and `pubspec.lock`: added `firebase_messaging`.
- `lib/main.dart`: uses generated Firebase options, initializes push service, and
  processes terminated-state taps after router startup.
- `lib/core/network/api_endpoints.dart`: added register/unregister token paths.
- `lib/core/services/logout_service.dart`: unregisters before clearing authentication.
- `lib/core/presentation/pages/auth/otp_verification_page.dart`: registers after OTP
  authentication is saved.
- `lib/social_login/auth_controller.dart`: registers after social-login authentication
  is saved.
- `lib/core/presentation/pages/social/settings/social_deactivate_account_confirm_page.dart`:
  uses centralized logout cleanup so the FCM token is unregistered.
- `android/app/src/main/AndroidManifest.xml`: defines the backend channel as Firebase's
  default notification channel. Android 13 `POST_NOTIFICATIONS` already existed.
- `ios/Runner/Info.plist`: enables the `remote-notification` background mode.

## New file

- `lib/core/services/firebase_push_notification_service.dart`

This singleton owns permission, channel creation, token lifecycle, foreground local
notifications, tap handling, and foreground deduplication. It reuses the existing
authenticated `DioClient` and `GoRouter`; no second networking or navigation stack was
introduced.

## Backend endpoints

| Action | Method | Configured gateway path | Direct local user-service path | Body |
|---|---|---|---|---|
| Register | POST | `user/api/v2/firebase/register-token` | `/api/v2/firebase/register-token` | `{ "token": "<FCM token>" }` |
| Unregister | POST | `user/api/v2/firebase/unregister-token` | `/api/v2/firebase/unregister-token` | `{ "token": "<FCM token>" }` |

Requests use the existing auth interceptor, so the stored access token is sent as the
Bearer token. Registration is idempotent.

### Gateway verification required

The backend reference warns that some deployments may expose a doubled gateway prefix:
`/api/v2/user/api/v2/firebase/...`. This app's existing, working Notification API uses
the `user/api/v2/...` gateway convention, so the Firebase routes follow that same
client convention. Before production release, backend/DevOps must confirm the exact
externally reachable register and unregister URLs. If staging returns 404, update only
the two endpoint getters in `ApiEndpoints`; the push service requires no other change.

## Tap routing

The service prefers structured payload IDs:

- `Real_Post_id`, `realPostId`, or `postId`: opens the existing post deep link.
- `Conversation_id`: opens the existing Messages screen. The current chat-detail route
  requires the other user's ID, while the backend supplies a conversation ID, so the
  client intentionally does not pass the wrong identifier to chat detail.
- Follower category: opens Follow Buddies.
- Live category: opens Live Streams.
- All other/incomplete payloads: opens the existing social Notifications screen, where
  persisted server notification data retains its route and action logic.

When the backend includes `route` or `routes`, these patterns are also recognized:
`/reel/{id}`, `/post/{id}`, `/chat/{id}`, `/live/...`, and `/follow`.

For precise chat/live/friend-request navigation, backend should add the destination IDs
and identifier type to every FCM `data` payload. Recommended keys are:

```json
{
  "notificationId": "123",
  "route": "/reel/456",
  "conversationId": "42",
  "otherUserId": "77",
  "realPostId": "456",
  "socialMediaLiveId": "789",
  "friendRequestId": "abc"
}
```

## Android configuration

Already present:

- `android/app/google-services.json`
- Google Services Gradle plugin in settings/app Gradle files
- `POST_NOTIFICATIONS` permission
- Application ID `com.amani.group`

Added:

- Firebase default notification channel metadata with ID `default`
- Runtime channel creation through `flutter_local_notifications`

The Firebase project in `google-services.json` must match the backend Admin SDK project.

## iOS completion requirements

The repository contains generated iOS Firebase Dart options but does not contain
`ios/Runner/GoogleService-Info.plist`, a Runner entitlements file, or committed APNs
capability configuration. These values cannot be safely fabricated in source.

Before testing iOS:

1. Download `GoogleService-Info.plist` for bundle ID `com.amani.group` from the same
   Firebase project used by the backend and add it to the Runner target in Xcode.
2. Enable **Push Notifications** under Runner > Signing & Capabilities.
3. Enable **Background Modes > Remote notifications**. The plist background mode is
   already present, but the Xcode capability/signing state must also be enabled.
4. Upload the APNs auth key to Firebase Console > Project Settings > Cloud Messaging.
5. Use a physical signed iOS device; APNs cannot be fully verified with an unsigned
   build.

## Logs and expected sequence

Successful authenticated startup/login:

```text
[PUSH][PERMISSION] status=AuthorizationStatus.authorized
[PUSH][REGISTERED] tokenSuffix=***abcdef
```

Foreground delivery:

```text
[PUSH][FOREGROUND] messageId=<fcm-message-id>
```

Logout:

```text
[PUSH][UNREGISTERED] tokenSuffix=***abcdef
```

Background handler:

```text
[PUSH][BACKGROUND] messageId=<fcm-message-id>
```

## Verification plan

Use a real device and the staging `send-test` backend endpoint. Never embed that dev
endpoint or a device token in production client code.

1. Fresh install: accept permission and confirm `[PUSH][REGISTERED]` plus a successful
   register-token response.
2. Foreground: send a test push; verify exactly one heads-up notification using channel
   `default`, then tap it and confirm navigation.
3. Background: background the app, send a push, tap it, and verify routing.
4. Terminated: force-stop/terminate, send a push, tap it, and verify routing after app
   startup.
5. Token rotation/reinstall: confirm `onTokenRefresh` registers the new token.
6. Multi-device: sign in on two devices and confirm both receive the push.
7. Logout: verify unregister succeeds before local tokens clear, then confirm that
   device no longer receives account pushes.
8. Live screen: while actively viewing/creating a live, send a Live push and confirm no
   duplicate foreground banner is shown alongside socket UI.
9. Denied permission: deny permission; verify the app continues normally without a
   token registration crash.
10. Network failure: disable network during registration/logout; verify login/logout is
    not blocked and errors are visible only in `[PUSH]` logs.

## Validation performed

- Dependency resolution completed successfully with `firebase_messaging 16.4.3`.
- Dart formatting completed on all touched Dart files.
- Targeted Flutter analysis completed with no errors. Reported warnings/info are
  existing issues in the touched legacy auth/UI files; newly added service subscription
  warnings were removed.
- The existing test suite ran 10 tests successfully, then failed for unrelated baseline
  reasons: `validators_test.dart` has no `main()` entry point and the template
  `widget_test.dart` still expects the removed counter-app UI.
- Android Gradle compilation reached a generated 814 MB debug APK at
  `build/app/outputs/apk/debug/app-debug.apk`. Flutter's final copy/package task failed
  because the workstation volume had only about 119 MB free (`No space left on
  device`), not because of a Dart, Firebase, manifest, or Gradle compilation error.
