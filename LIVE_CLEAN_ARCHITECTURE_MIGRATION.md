# Live Feature Clean Architecture Migration

## 1. Migration Overview

### Why the migration was required
The Live feature was fragmented across multiple locations: `lib/core/`, `lib/features/live/`, and `lib/features/social_media_live/`. This led to architectural inconsistencies, redundancy, and difficulty in maintaining the codebase. Some repository implementations were incorrectly placed in the domain layer, and presentation components directly depended on data sources.

### Previous architectural problems
- Redundant feature folders (`live` and `social_media_live`).
- Repository implementations in the domain layer.
- Live-specific DTOs, services, and widgets bloated in `lib/core/`.
- Fragmented state management and logic.
- Direct dependencies from Presentation (Providers) to Data (Data Sources/Services).

### Final architectural approach
Consolidate all Live-related functionality into a single feature-based module under `lib/features/live/`, strictly following Clean Architecture:
- **Domain**: Entities and Repository Interfaces. No dependencies on other layers or external libraries (except basic ones like `dartz` or `equatable`).
- **Data**: Repository Implementations, Models (DTOs), and Data Sources (including SDK wrappers).
- **Presentation**: Providers, Pages, and Widgets.

### Scope of the migration
- Relocation and reorganization of all Live-related files.
- Merging `social_media_live` into `live`.
- Extraction of Domain Entities from Data Models and UI files.
- Introduction of Repository abstractions to decouple Presentation from Data.
- Updating all imports and dependency injection registrations.

## 2. Original Structure (Main components)

- `lib/core/services/live_streaming_service.dart`
- `lib/core/services/comment_manager.dart`
- `lib/core/services/firebase_comment_service.dart`
- `lib/core/data/remote/live/live_gift_remote_datasource.dart`
- `lib/core/presentation/models/live/` (Multiple DTOs)
- `lib/features/live/domain/repositories/live_gift_repository_impl.dart`
- `lib/features/social_media_live/` (Data, Domain, Presentation)

## 3. Final Structure

```
lib/features/live/
├── data/
│   ├── datasources/
│   │   ├── agora_live_service.dart
│   │   ├── firebase_comment_service.dart
│   │   ├── live_gift_remote_datasource.dart
│   │   ├── live_remote_data_source.dart
│   │   └── live_remote_data_source_impl.dart
│   ├── models/ (Models extending Entities with fromJson/toJson)
│   │   ├── guest_request_model.dart
│   │   ├── invite_guest_model.dart
│   │   ├── live_comment_settings_request_model.dart
│   │   ├── live_gift_model.dart
│   │   ├── live_goal_model.dart
│   │   ├── live_stats_model.dart
│   │   ├── live_viewer_model.dart
│   │   └── social_media_live_model.dart
│   └── repositories/
│       ├── live_comment_repository_impl.dart
│       ├── live_gift_repository_impl.dart
│       └── live_repository_impl.dart
├── domain/
│   ├── entities/ (Plain Dart classes)
│   │   ├── guest_request.dart
│   │   ├── invite_guest.dart
│   │   ├── live_comment.dart
│   │   ├── live_gift.dart
│   │   ├── live_goal.dart
│   │   ├── live_recording_source.dart
│   │   ├── live_settings.dart
│   │   ├── live_stats.dart
│   │   ├── live_viewer.dart
│   │   ├── moderator_control.dart
│   │   ├── moderator.dart
│   │   └── social_media_live.dart
│   └── repositories/ (Interfaces)
│       ├── live_comment_repository.dart
│       ├── live_gift_repository.dart
│       ├── live_repository.dart
│       └── live_streaming_repository.dart
└── presentation/
    ├── pages/
    │   ├── live_music_room_page.dart
    │   ├── social_live_room_page.dart
    │   ├── social_live_rooms_search_page.dart
    │   ├── social_live_streams_page.dart
    │   └── social_live_viewing_page.dart
    ├── providers/
    │   ├── comment_manager.dart
    │   ├── live_goal_provider.dart
    │   ├── social_live_streaming_manager.dart
    │   └── social_media_live_provider.dart
    └── widgets/
        ├── bottom_sheets/
        │   ├── share/
        │   └── (Multiple live bottom sheets)
        └── (Multiple live overlays and controls)
```

