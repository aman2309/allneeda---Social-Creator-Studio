---
name: Inbox Live Notification Integration
overview: Integrate the notification API into the Social Inbox screen, add Accept/Reject actions for live invitations, call accept/reject and getById APIs, and navigate to the Live tab with cohost join flow using the Agora token from getById.
todos: []
isProject: false
---

# Inbox Live Notification Integration Plan

## Summary

Integrate `GET /api/v2/Notification/getByAuth` into the Inbox screen (`[social_inbox_page.dart](lib/core/presentation/pages/social/inbox/social_inbox_page.dart)`), show Accept/Reject buttons for live notifications, and implement the accept flow: call accept API, fetch live via getById, join as cohost with Agora token, and navigate to Live tab in dashboard.

## Architecture Overview

```mermaid
flowchart TB
    subgraph Inbox [SocialInboxPage]
        Load[Load notifications via NotificationProvider]
        Render[Render InboxNotificationCard per item]
        LiveCard[Live notification: show Accept/Reject]
        OtherCard[Other: show route-based action or no actions]
    end

    subgraph AcceptFlow [Accept Flow]
        AcceptAPI[POST acceptUser/:id]
        GetById[GET getById/:SocialMedia_Live_id]
        JoinCohost[LiveStreamingService.joinAsCohost]
        Nav[Navigate to Dashboard Live tab]
    end

    subgraph RejectFlow [Reject Flow]
        RejectAPI[POST rejectUser/:id]
        Refresh[Refresh notifications]
    end

    Load --> Render
    Render --> LiveCard
    Render --> OtherCard
    LiveCard -->|Accept| AcceptAPI
    AcceptAPI --> GetById
    GetById --> JoinCohost
    JoinCohost --> Nav
    LiveCard -->|Reject| RejectAPI
    RejectAPI --> Refresh
```



## 1. Extend Notification Model for Live Support

**Files:** `[lib/features/notifications/domain/entities/notification.dart](lib/features/notifications/domain/entities/notification.dart)`, `[lib/features/notifications/data/models/notification_model.dart](lib/features/notifications/data/models/notification_model.dart)`

- Add `socialMediaLiveId` (Mongo ObjectId string) to Notification entity and model
- Parse `SocialMedia_Live_id` from API response (from notification payload)
- Helper: `bool get isLiveNotification => socialMediaLiveId != null && socialMediaLiveId!.isNotEmpty`

## 2. Add API Endpoints

**File:** `[lib/core/network/api_endpoints.dart](lib/core/network/api_endpoints.dart)`

- `acceptSocialMediaLiveUser(String mongoId)` → `POST /api/v2/SocialMedia_Live/acceptUser/$mongoId`
- `rejectSocialMediaLiveUser(String mongoId)` → `POST /api/v2/SocialMedia_Live/rejectUser/$mongoId`
- `getSocialMediaLiveByMongoId(String mongoId)` → `GET /api/v2/SocialMedia_Live/getById/$mongoId` (add overload; existing `getSocialMediaLiveById(int)` is used elsewhere for numeric ID)

## 3. Extend Notification Response Model (Pagination)

**File:** `[lib/features/notifications/data/models/notification_model.dart](lib/features/notifications/data/models/notification_model.dart)`

- Add `pagination` field to `NotificationResponseModel` (currentPage, totalPages, totalItems, hasNextPage, hasPrevPage) for pull-to-refresh and pagination support
- Ensure `NotificationResponseModel.fromJson` parses `data` array and pagination block

## 4. Social Inbox Page Integration

**File:** `[lib/core/presentation/pages/social/inbox/social_inbox_page.dart](lib/core/presentation/pages/social/inbox/social_inbox_page.dart)`

- Replace sample data with `NotificationProvider` (from DI via `context.read` or `Consumer`)
- Implement `loadPageData()` to call `provider.loadNotifications()`
- Implement `refreshData()` for pull-to-refresh
- Map `Notification` entities to `InboxNotificationCard`:
  - **Live notifications** (`socialMediaLiveId != null`): message from `notification`, timeAgo from `createdAt`, actions = Accept (primary) + Reject (outline)
  - **Friend request** (e.g. `friendRequestId != null`): route to `/friendRequest` or equivalent action
  - **Others**: show message + route link, or no actions
- Add loading and error states (reuse existing patterns from other pages)
- Add `RefreshIndicator` for pull-to-refresh

## 5. Accept/Reject and Join-as-Cohost Logic

**Approach:** Add a dedicated service or extend `LiveStreamingService` for the cohost join flow.

### Option A: New `LiveInvitationService`

Create `lib/core/services/live_invitation_service.dart`:

- `acceptAndJoinLive(socialMediaLiveMongoId, userId)` → calls accept API, getById, then joins via Agora
- `rejectLiveInvitation(socialMediaLiveMongoId, userId)` → calls reject API

