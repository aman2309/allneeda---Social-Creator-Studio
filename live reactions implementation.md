# Live Reactions and Comments REST Implementation

This document describes the REST API integration for sending Live likes and comments for both viewers and hosts.

## Architecture Flow
The implementation follows Clean Architecture principles, ensuring a unidirectional dependency flow:
**Viewer/Host Widget** → **CommentManager** → **SocialMediaLiveRepository** → **SocialMediaLiveRemoteDataSource** → **DioClient/ApiClient**

## Components Created/Modified

### 1. Data Models
- **`SendLiveLikeRequest`**: Encapsulates `SocialMedia_Live_id` and `Status` for likes.
- **`SendLiveCommentRequest`**: Encapsulates `SocialMedia_Live_id`, `Comment_id`, `Comment_by`, `commentText`, and `Status` for comments.
- **`SendLiveLikeResponse`**: Safely parses the backend response for a like creation.
- **`SendLiveCommentResponse`**: Safely parses the backend response for a comment creation.

### 2. Remote Data Source
Updated `SocialMediaLiveRemoteDataSource` and its implementation with:
- `sendLiveLike(SendLiveLikeRequest)`
- `sendLiveComment(SendLiveCommentRequest)`
- `giveVirtualCoin(liveId, virtualCoin)`

### 3. Repository
Updated `SocialMediaLiveRepository` (Domain) and `SocialMediaLiveRepositoryImpl` (Data) to bridge the presentation and data layers.
- Uses `Comment_by: 0` as required by the backend for token-based user identification.
- Uses `Comment_id: 0` for new root comments.

### 4. Presentation (CommentManager)
- **Layer Boundary**: Moved entirely to the Presentation layer. Removed from `LiveStreamingService` and `LiveStreamingRepository`.
- **Dependency**: Now depends only on `SocialMediaLiveRepository`. Dependency on Firestore-backed `LiveCommentRepository` removed.
- **Initialization**: Host initialization is managed by `SocialLiveStreamingManager`; Viewer initialization by `LiveViewerWidget`.
- **State Management**: Maintains a local `_comments` list. Successfully sent comments/hearts/gifts are added to this list as "local post-success updates" to provide immediate feedback.

### 5. Host-Side Integration
- **Audio Live**: `SocialLiveWithAudioView` updated to use `CommentManager` for sending comments and displaying reactions.
- **Video Live**: `SocialLiveWithVideoView` updated to use `CommentManager` for sending comments and displaying reactions.
- **User Identification**: Uses the real user name and image from `ProfileProvider` when sending comments.

## API Endpoints
- **Like**: `/social/api/v2/SocialMedia_Live_Like/create`
- **Comment**: `/social/api/v2/SocialMedia_Live_Comment/create`

## Firestore Migration
- **Completely Removed**: All Firestore-related code for Live comments has been removed from the Live feature. 
- **Legacy Fallback**: `FirebaseCommentService` and related repositories are no longer used by the Live feature to ensure a single source of truth (REST API).

## Key Identifiers
- **`SocialMedia_Live_id`**: The numeric primary key from the `SocialMedia_Live` table. Passed as `socialMediaLiveId` to both viewer and host screens.
- **`Comment_id`**: Set to `0` for new comments.
- **`Comment_by`**: Set to `0` (Server-side token identification).

## Known Limitation
Cross-device realtime synchronization and host-side display of viewer interactions are temporarily unavailable until **Socket.IO** integration is implemented. Users will only see their own interactions locally.

## Compilation & Build Status
- **Errors Resolved**: Fixed `SocialMediaLiveProvider` registration, `LiveGiftRepositoryImpl` missing imports, and stale `CommentManager` references. Fixed constructor parameter mismatch in `social_create_page.dart`.
- **Build**: Code successfully compiles in the IDE and shell; APK packaging blocked only by a local disk space issue.
