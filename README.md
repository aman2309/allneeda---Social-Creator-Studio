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

3. Configure environment:
   - Set `BASE_URL` environment variable for API endpoint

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