### Option B: Extend `LiveStreamingService`

Add `joinAsCohost(String mongoId)`:

1. Call `GET /api/v2/SocialMedia_Live/getById/$mongoId`
2. Extract token, channelName, uid, appId, typeOfCall from response
3. Initialize Agora if needed, join channel with `ClientRoleType.clientRoleBroadcaster` (cohost)
4. Set `_currentLiveMongoId`, `_currentLiveId` from response

**Recommendation:** Option B (extend LiveStreamingService) to reuse existing Agora setup and lifecycle.

**userId for accept/reject:** Use `notification.userId` (recipient = current user) or fallback to `TokenStorage.getUserId()` — both should be Mongo ObjectId string.

## 6. LiveStreamingService Changes

**File:** `[lib/core/services/live_streaming_service.dart](lib/core/services/live_streaming_service.dart)`

- Add `joinAsCohost(String liveMongoId, String userId)`:
  1. POST `acceptUser/:liveMongoId` with `{ "userId": userId }`
  2. GET `getById/:liveMongoId` (use new `getSocialMediaLiveByMongoId`)
  3. Parse token, channelName, uid (use 0 or backend-provided for cohost), appId, typeOfCall
  4. Initialize engine if needed, set client role to broadcaster
  5. Join channel; store live IDs for later stop/cleanup
- Note: If getById token is host-specific, backend may need a cohost token endpoint; implement with getById token first per user spec

**File:** `[lib/core/network/api_endpoints.dart](lib/core/network/api_endpoints.dart)`

- `getSocialMediaLiveByMongoId(String mongoId)` for getById by Mongo ID (used by both audience count and cohost join)

## 7. Navigation After Accept

**Flow:**

- On Accept success: navigate to Social main nav with Dashboard on Live tab
- Route: `context.go(AppRoutes.socialNavigation)` or equivalent with `dashboardInitialTabIndex: 6` (Live tab index per `[dashboard_page.dart](lib/core/presentation/pages/home/dashboard_page.dart)` where `_selectedTabIndex == 6` shows `SocialLiveStreamsPage`)

**Consideration:** `SocialLiveStreamsPage` loads all lives from `getAll`. The accepted live may or may not be in that list. To auto-open the specific live:

- **Option 1:** Navigate to social home with Live tab + pass `liveToJoinMongoId` via route extra; `SocialLiveStreamsPage` accepts optional initial live and fetches getById to show that live first (or as single item).
- **Option 2:** Simpler: navigate to Live tab only; user sees list and the accepted live should appear if active. If list is empty or live isn’t there, we could add a "Join your accepted live" CTA that opens getById and joins.

**Recommendation:** Option 2 for minimal changes. If UX requires opening the specific live directly, add `SocialLiveStreamsPage(initialLiveMongoId?: String)` later.

**Implementation:** Use `SocialMainNavigationPage` with `dashboardInitialTabIndex: 6` (Live tab). Check `app_router.dart` / `AppRoutes` for how to pass this.

## 8. Wire Inbox to NotificationProvider and Routes

- Ensure `NotificationProvider` is in the widget tree for the social section (check `main.dart` or route-level providers)
- Inbox page uses `context.read<NotificationProvider>()` or `Consumer<NotificationProvider>`
- For friend request notifications: add navigation to `/friendRequest` (or existing friend request route) when user taps or when Accept is used for friend requests — confirm friend request flow separately if needed

## 9. Localization

**File:** `[lib/core/localization/app_localizations.dart](lib/core/localization/app_localizations.dart)` (or equivalents)

- Add keys: `inboxAccept` ("Accept"), `inboxReject` ("Reject") if not present
- Use for live notification buttons

## 10. Error Handling and Loading

- Show loading overlay or inline indicator during accept/reject
- On accept failure: show SnackBar with error, do not navigate
- On reject: remove or mark notification locally, refresh list
- Handle token/network errors gracefully

## File Change Summary


| File                          | Changes                                                                       |
| ----------------------------- | ----------------------------------------------------------------------------- |
| `notification.dart` (entity)  | Add `socialMediaLiveId`                                                       |
| `notification_model.dart`     | Add `socialMediaLiveId`, pagination in response model                         |
| `api_endpoints.dart`          | Add accept, reject, getById by Mongo ID                                       |
| `social_inbox_page.dart`      | Use NotificationProvider, real data, live Accept/Reject actions, load/refresh |
| `live_streaming_service.dart` | Add `joinAsCohost(mongoId, userId)`                                           |
| `app_router.dart` / routes    | Support `dashboardInitialTabIndex: 6` for Live tab navigation                 |
| Localization files            | Add Accept/Reject labels if needed                                            |


## Dependencies

- `NotificationProvider` must be provided in the app
- `DioClient`/`ApiClient` with auth for Notification and SocialMedia_Live APIs
- `TokenStorage` or notification `userId` for accept/reject body