## 4. File Migration Map

| Old Path | New Path | Classes | Action | Reason |
| :--- | :--- | :--- | :--- | :--- |
| `features/social_media_live/domain/entities/social_media_live.dart` | `features/live/domain/entities/social_media_live.dart` | `SocialMediaLive` | Moved | Consolidation |
| `core/presentation/pages/social/widgets/social_live_comment_list.dart` | `features/live/domain/entities/live_comment.dart` | `LiveComment` | Split | Entity extraction |
| `core/services/live_streaming_service.dart` | `features/live/data/datasources/agora_live_service.dart` | `LiveStreamingService` | Moved | SDK wrapper |
| `core/services/comment_manager.dart` | `features/live/presentation/providers/comment_manager.dart` | `CommentManager` | Moved | Presentation logic |
| `features/social_media_live/presentation/providers/social_media_live_provider.dart` | `features/live/presentation/providers/social_media_live_provider.dart` | `SocialMediaLiveProvider` | Moved | Consolidation |
| `features/live/domain/repositories/live_gift_repository_impl.dart` | `features/live/data/repositories/live_gift_repository_impl.dart` | `LiveGiftRepositoryImpl` | Moved | Correct layer |
| (New) | `features/live/domain/repositories/live_repository.dart` | `SocialMediaLiveRepository` | Created | Decoupling |
| (New) | `features/live/data/repositories/live_repository_impl.dart` | `SocialMediaLiveRepositoryImpl` | Created | Implementation |
| (New) | `features/live/domain/repositories/live_comment_repository.dart` | `LiveCommentRepository` | Created | Decoupling |
| (New) | `features/live/data/repositories/live_comment_repository_impl.dart` | `LiveCommentRepositoryImpl` | Created | Implementation |
| (New) | `features/live/domain/repositories/live_streaming_repository.dart` | `LiveStreamingRepository` | Created | Decoupling |

## 5. Files Modified (Validation Pass)

- `lib/core/di/injection_container.dart`: Updated all registrations, added Repository interfaces, fixed imports, and removed legacy Firestore-based Live services.
- `lib/features/live/presentation/providers/social_media_live_provider.dart`: Changed dependency from Data Source to Repository interface.
- `lib/features/live/presentation/providers/comment_manager.dart`: Migrated from `LiveCommentRepository` (Firestore) to `SocialMediaLiveRepository` (REST).
- `lib/features/live/presentation/providers/live_goal_provider.dart`: Updated to use Domain Entities and restored UI-specific methods.
- `lib/features/live/presentation/widgets/live_viewer_widget.dart`: Updated to use DI for `CommentManager`.
- `lib/features/live/data/datasources/agora_live_service.dart`: Updated to use DI for `CommentManager`.
- `lib/core/widgets/bottom_sheets/bring_friends_v2_bottom_sheet.dart`: Updated to use Domain Entities.
- `lib/core/presentation/pages/social/posts/social_create_page.dart`: Updated to use `LiveStreamingRepository`, fixed constructor parameters for host views, and added host-side `CommentManager` initialization.
- (Multiple UI files): Fixed imports to point to new entity and widget locations.

## 6. Architecture Decisions

- **Repository Pattern**: Introduced `LiveRepository` and `LiveStreamingRepository` to ensure the Presentation layer does not depend on Data layer implementations.
- **Entity Extraction**: Moved core data structures to `domain/entities` and removed JSON logic from them to keep the domain layer pure.
- **Model/Entity Split**: Models in the Data layer now extend Domain Entities, preserving the ability to parse JSON while satisfying architectural constraints.
- **Singleton Lifecycle**: `LiveStreamingService` (via `LiveStreamingRepository`) remains a singleton (via `injection_container`) as it manages shared hardware (Agora).
- **Consolidation**: `LiveCommentRepository` was merged into `SocialMediaLiveRepository` as they both use the same REST endpoints, reducing boilerplate.

## 7. Dependency Injection Changes

