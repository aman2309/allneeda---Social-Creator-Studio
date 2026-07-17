# Mr. Amani Customer App

A Flutter mobile application built with Clean Architecture principles following feature-based organization.

## Architecture

This app follows **Feature-based Clean Architecture** where:

- Each feature has its own `domain`, `data`, and `presentation` layers
- Core module contains shared functionality
- State management uses Provider pattern
- Error handling uses `Either<Failure, T>` pattern with `dartz`
- Dependency injection uses `get_it`

## Project Structure

```
lib/
├── core/                    # Shared functionality
│   ├── analytics/          # Analytics services
│   ├── constants/          # App constants
│   ├── di/                 # Dependency injection
│   ├── error/              # Error handling
│   ├── localization/       # Localization
│   ├── monitoring/         # Crash reporting
│   ├── network/            # Network layer
│   ├── navigation/         # Routing
│   ├── notifications/      # Push notifications
│   ├── payments/           # Payment services
│   ├── themes/             # Theming
│   ├── utils/              # Utilities
│   └── widgets/            # Shared widgets
│
├── features/               # Feature modules
│   ├── home_services/     # Home services feature
│   ├── food/              # Food feature
│   ├── shopping/          # Shopping feature
│   └── it_services/       # IT services feature
│
└── main.dart               # App entry point
```

## Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure API (one place):
   - Edit `lib/core/constants/app_constants.dart`
   - Set `useServerApi = true` for remote (`api-dev.allneeda.com`), or `false` for local
   - When local, set `localHost` to your PC LAN IP (or `10.0.2.2` on Android emulator)
   - Local routes `/auth/*` → `:3001`, `/social/*` → `:3003` (auth + social must be running)

5. Run the app:
   ```bash
   flutter run
   ```

## Key Features

- **Feature-based Architecture**: Clean separation of concerns
- **State Management**: Provider pattern for consistent state management
- **Error Handling**: Centralized error handling with Failure classes
- **Network Layer**: Dio-based API client with interceptors
- **Theming**: Light and dark theme support
- **Localization**: Multi-language support (English, Arabic)
- **Testing**: Unit and widget tests structure

## Daily Change Log

2026-07-18
- API: local mode routes `/auth`→:3001 and `/social`→:3003 via interceptor
- API: set `localHost` + `useServerApi=false` for local microservices
- API: centralized `useServerApi` true/false toggle in `app_constants.dart`

2026-07-17
- Android: force JVM 17 for all plugins without afterEvaluate (fix Gradle evaluate error)
- Android: force JVM 17 for all plugins (fix flutter_facebook_auth Java/Kotlin mismatch)

2026-06-04
- Become influencer: per-field validation under bank, identity, tax, business docs
- Become influencer: require all three business documents before create
- Connect page: switch off DELETE connection, switch on OAuth connect flow
- TikTok connect: verify JSON, always save access/refresh tokens to connections
- TikTok verify parser reads `data` tokens; publish logs bundle.social errors

2026-06-03
- TikTok connect: v2 generateTiktokAuthUrl + verifyTiktokToken; publish via postToTiktok
- TikTok Reel shareTo sends tiktokOptions; manual cross-post skips duplicate tiktok
- X cross-post connect: v2 generateTwitterAuthUrl + verifyTwitterToken OAuth flow
- X cross-post publish sends `media.mediaUrl` for video targets
- AR post: persist media before upload, optional effect thumbnail, feed preview while posting
- AR post upload: JPEG normalize, no mirror flip, file checks, upload timeout, clear failed "Posting..."
- DeepAR filter swipe: hot-swap effects without dispose; serialized SDK ops; stuck loader timeout
- DeepAR capture: wait for preview ready before photo/video; fix camera conflicts and crashes
- DeepAR license keys centralized; watermark needs paid DeepAR production plan

2026-06-02
- YouTube OAuth: verify token, save connection, refresh connections list
- YouTube auto-share via Reel `shareTo`; manual publish skips YouTube

2026-06-01
- YouTube connect uses v2 generateYoutubeAuthUrl + verifyYoutubeToken OAuth flow
- TikTok cross-post connect (OAuth) and publish via unified targets + video media
- cross-posting APIs use flyweistechnologies base URL; connections parse `data.connections`
- cross-post publish sends all selected targets (X, YouTube, etc.) with `media.type: video`

2026-05-30
- single post screen back button navigation fixed
- inbox notifications pagination with infinite scroll

2026-05-27
- business tags ordered as: API list first, then static master tags
- business tags switched to local categorized master list (no API dependency)
- share message link updated to api-dev.allneeda.com/api/post/{id}
- deep link supports api-dev.allneeda.com/api/post/{id}
- help and feedback FAQs wired to getAll API
- Agora live join -17 fix (leave channel before retry)
- home feed: text post covers render without cropping (BoxFit.contain)

2026-05-26
- social create camera restores after filters

2026-05-25
- explore reel initial view count parsing fixed
- explore reel view count API wired
- friend request already-sent toast handled
- location permission gate applied across location features

