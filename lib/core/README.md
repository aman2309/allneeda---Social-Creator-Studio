# Core Module

The core module contains shared functionality used across all features in the application.

## Structure

```
core/
├── analytics/          # Analytics service interfaces and implementations
├── constants/          # App-wide constants (API URLs, storage keys, etc.)
├── di/                 # Dependency injection container
├── error/              # Error handling and failure classes
├── localization/       # Localization setup and translation files
├── monitoring/         # Crash reporting and monitoring
├── network/            # Network layer (Dio client, interceptors, endpoints)
├── navigation/         # Centralized routing and navigation
├── notifications/      # Push notification service
├── payments/           # Payment service interfaces
├── themes/             # App theming (colors, typography, icons)
├── utils/               # Utility functions (validators, formatters, logger)
└── widgets/            # Shared reusable widgets
```

## Guidelines

- **Shared Code Only**: Only place code here that is used by multiple features or is truly app-wide
- **No Feature-Specific Logic**: Core should not contain feature-specific business logic
- **Reusable Components**: All widgets and utilities should be generic and reusable
- **Documentation**: All public APIs should be well-documented

## Usage

Import core modules using:

```dart
import 'package:mr_amani_customer_app/core/...';
```

## Ownership

The core module is maintained by the platform team and should follow strict architectural guidelines.