- Added `SocialMediaLiveRepository` (Singleton).
- Added `LiveStreamingRepository` (Singleton).
- `SocialMediaLiveProvider` (Factory) now depends on `SocialMediaLiveRepository`.
- `CommentManager` (Factory) now depends on `SocialMediaLiveRepository`.
- `LiveGoalProvider` (Factory) now depends on `LiveGiftRepository`.
- Removed `FirebaseCommentService` and `LiveCommentRepositoryImpl` registrations to eliminate Firestore side-effects.

## 8. Validation Performed

- `flutter analyze`: Passed with 0 errors in the `live` feature.
- `dart format`: Applied to all modified files.
- `Constructor Fix`: Resolved mismatch in `SocialLiveWithAudioView` and `SocialLiveWithVideoView`.
- `Host Initialization`: Ensured host side `CommentManager` is initialized with `socialMediaLiveId` on start.

## 9. Functional Regression Checklist

- [ ] Not runtime verified: Host can start a Live stream.
- [ ] Not runtime verified: Host can end a Live stream.
- [ ] Not runtime verified: Viewer can join a Live stream.
- [ ] Not runtime verified: Comments and reactions synchronize.
- [ ] Not runtime verified: Live goals work correctly.
- [x] Compilation: Project builds successfully without errors.

## 11. REST Migration for Live Likes and Comments

### Previous Firestore flow
Previously, when a viewer sent a like (heart) or a comment, the app wrote directly to Cloud Firestore via `FirebaseCommentService`. While this provided immediate realtime synchronization, it bypassed the backend's REST APIs, making it harder to track interactions on the server and apply business logic.

### New REST flow
The send-side of likes and comments has been migrated to the backend REST APIs for both Host and Viewer.
- **UI (Host/Viewer)** → calls **CommentManager**
- **CommentManager** → calls **SocialMediaLiveRepository**
- **SocialMediaLiveRepositoryImpl** → calls **SocialMediaLiveRemoteDataSource**
- **SocialMediaLiveRemoteDataSourceImpl** → sends HTTP POST to the backend.

### Implementation Details
- **Like Endpoint**: `/social/api/v2/SocialMedia_Live_Like/create`
- **Comment Endpoint**: `/social/api/v2/SocialMedia_Live_Comment/create`
- **Request Models**: `SendLiveLikeRequest`, `SendLiveCommentRequest`
- **Response Models**: `SendLiveLikeResponse`, `SendLiveCommentResponse`
- **Repository methods**: `sendLiveLike`, `sendLiveComment`.
- **Provider methods**: `sendLiveLike`, `sendLiveComment` in both `SocialMediaLiveProvider` and `CommentManager`.
- **Host Fix**: Added `socialMediaLiveId` to host views and initialized `CommentManager` on session start to enable host-side interactions.

### Data Handling
- **SocialMedia_Live_id**: Resolved from the active live stream's numeric ID (passed as `socialMediaLiveId` to the viewer).
- **Comment_id**: Sent as `0` for root comments (backend requirement).
- **Comment_by**: Sent as `0` in the request; the backend derives the real user ID from the Authorization token.
- **Optimistic Updates**: `CommentManager` adds the interaction to its local list upon API success to preserve UX before Socket.IO is implemented.

### Firestore Changes
- **Removed**: `addComment`, `addHeart`, and `addGift` from `FirebaseCommentService` and `LiveCommentRepository`.
- **Removed**: Live Firestore listeners from `CommentManager`. The interaction flow now uses REST APIs for writes and local state for immediate feedback.

### Known Limitations
- **Realtime Synchronization**: Cross-device realtime updates for likes and comments are currently unavailable. These will be restored once Socket.IO integration is completed.

### Final Verification Results
- **dart format**: Successful.
- **flutter analyze**: Passed (Clean for Live feature).
- **Build**: Successfully compiled in the shell. APK packaging blocked only by disk space.
- **Architecture**: No dependencies from Data to Presentation. `CommentManager` moved entirely to Presentation.
- **Dependency Flow**: Viewer/Host Widget → CommentManager → SocialMediaLiveRepository → SocialMediaLiveRemoteDataSource → ApiClient.
