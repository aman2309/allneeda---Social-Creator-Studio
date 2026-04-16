# API Integration Structure

## Overview
This project follows **Clean Architecture** with a layered approach for API integration using **Dio** as the HTTP client.

## Architecture Layers

### 1. Core Network Layer (`lib/core/network/`)

#### **Endpoints** (`endpoints.dart`)
- Centralized endpoint definitions
- Base URL configuration
- All API routes grouped by feature (Auth, User, Services, etc.)
- Helper method for path parameter replacement

#### **DioClient** (`dio_client.dart`)
- Wrapper around Dio HTTP client
- Provides generic methods: `get()`, `post()`, `put()`, `delete()`
- Configures interceptors for logging and authentication
- Sets base URL, timeouts, and status validation

#### **AuthInterceptor** (`auth_interceptor.dart`)
- Automatically adds Bearer token to request headers
- Handles 401 errors (token expiration)
- Redirects to login on unauthorized access
- Skips auth for login/register endpoints

#### **NetworkInfo** (`network_info.dart`)
- Checks internet connectivity before API calls

### 2. Data Layer (`lib/features/{feature}/data/`)

#### **Remote Data Sources** (`datasources/`)
- Make actual API calls using `DioClient`
- Use `Endpoints` for URL construction
- Parse JSON responses into models
- Throw custom exceptions (`ServerException`, `NotFoundException`)

#### **Models** (`models/`)
- Data transfer objects (DTOs)
- JSON serialization/deserialization
- `fromJson()` and `toJson()` methods

#### **Repository Implementations** (`repositories/`)
- Implement domain repository interfaces
- Call remote data sources
- Handle network connectivity checks
- Map exceptions to failures
- Manage local storage (tokens, user data)

### 3. Domain Layer (`lib/features/{feature}/domain/`)

#### **Repository Interfaces** (`repositories/`)
- Abstract contracts for data operations
- Return `Either<Failure, Data>` using Dartz

#### **Use Cases** (`usecases/`)
- Business logic for specific operations
- Call repository methods
- Single responsibility principle

### 4. Dependency Injection (`lib/core/injection_container.dart`)

- Uses **GetIt** for service locator pattern
- Registers all dependencies:
  - Core services (Dio, Logger, Connectivity)
  - Data sources
  - Repositories
  - Use cases
  - Controllers

## Flow Example

```
Controller → UseCase → Repository → RemoteDataSource → DioClient → API
                ↓
            NetworkInfo (connectivity check)
                ↓
            AuthInterceptor (adds token)
                ↓
            Error Handling → Failure → Either<Failure, Data>
```

## Key Components

- **Dio**: HTTP client library
- **GetIt**: Dependency injection
- **Dartz**: Functional programming (Either for error handling)
- **Secure Storage**: Token and user data persistence
- **Error Handling**: Custom exceptions and failures

## Best Practices

1. All endpoints defined in `Endpoints` class
2. All API calls go through `DioClient`
3. Authentication handled automatically via interceptor
4. Network connectivity checked before requests
5. Errors mapped to domain failures
6. Clean separation: Data → Domain → Presentation
7. When any API body requires a file or image URL, first upload the file using the centralized upload endpoint (`ApiEndpoints.uploadFile` → `/api/v2/upload/loadfile`) and then pass the returned URL (`data.location` or `data.url`) in the actual API request body. Do not send local file paths or raw file data directly in feature APIs.

