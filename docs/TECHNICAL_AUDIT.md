# Allneeda Social Video App - Complete Technical Audit

**Date:** August 20, 2026
**Project:** mr_amani_customer_app (Allneeda)
**Version:** 1.0.4+4
**Flutter:** 3.44.7 (via FVM) | Dart SDK: ^3.9.2

---

## 1. Project Overview

### What This Application Is

Allneeda is a comprehensive social video platform — a TikTok/Instagram Reels-style mobile application built with Flutter. It combines short-form video content (reels), live streaming, chat messaging, challenges/voting, wallet/payments, AR effects, and creator monetization tools into a single app.

### Major Features Already Implemented

- Reels/Short Video Feed with auto-play, pause, like, comment, share, save
- Live Streaming with Agora RTC, multi-guest, moderators, gifts, monetization goals
- Chat/Messaging with Socket.IO, 1:1 and group conversations, typing indicators, reactions
- Challenges/Voting with 6 types (quick vote, VS, rating, opinion, local, business)
- Video Recording with AR effects (DeepAR), text overlays, filters, music
- Stories with progress bars
- User Profiles (personal/professional), QR codes, connections
- Social Rooms (music rooms, topic-based)
- Wallet/Payments with Stripe, virtual coins, bank cards, withdrawals
- Referral Program with rewards, leaderboard
- Search with debounce, suggestions
- Firebase Push Notifications
- Authentication (email, Google, Facebook, Twitter, OTP, password reset)
- Cross-Posting to TikTok, YouTube, Twitter
- Deep Links (allneeda:// and HTTPS)
- Dark/Light theme, English/Arabic localization

### Partially Implemented Features

- Token refresh (TODO in auth_interceptor.dart:43)
- Email verification resend code (TODO)
- Telegram connection (placeholder)
- Cart/E-Commerce (TODOs in social_cart_page.dart)
- Creator Academy (TODO in studio section)
- Monetization Tools (TODO in studio section)
- Phone Number Change (TODO)
- Language Selection (UI exists, service TODO)
- Watermark Utility (entire class commented out)

### Production Readiness: NOT READY

- 46+ TODO/FIXME comments
- Hardcoded API keys and secrets in source code
- ~2,196 print/debugPrint statements
- Debug signing config for release builds
- Placeholder tokens in code
- No environment configuration system
- ProGuard rules disable all code shrinking

---

## 2. Project Structure (1,036 Dart files)

### lib/core/ — Shared Infrastructure

- constants/ — App constants (base URLs, Stripe key, DeepAR license, toast messages)
- di/ — Dependency injection (injection_container.dart, 900+ lines, GetIt)
- download/ — Media download services (live recording, general media)
- error/ — Exceptions, failures, validation errors
- localization/ — English and Arabic ARB files
- navigation/ — GoRouter (app_router.dart 2000+ lines), routes, route observer
- network/ — Dio client, API endpoints, interceptors (auth, logging, local router), socket service, network info
- payments/ — Stripe payment service
- presentation/ — Core pages (home, profile, social, settings, support, notifications, legal, promotions), providers, models
- services/ — Global video/audio/feed controllers, Agora token, AWS S3, DeepAR, Firebase push, deep link, logout, cross-posting (TikTok, YouTube, Twitter), Restream, voice filters
- template_api/ — Template controller, service, model, constants
- themes/ — Colors, icons, theme, typography
- utils/ — 30+ files (token storage, validators, formatters, session, video duration, watermark, profile cache, QR scan, etc.)
- validation/ — Form validators, controller, model
- widgets/ — Feed video surface, controls overlay, feed item widget, cached images, bottom nav bar, post card, 30+ bottom sheets, buttons, inputs, loaders

### lib/features/ — 24 Feature Modules

- auth/ (data/domain/presentation) — Login, register, OTP, password reset, DOB, social auth (11 pages)
- onboarding/ (data/presentation) — Splash, onboarding, interest selection, permissions
- social_reels/ (data/domain/presentation) — Reel feed, create, edit, preview, analytics, story
- social_reel_comments/ (data/domain/presentation) — Comments, replies
- social_reel_analytics/ (data/models/presentation) — Reel analytics
- chat/ (data/domain/presentation) — Messages, chat detail, groups, settings, forwarding (13+ pages)
- live/ (data/domain/presentation) — Live viewing, streaming, multi-guest, search, rooms
- challenges/ (data/models/presentation) — 6 challenge types, preview, detail, manage
- wallet/ (controller/models/pages/payments) — Wallet, coins, bank cards, transactions, PIN, withdrawal
- referral_program/ — Referral rewards, FAQ, leaderboard, earning history
- search/ (data/models/providers/widgets) — Search with debounce
- social_rooms/ (data/domain/presentation) — Rooms, categories
- friend_requests/ (data/domain/presentation) — Follow/unfollow
- user_profile/ (data/domain/presentation) — Profile management, blocking
- social_profile/ (data/domain) — Profile entities, QR code
- profile_settings/ (data/domain/presentation) — Profile settings
- payment_methods/ (data/domain/presentation) — Payment CRUD
- stripe_payment_social/ (data/domain) — Stripe integration
- notifications/ (data/domain/presentation) — Notification feed, settings
- file_upload/ (data/domain) — File upload
- offline_media/ (data/presentation) — Offline downloads
- account_center/ (data/presentation) — Account management
- hobby/ (data/presentation) — Hobby selection
- id_verification/ (presentation) — ID verification flow
- influencer/ (data/domain) — Influencer features
- reel_draft/ (data) — Draft management
- privacy_policy/ (data/domain/presentation) — Privacy, help, FAQ
- support/ (data/domain/presentation) — Feedback, support
- user_addresses/ (data/domain/presentation) — Address management
- business_tag/ (data/domain) — Business tagging

---

## 3. Architecture

### Pattern: Feature-Based Clean Architecture

Data flow:

```
UI (Page/Widget) -> Provider (ChangeNotifier) -> Use Case -> Repository (interface)
    -> RepositoryImpl (data) -> Remote Data Source -> Dio Client -> REST API Backend
```

Real-time flow:

```
Provider -> Socket Service (Socket.IO) -> Backend WebSocket Server
```

### Consistency: INCONSISTENT

- Most features follow clean architecture (domain/data/presentation)
- Some skip domain layer (social_reel_analytics goes data/presentation)
- Legacy GetX controllers exist alongside Provider
- Core presentation pages mix concerns (providers, services, models in pages/)
- Some files at lib/ root are unorganized

---

## 4. State Management

### Primary: Provider + ChangeNotifier (31 providers)

Largest providers:

| Provider | Lines | Purpose |
|----------|-------|---------|
| SocialReelProvider | 3,162 | Feed lists, search, PiP, cache, optimistic updates |
| SocialMediaLiveProvider | 2,655 | Session lifecycle, socket events, participants, Agora RTC |
| ChatProvider | 1,521 | Conversations, messages, typing, reactions, 12+ socket events |
| SocialCreateProvider | 676 | Camera, effects, AR, live settings, overlays |

### Secondary: GetX (5 controllers)

- ChallengeController, ChallengePreviewController — Challenge creation
- AuthController — Social login
- ValidationController — Form validation
- TemplateController — Template CRUD

### Tertiary: Static Utility Classes

- GlobalVideoController — VideoPlayerController registry
- GlobalAudioController — AudioPlayer registry
- GlobalFeedPlayback — Playback coordination
- ProfileGridRefreshNotifier — Profile refresh signal

### Issues

- Mixed paradigms (Provider + GetX + static)
- God providers (3,000+ lines)
- No separation of UI vs business state
- Inconsistent DI patterns
- Unnecessary rebuilds from frequent notifyListeners()

---

## 5. Navigation

### Package: go_router

### Router: lib/core/navigation/app_router.dart (2,000+ lines)

### Flow:

```
Splash -> Onboarding (first launch) -> Auth Welcome
  Login -> OTP -> Home
  Register -> DOB -> OTP -> Home
  Social Login -> Home

Home (5 tabs):
  Tab 0: Dashboard (Feed, Stories, Posts)
  Tab 1: Explore (Search, Live Viewing)
  Tab 2: Create (Photo/Video/Text/Audio/Live/AR)
  Tab 3: Inbox (Chat, Groups, Forward)
  Tab 4: Profile (Edit, Settings, Analytics, QR)

Deep Links:
  allneeda://post/{id}, allneeda://live/{id}, allneeda://refer/{code}
  https://api-dev.allneeda.com/post/{id}, /live/{id}, /refer/{code}
```

Auth state checked via TokenStorage; unauthenticated users redirect to /auth-welcome.

---

## 6. Authentication

### Implemented Methods

- Phone/Email + Password (login_page.dart)
- Registration with DOB and OTP verification
- Password Reset (multi-step: method select, OTP, new password)
- Google Sign-In (google_sign_in package)
- Facebook Login (flutter_facebook_auth)
- Twitter Login (twitter_login)
- Apple Sign-In (package present, not confirmed in flow)

### Token Handling

- Access Token: flutter_secure_storage via TokenStorage
- Refresh Token: NOT IMPLEMENTED (TODO in auth_interceptor.dart:43)
- Session Persistence: flutter_secure_storage
- Auth Interceptor: attaches Bearer token to requests
- Logout: cleanup via logout_service.dart

### Security Concerns

- CRITICAL: Twitter API key/secret hardcoded in plaintext
- HIGH: No token refresh mechanism
- HIGH: No certificate pinning

---

## 7. API / Backend Integration

### HTTP Client: Dio
### Base URL: https://api-dev.allneeda.com/
### Socket.IO URL: https://api-dev.allneeda.com/chat

### Interceptors

- Auth Interceptor — Bearer token attachment
- API Logger — Pretty logging (debug)
- Local API Router — Routes to local backend in dev

### Key API Endpoints (50+ identified)

**Auth:** POST /api/v2/auth/login, /register, /verifyOtp, /forgotPassword

**Reels:** GET /api/v2/Reel/getAllReels, getReelsByAuth; POST likeReel, saveOrUnsaveUserPost, shareReel, reportReel, markNotInterestedPost, createReel, recordReelView; DELETE deleteLike, deleteReel

**Live:** GET /social/api/v2/Live/getSocialMediaLive, getAllSocialMediaLives, getLiveAudience, getLiveStats, getModerators; POST inviteLiveGuests, acceptGuestRequest, rejectGuestRequest, saveSocialMediaLive, shareSocialMediaLive, sendLiveAnnouncement, inviteModerator, removeModerator

**Comments:** POST /api/v2/Comment/addComment, likeComment; GET getComments

**User:** POST /api/v2/User/updateProfile, blockUser, unblockUser; GET getProfile

**Chat:** GET /social/api/v2/chat/conversations, messages/{id}; POST messages

**Wallet:** POST /social/api/v2/Wallet/getBalance, withdraw

**Other:** GET /social/api/v2/Interest/getAll, /Room/getAll, /Search/search; POST /Referral/getRewards, /Notification/getAllNotifications

### Error Handling

- Failure types (ServerFailure, NetworkFailure, CacheFailure)
- Either<Failure, T> from dartz
- AppSnackbar for user-facing errors
- debugPrint for logging

---

## 8. Social Media Features

### Fully Implemented

- User Profile (personal/professional, edit, QR code)
- Follow/Unfollow with pagination
- Video Feed (Reels) with infinite scroll
- Like/Unlike with optimistic updates
- Comments with replies and pagination
- Share (Instagram, WhatsApp, Facebook, Telegram, TikTok, Snapchat)
- Save/Bookmark
- Search with debounce
- Notifications (in-app + Firebase push)
- Stories with caching
- Direct Messaging (real-time Socket.IO, groups, reactions, typing)
- User Blocking
- Content Reporting
- Challenges (6 types)
- Live Streaming (multi-guest, moderators, gifts, goals)
- Social Rooms (music, topic-based)
- Referral Program
- QR Code (generate/scan)

### Partially Implemented

- Cart/E-Commerce (TODOs)
- Creator Academy (TODO)
- Monetization Tools (TODO)
- Cross-Posting (partial integration)

---

## 9. Video System

### Package: video_player ^2.8.2

### Flow:

```
Backend URL -> SocialReelProvider -> FeedItemWidget -> FeedVideoSurface
  -> VideoPlayerController (GlobalVideoController) -> VideoPlayer widget
```

### Key Components

- GlobalVideoController — Static VideoPlayerController registry
- GlobalFeedPlayback — Ensures one video plays at a time
- FeedVideoSurface — Auto-play/pause based on visibility
- FeedItemWidget — Complete feed item with overlays
- FeedStyleVideoControlsOverlay — Play/pause, progress, mute, fullscreen
- VideoDurationHelper — Disk caching of durations, ffmpeg remuxing
- DashboardPipPlayer — Picture-in-picture

### Features: Auto-play, Pause on scroll, Mute, Progress bar, Fullscreen, PiP

### Concerns

- No explicit video preloading
- No video caching layer
- Controller creation cost (network() on every URL)
- ffmpeg_kit adds significant binary size

---

## 10. Video Upload

### Flow:

```
Camera/Gallery -> Cropper -> DeepAR Effects -> Text Overlay -> FFmpeg
  -> AWS S3 Upload -> Backend API -> Feed Refresh
```

### Components: AwsS3Service, CreatePostService, SocialCameraManager, SocialRecordingManager, SocialFilterService, DeeprMediaProcessor, UploadNotificationService, CrossPosting services

### Features: Camera, Gallery, Cropping, AR Effects, Text Overlays, Upload Progress, Thumbnails

### Missing: Upload Retry, Upload Cancellation, Explicit Compression

---

## 11. Database / Local Storage

### Packages: shared_preferences, flutter_secure_storage

### Stored Locally

- Auth tokens (secure_storage)
- Theme preference (SP)
- Reel feed cache max 20 items (SP)
- Followed creator IDs (SP)
- Search keywords (SP)
- Rooms cache (SP)
- Profile cache (SP)
- Story cache (SP)
- Onboarding state (SP)

### Missing

- No SQLite/Drift/Isar
- No video caching
- No offline mode (except limited OfflineMediaProvider)

---

## 12. Notifications

- FCM via firebase_messaging
- Local notifications via flutter_local_notifications (upload progress)
- Service: firebase_push_notification_service.dart
- Channel: "default"
- Background: iOS remote-notification, Android foreground service
- Settings: NotificationSettingsPage
- In-app feed: SocialNotificationsPage

---

## 13. Firebase / Third Party Services

### Firebase: firebase_core, cloud_firestore, firebase_messaging (project: allneeda-3bbbf)

### Third-Party Services

| Service | Package | Purpose |
|---------|---------|---------|
| Agora RTC | agora_rtc_engine | Live streaming |
| Stripe | flutter_stripe | Payments |
| AWS S3 | Custom service | Media upload |
| DeepAR | deepar_flutter_plus | AR effects |
| AR Plugin | ar_flutter_plugin_2 | AR rendering |
| Socket.IO | socket_io_client | Real-time chat/events |
| Audius | Custom service | Music discovery |
| Restream | Custom service | Multi-platform streaming |
| Google ML Kit | google_mlkit_face_detection | Face detection/age verification |
| Google Maps | google_maps_flutter | Location features |
| Mobile Scanner | mobile_scanner | QR code scanning |
| Just Audio | just_audio | Audio playback |
| Record | record | Audio recording |
| Camera | camera | Video/photo capture |
| Image Picker | image_picker, file_picker, photo_manager | Media selection |
| Cached Network Image | cached_network_image | Image caching |
| Flutter Cache Manager | flutter_cache_manager | General caching |
| App Links | app_links | Deep linking |
| Local Auth | local_auth | Biometric auth |
| Share Plus | share_plus | Native sharing |
| Wakelock Plus | wakelock_plus | Keep screen on |
| Shimmer | shimmer | Loading effects |
| Fl Chart | fl_chart | Analytics charts |
| Emoji Picker | emoji_picker_flutter | Chat emoji input |
| Dotted Border | dotted_border | UI decoration |
| Tutorial Coach Mark | tutorial_coach_mark | Onboarding tooltips |
| Flutter Contacts | flutter_contacts | Contact access |
| Geolocator | geolocator, geocoding | Location services |
| URL Launcher | url_launcher | External links |
| Open File | open_file | File opening |

---

## 14. Real-Time Features

- Socket.IO via socket_io_client for chat and live events
- ChatProvider: 12+ event listeners (message:new, typing, reactions, read-ack, etc.)
- SocialMediaLiveProvider: 15+ socket events (viewerJoined/Left, guestRequest, coHostJoined, etc.)
- Cloud Firestore for presence/real-time data
- No Firebase Realtime Database listeners found
- No WebRTC direct implementation (uses Agora)

---

## 15. Dependency Analysis (65+ packages)

### Core Flutter
- flutter_localizations, intl — Localization
- cupertino_icons — Icons

### State Management
- provider — Primary state management
- get — GetX (secondary, 5 controllers)

### DI
- get_it — Service locator (injection_container.dart)

### Networking
- dio — HTTP client
- pretty_dio_logger — API logging
- connectivity_plus — Network status
- socket_io_client — Real-time
- http — HTTP (secondary)

### Functional Programming
- dartz — Either type for error handling

### Navigation
- go_router — Routing

### Storage
- shared_preferences — Key-value
- flutter_secure_storage — Encrypted storage

### Video/Media
- video_player — Video playback
- ffmpeg_kit_flutter_new — Video processing (adds ~15-30MB to binary)
- image_picker, file_picker, image_cropper, photo_manager — Media selection
- camera — Camera access
- video_thumbnail — Thumbnail generation
- cached_network_image, flutter_cache_manager — Caching

### AR/Effects
- deepar_flutter_plus — AR face effects
- ar_flutter_plugin_2 — AR scenes
- vector_math — Math utilities

### Audio
- just_audio — Audio playback
- audio_session — Audio session management
- record — Audio recording

### Auth
- flutter_web_auth_2 — OAuth flows
- google_sign_in — Google auth
- flutter_facebook_auth — Facebook auth
- twitter_login — Twitter auth

### Payments
- flutter_stripe — Stripe payments

### Notifications
- firebase_messaging — Push notifications
- flutter_local_notifications — Local notifications

### Firebase
- firebase_core, cloud_firestore — Firebase services

### ML/AI
- google_mlkit_face_detection — Face detection

### Location
- geolocator, geocoding, google_maps_flutter

### UI
- flutter_svg, flutter_screenutil, google_fonts, shimmer, dotted_border, emoji_picker_flutter, fl_chart, tutorial_coach_mark

### Utilities
- equatable, crypto, path_provider, url_launcher, ip_country_lookup, wakelock_plus, share_plus, app_links, open_file, local_auth, permission_handler, flutter_contacts, mobile_scanner

### Potentially Problematic Dependencies
- ffmpeg_kit_flutter_new — Large binary size increase
- get (GetX) mixed with provider — Package conflict risk
- ar_flutter_plugin_2 + deepar_flutter_plus — Both AR packages add significant binary size

---

## 16. Android Configuration

- Namespace/applicationId: com.allneeda.app
- compileSdk: 36, minSdk: 28, targetSdk: 34
- Kotlin 2.1.0, Java 17
- AGP 8.9.1
- Multidex enabled
- Core library desugaring enabled (desugar_jdk_libs 2.1.4)
- Release: minified + resource shrinking BUT proguard-rules.pro keeps everything (effectively no obfuscation)
- Release signing: uses debug signing config (NOT production keystore)
- DeepAR local .aar included
- 8GB JVM heap for builds
- Firebase messaging default channel configured
- Deep linking: allneeda:// scheme + HTTPS api-dev.allneeda.com
- Facebook SDK configured (app ID in strings.xml)
- Google Maps API key present
- DeepAR license key present

### Android Issues

- Release build uses debug signing (CRITICAL for Play Store)
- ProGuard rules disable all obfuscation/shrinking (HIGH - security + APK size)
- targetSdk 34 while compileSdk 36 (should match)
- Duplicate permission declarations
- Cleartext traffic enabled
- Legacy external storage enabled

---

## 17. iOS Configuration

- Platform: iOS 15.5
- Bundle ID: com.allneeda.app
- Firebase SDK pinned to 11.2.0 (for ARCore compatibility)
- Static frameworks linkage
- GTMSessionFetcher pinned to ~> 3.5 (MLKit compatibility)
- URL schemes: amani, allneeda
- Scene-based lifecycle with FlutterSceneDelegate
- Background mode: remote-notification only
- Entitlements: Associated domains (applinks:api-dev.allneeda.com)
- Pro Motion support enabled
- Portrait + Landscape orientations

### iOS Post-Install Patches

- Firestore execution_time compatibility patch for Firebase 11.2
- DeepAR simulator stub (arm64 dylib)
- ML Kit simulator stubs (face detection, commons)
- ML Kit linker flag stripping on simulator
- arm64 exclusion removal for Apple Silicon

### iOS Issues

- DeepAR license key exposed in Info.plist
- Google Maps API key exposed in Info.plist
- pbxproj shows IPHONEOS_DEPLOYMENT_TARGET: 13.0 but Podfile forces 15.5 (inconsistency)

---

## 18. Environment and Secrets

### CRITICAL: Hardcoded Secrets Found

| Secret | File | Severity |
|--------|------|----------|
| Twitter API Key (plaintext) | lib/social_login/social_auth_service.dart:381 | CRITICAL |
| Twitter API Secret (plaintext) | lib/social_login/social_auth_service.dart:382 | CRITICAL |
| Firebase Android API Key | lib/firebase_options.dart:53 | HIGH |
| Firebase iOS API Key | lib/firebase_options.dart:61 | HIGH |
| Google OAuth Client IDs | lib/firebase_options.dart:67-70 | HIGH |
| Google Maps API Key | android/AndroidManifest.xml, ios/Info.plist | HIGH |
| DeepAR License Key | android/AndroidManifest.xml, ios/Info.plist | HIGH |
| Facebook App ID + Token | android/strings.xml | MEDIUM |
| Placeholder Agora Token | live_repository_impl.dart:381 | MEDIUM |

### Hardcoded Dev URLs (15+ files)

- https://api-dev.allneeda.com/ (base URL scattered across files)
- localhost:3000 in QR code pages
- Private IP 10.10.10.181 in app_constants.dart
- Unsplash CDN URLs in referral repository
- Flaticon CDN URLs in live sticker sheet

### No .env System

- No .env files exist
- No environment-based configuration
- All config hardcoded in source
- .gitignore has no .env protection

---

## 19. Code Quality

### Critical Issues

| Issue | Severity | Location |
|-------|----------|----------|
| Hardcoded Twitter API secrets | CRITICAL | social_auth_service.dart:381-382 |
| Placeholder Agora token in production code | HIGH | live_repository_impl.dart:378-381 |
| No token refresh implementation | HIGH | auth_interceptor.dart:43 |
| Debug signing for release builds | HIGH | android/app/build.gradle.kts |
| ProGuard keeps everything | HIGH | proguard-rules.pro |
| ~2,196 print/debugPrint statements | HIGH | Across entire lib/ |
| Hardcoded localhost in QR code | MEDIUM | social_qr_code_page.dart:57 |
| Hardcoded private IP | MEDIUM | app_constants.dart:8 |

### High Issues

| Issue | Severity | Location |
|-------|----------|----------|
| SocialReelProvider 3,162 lines (God class) | HIGH | social_reel_provider.dart |
| SocialMediaLiveProvider 2,655 lines (God class) | HIGH | social_media_live_provider.dart |
| ChatProvider 1,521 lines | HIGH | chat_router.dart |
| app_router.dart 2,000+ lines | HIGH | app_router.dart |
| injection_container.dart 900+ lines | HIGH | injection_container.dart |
| Duplicate API URL patterns across files | HIGH | Multiple challenge/post creation files |
| Mixed Provider + GetX | MEDIUM | Throughout codebase |
| Large commented-out code blocks | MEDIUM | watermark_util.dart, app_phone_field.dart, custom_gallery_screen.dart |

### Medium Issues

| Issue | Severity | Location |
|-------|----------|----------|
| Filename typo: media_doenload_service | MEDIUM | core/download/ |
| Filename typo: permision_helper | MEDIUM | lib/permision_helper/ |
| Filename typo: tempalate_constant | MEDIUM | core/template_api/ |
| Loose files at lib/ root | MEDIUM | custom_gallery_screen.dart, etc. |
| No standardized DI pattern | MEDIUM | Mixed sl<>, Provider.of, constructor |
| SharedPreferences for user data | LOW | Multiple providers |

---

## 20. Performance

### Video Feed Performance

- No video preloading — buffering on scroll
- No video caching — re-fetches from network
- Controller creation on every new URL is expensive
- ffmpeg_kit adds ~15-30MB to binary size
- Large providers cause unnecessary rebuilds
- ~2,196 debugPrint calls impact performance

### Potential Performance Problems

- Lag from large provider rebuilds (3,000+ line providers calling notifyListeners frequently)
- Frame drops during video feed scrolling (no preloading)
- High RAM from multiple VideoPlayerControllers in memory
- Battery drain from wakelock_plus usage
- APK/IPA size from dual AR packages + ffmpeg_kit
- Slow startup from 65+ package initialization

---

## 21. Error Handling

- Centralized Failure types in core/error/
- Either<Failure, T> pattern from dartz
- AppSnackbar.showError() for user-facing errors
- debugPrint for developer logging (leaks to production)
- No centralized error boundary
- Each screen handles errors individually
- No retry logic for failed API calls
- No timeout configuration visible
- Socket reconnection handled in ChatProvider but not standardized

---

## 22. Current User Flow

```
App Launch -> main.dart (Firebase init, DI setup, GetIt registration)
  -> Splash Screen (token check)
    -> [First Launch] Onboarding -> Interest Selection -> Permissions -> Auth Welcome
    -> [Logged In] Home
    -> [Not Logged In] Auth Welcome
      -> Login -> OTP -> Home
      -> Register -> DOB -> OTP -> Home
      -> Social Login -> Home

Home (SocialMainNavigationPage):
  Feed Tab -> Scroll Reels -> Like/Comment/Share/Save
  Explore Tab -> Search -> View Results
  Create Tab -> Choose Mode -> Camera/Gallery -> Edit -> Post
  Inbox Tab -> Chat List -> Chat Detail -> Send Message
  Profile Tab -> View/Edit Profile -> Settings -> Connections

Live Flow:
  Create Tab -> Live Mode -> Configure Settings -> Start Live
  -> Multi-guest invites -> Real-time chat -> Gifts/Goals -> End -> Summary

Payment Flow:
  Profile/Studio -> Wallet -> Add Money (Stripe) -> Virtual Coins
  -> Withdraw -> Bank Card/PIN -> Processing -> Success
```

---

## 23. Important Files (Top 30)

1. lib/main.dart — App entry point, initialization
2. lib/core/navigation/app_router.dart — All routing (2000+ lines)
3. lib/core/di/injection_container.dart — Dependency injection (900+ lines)
4. lib/core/network/dio_client.dart — HTTP client setup
5. lib/core/network/auth_interceptor.dart — Auth token handling
6. lib/core/network/socket_service.dart — Socket.IO connection
7. lib/core/constants/app_constants.dart — Base URLs, keys, config
8. lib/core/services/global_video_controller.dart — Video player management
9. lib/core/services/global_feed_playback.dart — Feed playback coordination
10. lib/features/social_reels/presentation/providers/social_reel_provider.dart — Reel feed (3162 lines)
11. lib/features/live/presentation/providers/social_media_live_provider.dart — Live streaming (2655 lines)
12. lib/features/chat/presentation/providers/chat_provider.dart — Chat (1521 lines)
13. lib/core/presentation/pages/home/dashboard_page.dart — Main feed page
14. lib/core/widgets/feed_video_surface.dart — Video rendering widget
15. lib/core/widgets/feed_item_widget.dart — Feed item widget
16. lib/features/auth/presentation/auth/login_page.dart — Login
17. lib/features/auth/presentation/auth/register_page.dart — Registration
18. lib/social_login/social_auth_service.dart — Social auth (contains hardcoded secrets)
19. lib/core/utils/token_storage.dart — Token management
20. lib/core/services/firebase_push_notification_service.dart — Push notifications
21. lib/core/services/aws_s3_service.dart — File upload
22. lib/core/presentation/pages/social/posts/providers/social_create_provider.dart — Post creation
23. lib/core/presentation/pages/social/posts/create_post_service.dart — Post service
24. lib/core/presentation/pages/home/social_main_navigation_page.dart — Bottom nav
25. lib/core/themes/app_theme.dart — Theme configuration
26. lib/core/localization/app_localizations.dart — i18n
27. lib/firebase_options.dart — Firebase config (contains API keys)
28. lib/features/wallet/controller/wallet_controller.dart — Payments
29. lib/core/services/deep_link_service.dart — Deep linking
30. lib/features/live/data/repositories/live_repository_impl.dart — Live data layer

---

## 24. Current Problems

### Confirmed Problems

1. Twitter API key and secret hardcoded in plaintext (CRITICAL security)
2. No token refresh mechanism (auth will break on token expiry)
3. Debug signing config used for Android release builds
4. ProGuard rules disable all code obfuscation and shrinking
5. ~2,196 print/debugPrint statements in production code
6. Placeholder Agora token in live_repository_impl.dart
7. God classes: SocialReelProvider (3162 lines), SocialMediaLiveProvider (2655 lines)
8. No video caching or preloading in feed
9. Hardcoded dev URLs (api-dev.allneeda.com) across 15+ files
10. Hardcoded private IP (10.10.10.181) and localhost references
11. No .env file protection in .gitignore
12. Filename typos (doenload, permision, tempalate)
13. Mixed state management (Provider + GetX)
14. Hundreds of lines of commented-out code
15. 46+ TODO/FIXME comments indicating incomplete features

### Potential Problems

1. Large binary size from ffmpeg_kit + dual AR packages + 65+ dependencies
2. Memory leaks from improper VideoPlayerController disposal
3. Unnecessary widget rebuilds from large providers
4. Socket reconnection may fail silently
5. Stripe integration depends on backend endpoints that may not exist
6. Cross-posting services depend on third-party OAuth that may not be configured
7. Firebase configuration only for Android/iOS (web/macOS throw errors)
8. iOS deployment target inconsistency (13.0 in pbxproj vs 15.5 in Podfile)
9. AGP 8.9.1 may have compatibility issues with older plugins
10. Flutter 3.44.7 is very recent — plugin compatibility may be untested

---

## 25. Development Roadmap

### Priority 1: Critical Security/Build Issues

1. Move Twitter API keys to secure configuration (environment variables or backend proxy)
2. Move all hardcoded secrets to .env files and add to .gitignore
3. Fix Android release signing (create production keystore)
4. Fix ProGuard rules to actually obfuscate/shrink code
5. Remove placeholder tokens from production code

### Priority 2: Architecture

6. Break up God providers (SocialReelProvider, SocialMediaLiveProvider) into smaller, focused providers
7. Migrate GetX controllers to Provider for consistency
8. Centralize all API base URLs to a single configuration
9. Standardize DI pattern across all features
10. Move loose files at lib/ root into proper feature modules

### Priority 3: Authentication

11. Implement token refresh mechanism in auth_interceptor.dart
12. Add certificate pinning for API calls
13. Complete Apple Sign-In integration
14. Complete email verification resend logic

### Priority 4: API Integration

15. Create centralized environment configuration (.env system)
16. Remove all hardcoded dev URLs
17. Implement proper API error handling with retry logic
18. Add API timeout configuration
19. Document all API endpoints in a central location

### Priority 5: Video System

20. Implement video preloading for adjacent feed items
21. Add video caching layer
22. Optimize controller lifecycle management
23. Consider replacing ffmpeg_kit if only used for duration (use video_player info instead)

### Priority 6: Core Social Features

24. Complete cart/checkout flow
25. Implement Creator Academy
26. Complete water mark utility
27. Implement Telegram connection

### Priority 7: Performance

28. Remove all print/debugPrint statements from production code
29. Implement proper error boundaries
30. Optimize image loading and caching
31. Profile and fix unnecessary rebuilds
32. Reduce binary size by evaluating unused packages

### Priority 8: Notifications

33. Implement notification click routing
34. Add notification categories/channels
35. Implement foreground notification handling

### Priority 9: Testing

36. Increase test coverage from current 28 test files
37. Add unit tests for all providers
38. Add integration tests for critical flows
39. Add widget tests for key widgets

### Priority 10: Production Readiness

40. Set up CI/CD pipeline (basic exists in .github/workflows/ci.yml)
41. Add crashlytics/error reporting
42. Add analytics tracking
43. Performance monitoring
44. App store preparation (metadata, screenshots, privacy policy)

---

## 26. Final Summary

### PROJECT
Allneeda is a TikTok/Instagram Reels-style social video app with live streaming, chat, challenges, wallet/payments, AR effects, and creator tools. Built with Flutter targeting Android and iOS.

### ARCHITECTURE
Feature-based Clean Architecture (domain/data/presentation layers) with some inconsistencies. Mixed with legacy GetX code and loose files.

### STATE MANAGEMENT
Primary: Provider + ChangeNotifier (31 providers). Secondary: GetX (5 controllers). Tertiary: Static utility classes for media playback.

### BACKEND/API
REST API via Dio (https://api-dev.allneeda.com/), Socket.IO for real-time chat/live events, Firebase Firestore for presence. 50+ API endpoints identified.

### VIDEO
video_player package (^2.8.2) with GlobalVideoController static registry. Feed auto-play via GlobalFeedPlayback. No video caching or preloading. ffmpeg_kit for duration extraction.

### AUTH
Email/password + OTP, Google, Facebook, Twitter social login. Tokens stored in flutter_secure_storage. NO token refresh mechanism implemented. No certificate pinning.

### STORAGE
SharedPreferences for non-sensitive data. flutter_secure_storage for auth tokens. No local database (SQLite/Isar). No video caching.

### NOTIFICATIONS
Firebase Cloud Messaging for push notifications. flutter_local_notifications for upload progress. Basic implementation, no notification routing.

### THIRD-PARTY SERVICES
Agora RTC (live streaming), Stripe (payments), AWS S3 (file upload), DeepAR (AR effects), Socket.IO (real-time), Audius (music), Restream (multi-platform streaming), Google ML Kit (face detection), Google Maps (location).

### MAIN FEATURES
Reels feed, live streaming, chat, challenges/voting, wallet/payments, AR effects, stories, user profiles, social rooms, referral program, search, notifications, cross-posting.

### INCOMPLETE FEATURES
Token refresh, cart/checkout, creator academy, monetization tools, watermarks, Telegram connection, proper environment config, video caching/preloading, upload retry/cancellation.

### CRITICAL ISSUES
1. Hardcoded Twitter API secrets (CRITICAL)
2. No token refresh (HIGH)
3. Debug signing for release (HIGH)
4. ProGuard neutralized (HIGH)
5. ~2,196 debug prints (HIGH)
6. God providers 3000+ lines (HIGH)
7. No video caching (HIGH)
8. Hardcoded dev URLs everywhere (MEDIUM)
9. Mixed state management (MEDIUM)
10. No environment config system (MEDIUM)

### IMPORTANT FILES
1. lib/main.dart
2. lib/core/navigation/app_router.dart
3. lib/core/di/injection_container.dart
4. lib/core/network/dio_client.dart
5. lib/core/network/auth_interceptor.dart
6. lib/core/network/socket_service.dart
7. lib/core/constants/app_constants.dart
8. lib/core/services/global_video_controller.dart
9. lib/features/social_reels/presentation/providers/social_reel_provider.dart
10. lib/features/live/presentation/providers/social_media_live_provider.dart
11. lib/features/chat/presentation/providers/chat_provider.dart
12. lib/core/presentation/pages/home/dashboard_page.dart
13. lib/core/widgets/feed_video_surface.dart
14. lib/features/auth/presentation/auth/login_page.dart
15. lib/social_login/social_auth_service.dart
16. lib/core/utils/token_storage.dart
17. lib/core/services/firebase_push_notification_service.dart
18. lib/core/services/aws_s3_service.dart
19. lib/features/wallet/controller/wallet_controller.dart
20. lib/features/live/data/repositories/live_repository_impl.dart

### RECOMMENDED FIRST TASKS
1. Secure all hardcoded secrets (Twitter keys, API keys) using environment variables
2. Create .env configuration system and add .env to .gitignore
3. Implement token refresh in auth_interceptor.dart
4. Fix Android release signing configuration
5. Fix ProGuard rules to properly obfuscate and shrink
6. Remove all debug print statements from production code
7. Break up SocialReelProvider into smaller providers (feed, search, cache, optimistic)
8. Centralize all API base URLs into a single configuration file
9. Implement video preloading and caching for feed performance
10. Standardize on Provider (migrate GetX controllers)
