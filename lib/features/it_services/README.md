# IT Services Feature

This feature handles all IT services functionality including service listings, bookings, and support.

## Architecture

This feature follows Clean Architecture principles with three layers:

### Domain Layer
- **Entities**: Pure business objects (e.g., `ItService`)
- **Repositories**: Repository interfaces defining data contracts
- **Use Cases**: Business logic operations (e.g., `GetItServices`)

### Data Layer
- **Models**: Data transfer objects extending entities
- **Data Sources**: Remote and local data sources
- **Repository Implementations**: Concrete implementations of domain repositories

### Presentation Layer
- **Providers**: State management using Provider pattern
- **Pages**: Screen widgets
- **Widgets**: Feature-specific UI components

## Structure

```
it_services/
├── domain/
│   ├── entities/          # Business entities
│   ├── repositories/     # Repository interfaces
│   └── usecases/          # Business logic use cases
├── data/
│   ├── models/            # Data models
│   ├── datasources/       # Remote and local data sources
│   └── repositories/      # Repository implementations
└── presentation/
    ├── providers/         # State management
    ├── pages/             # Screen widgets
    └── widgets/           # Feature-specific widgets
```

## Guidelines

1. **Domain Independence**: Domain layer should not depend on data or presentation layers
2. **Use Cases**: All business logic should be in use cases
3. **Error Handling**: Use `Either<Failure, T>` pattern for error handling
4. **State Management**: Use Provider for state management
5. **Testing**: Write unit tests for use cases and widget tests for UI

## Ownership

This feature is owned by the **IT Services Team**.

## Adding New Functionality

1. Define entity in `domain/entities/`
2. Create repository interface in `domain/repositories/`
3. Implement use case in `domain/usecases/`
4. Create data model in `data/models/`
5. Implement data sources in `data/datasources/`
6. Implement repository in `data/repositories/`
7. Create provider in `presentation/providers/`
8. Create UI in `presentation/pages/` and `presentation/widgets/`