2026-05-22
- inbox: ended live invitations hide Accept/Reject and show ended message
- profile: no stale name/content after login with another user until API loads
- logout: navigate to login immediately, clear storage in background
- profile unfollow: resolve user id with loader (no error snackbar), preload friends
- profile unfollow: optimistic UI (feed/friends update instantly, API in background)
- home feed: show Follow again after unfollow on profile (sync follow state)
- profile unfollow: pass target user mongo id from followings, not auth user id
- inbox: tap navigation for like/share/comment notifications and profile on avatar

2026-05-21
- reel options: captions and translation enabled by default
- API base URL: `IS_PROD=true` uses api-dev.allneeda.com; otherwise legacy flyweistechnologies host

2026-05-20
- google sign-in: config error snackbar; direct authenticate only (no silent cancel)
- google sign-in: single init, serverClientId, reauth retry flow
- Google Maps API key updated (Android, iOS, app_constants)
- reel share sheet: report, not interested, save video wired to Reel APIs
- reel report: PUT /Reel/report/:id; saved/reports list pagination params
- referral APIs: screen, code lookup, apply-code, send-invite; invite/refer UI wired to live data
- deactivate account: `/api/v2/user/deactivate/*` (info, request-otp, verify-otp, confirm); optional info bullets from GET
- dashboard top tabs: removed vertical dividers; tighter icon columns (flex); no per-cell horizontal padding
- dashboard top tabs: full labels (FittedBox, no ellipsis); underline width matches scaled text
- dashboard top tabs: equal-width segments, faint dividers, full-width bar (Figma / device-scaled spacing)
- text post style screen: eight Figma-style story templates plus original gradient/solid presets (charcoal damask, sunset, teal, four solids); export parity
- text post style preview sheet: less horizontal margin (Figma)
- text post style screen aligned to Figma (coral canvas, overlay toolbar, preview thumbnails)
- profile tab auto-refreshes on visit (no pull-to-refresh needed)

2026-05-19
- create post more options toggles always returned on sheet dismiss and sent as true/false to Reel create API
- reel player: stream-first fast start, poster while buffering, background cache
- profile grid in-memory cache; no reload on bottom-nav return
- feed video OOM fix: release off-screen players, one carousel decoder, serial downloads

2026-05-18
- friend request accept/reject no longer calls mark-as-read (avoids notification not found)
- YouTube cross-post uploads video via loadfile before publish API (server videoPath)
- YouTube cross-post publish sends non-empty `content` (caption or title fallback)

2026-05-16
- new post reel create validation (caption/description required, optional title omitted when empty)
- create user API sends countryCode with phoneNo (signup)
- auth phone login/OTP APIs send countryCode with phoneNo
- social create post audio text overlay preview and editor background fixed
- audio post text overlay cover image upload and feed display fixed
- audio feed keeps mic/waveform UI with text overlay layered on background
- audio text overlay drag on dedicated preview screen after text editor Done

2026-05-15
- upgraded mobile_scanner to 7.x; iOS Podfile pins Firebase 11.2.0 and GTMSessionFetcher ~> 3.5 for CocoaPods (ARCore, ML Kit, Google Sign-In)
- social create reopens front camera after leaving filter/AR camera release flow
- social text overlay stores font family so preview and export match the editor
- social create page camera stack uses overlay font (fix Poppins-only widget)
- social text overlay default position respects left/center/right alignment

2026-01-21
- social profile drafts tab loads reel drafts via /api/v2/ReelDraft/getByAuth

2025-12-15
- social create video tab records video via camera and posts using reel flow

2025-12-15
- social create post page shows loading state while uploading and creating reel

2025-12-15
- social create post page wired to Reel create API with upload file integration

2025-12-15
- social create page photo capture uses current view instead of opening system camera

2025-12-15
- social create page UI updated with camera and live modes
- new reusable social capture and live widgets added
- social camera background and overlay widgets created
- social templates and mode selector components structured for reuse

## Development Guidelines

### Adding a New Feature

1. Create feature directory in `lib/features/`
2. Follow the three-layer structure:
   - `domain/` - Entities, repositories, use cases
   - `data/` - Models, data sources, repository implementations
   - `presentation/` - Providers, pages, widgets
3. Register routes in `core/navigation/app_router.dart`
4. Register providers in `lib/main.dart`
5. Register dependencies in `core/di/injection_container.dart`

### Code Style

- Follow Flutter/Dart style guide
- Use meaningful variable and function names
- Add documentation for public APIs
- Write tests for business logic and UI

### Testing

Run tests:
```bash
flutter test
```

Generate mock files:
```bash
flutter pub run build_runner build
```

## Feature Ownership

- **Home Services**: Home Services Team
- **Food**: Food Team
- **Shopping**: Shopping Team
- **IT Services**: IT Services Team
- **Core**: Platform Team

## Versioning

Follow semantic versioning: `MAJOR.MINOR.PATCH`

## CI/CD

The project uses Git branching model:
- `main` - Production releases
- `develop` - Development branch
- `release/*` - Release branches
- `feature/*` - Feature branches

## License

[Add your license here]

## Contact

[Add contact information here]
