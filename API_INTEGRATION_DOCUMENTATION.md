# API Integration List

**Base URL:** `https://vercel-mr-amani-backend.vercel.app`

---

## REST APIs

### 1. Authentication APIs

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 1 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/authentication/userLogin` | `/api/v2/authentication/userLogin` | Check if user exists by phone number | 4 | ✅ Integrated |
| 2 | POST | `https://vercel-mr-amani-backend.vercel.app/api/users/sendOTP` | `/api/users/sendOTP` | Send OTP to user's phone number | 11 | ✅ Integrated |
| 3 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/authentication/resendOtp` | `/api/v2/authentication/resendOtp` | Resend OTP to user | 3 | ✅ Integrated |
| 4 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/authentication/verify_otp` | `/api/v2/authentication/verify_otp` | Verify OTP and authenticate user | 10 | ✅ Integrated |
| 5 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/user/create` | `/api/v2/user/create` | Register a new user | 13 | ✅ Integrated |

### 2. User Profile APIs

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 6 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/user/getbyAuthProfile` | `/api/v2/user/getbyAuthProfile` | Get authenticated user's profile | 8 | ✅ Integrated |
| 7 | PUT | `https://vercel-mr-amani-backend.vercel.app/api/v2/user/update/{userId}` | `/api/v2/user/update/{userId}` | Update user profile information | 13 | ✅ Integrated |
| 8 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/user/qrcode/{userId}/image` | `/api/v2/user/qrcode/{userId}/image` | Get user's QR code image (Base64) | 12 | ✅ Integrated |

### 3. File Upload APIs

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 9 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/upload/loadfile` | `/api/v2/upload/loadfile` | Upload file (image/document) - Centralized upload endpoint | 15 | ✅ Integrated |

### 4. Home Services APIs

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 10 | GET | `https://vercel-mr-amani-backend.vercel.app/home-services` | `/home-services` | Get list of home services | 1 | ✅ Integrated |
| 11 | GET | `https://vercel-mr-amani-backend.vercel.app/home-services/{id}` | `/home-services/{id}` | Get specific home service details | 0 | ✅ Integrated |

### 5. Food APIs

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 12 | GET | `https://vercel-mr-amani-backend.vercel.app/food/items` | `/food/items` | Get list of food items | 1 | ✅ Integrated |
| 13 | GET | `https://vercel-mr-amani-backend.vercel.app/food/items/{id}` | `/food/items/{id}` | Get specific food item details | 0 | ✅ Integrated |
| 14 | GET | `https://vercel-mr-amani-backend.vercel.app/food/orders` | `/food/orders` | Get list of food orders | 0 | ✅ Integrated |

### 6. Shopping APIs

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 15 | GET | `https://vercel-mr-amani-backend.vercel.app/shopping/items` | `/shopping/items` | Get list of shopping items | 1 | ✅ Integrated |
| 16 | GET | `https://vercel-mr-amani-backend.vercel.app/shopping/items/{id}` | `/shopping/items/{id}` | Get specific shopping item details | 0 | ✅ Integrated |
| 17 | GET/POST/PUT/DELETE | `https://vercel-mr-amani-backend.vercel.app/shopping/cart` | `/shopping/cart` | Manage shopping cart operations | 0 | ✅ Integrated |
| 18 | GET | `https://vercel-mr-amani-backend.vercel.app/shopping/orders` | `/shopping/orders` | Get list of shopping orders | 0 | ✅ Integrated |

### 7. IT Services APIs

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 19 | GET | `https://vercel-mr-amani-backend.vercel.app/it-services` | `/it-services` | Get list of IT services | 1 | ✅ Integrated |
| 20 | GET | `https://vercel-mr-amani-backend.vercel.app/it-services/{id}` | `/it-services/{id}` | Get specific IT service details | 0 | ✅ Integrated |

### 8. Social Features APIs

#### 8.1 Social Reels

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 21 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/Reel/create` | `/api/v2/Reel/create` | Create a new reel/post | 7 | ✅ Integrated |
| 22 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/Reel/getAll` | `/api/v2/Reel/getAll` | Get all reels with pagination | 9 | ✅ Integrated |
| 23 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/Reel/getByAuth` | `/api/v2/Reel/getByAuth` | Get reels created by authenticated user | 8 | ✅ Integrated |
| 24 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/Reel_Like/create` | `/api/v2/Reel_Like/create` | Like or unlike a reel | 18 | ✅ Integrated |
| 25 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/Reel_share/create` | `/api/v2/Reel_share/create` | Share a reel | 18 | ✅ Integrated |

#### 8.2 Social Reel Comments

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 26 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/Reel_Comment/getAll` | `/api/v2/Reel_Comment/getAll` | Get all comments for reels | 2 | ✅ Integrated |
| 27 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/Reel_Comment/getById/{id}` | `/api/v2/Reel_Comment/getById/{id}` | Get specific comment details | 1 | ✅ Integrated |
| 28 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/Reel_Comment/create` | `/api/v2/Reel_Comment/create` | Create a new comment on a reel | 2 | ✅ Integrated |

#### 8.3 Social Rooms

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 29 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/Room_Categories//getAll` | `/api/v2/Room_Categories//getAll` | Get all room categories | 11 | ✅ Integrated |
| 30 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/Rooms/getByRoomCategoryId/{categoryId}` | `/api/v2/Rooms/getByRoomCategoryId/{categoryId}` | Get rooms filtered by category | 9 | ✅ Integrated |
| 31 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/Rooms/getByAuth` | `/api/v2/Rooms/getByAuth` | Get rooms created by authenticated user | 8 | ✅ Integrated |

#### 8.4 Social Profile

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 32 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/ProfilePage/create` | `/api/v2/ProfilePage/create` | Create a social profile page | 8 | ✅ Integrated |

#### 8.5 Influencer

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 33 | POST | `https://vercel-mr-amani-backend.vercel.app/api/v2/Influencer/create` | `/api/v2/Influencer/create` | Submit influencer application | 8 | ✅ Integrated |

### 9. Help & Support APIs

| # | Method | Full URL | Endpoint | Description | Usage Count | Status |
|---|--------|---------|----------|-------------|------------|--------|
| 34 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/Privacy_Policy/getAll` | `/api/v2/Privacy_Policy/getAll` | Get all privacy policy documents | 6 | ✅ Integrated |
| 35 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/FAQ/getAll` | `/api/v2/FAQ/getAll` | Get all frequently asked questions | 16 | ✅ Integrated |
| 36 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/ContactUs/getAll` | `/api/v2/ContactUs/getAll` | Get contact information | 13 | ✅ Integrated |
| 37 | GET | `https://vercel-mr-amani-backend.vercel.app/api/v2/Help_Support_AboutApp/getAll` | `/api/v2/Help_Support_AboutApp/getAll` | Get about app information | 7 | ✅ Integrated |
| 38 | POST | `https://vercel-mr-amani-backend.vercel.app/api/ReportAnIssue/create` | `/api/ReportAnIssue/create` | Submit a report/issue | 16 | ✅ Integrated |

---

## WebSocket/Socket.IO Integration

### Connection Details
- **Server URL:** `https://vercel-mr-amani-backend.vercel.app`
- **Library:** `socket_io_client: ^2.0.3+1`
- **Transport:** WebSocket with polling fallback
- **Authentication:** JWT Bearer token

### Client → Server Events (Emitted)

| # | Event Name | Full URL/Connection | Description | Usage Count | Status |
|---|------------|---------------------|-------------|------------|--------|
| 1 | `send_message` | `wss://vercel-mr-amani-backend.vercel.app` | Send a chat message | 5 | ✅ Integrated |
| 2 | `typing` | `wss://vercel-mr-amani-backend.vercel.app` | Send typing indicator | 3 | ✅ Integrated |
| 3 | `get_chat_history` | `wss://vercel-mr-amani-backend.vercel.app` | Request chat history with a user | 2 | ✅ Integrated |
| 4 | `get_online_users` | `wss://vercel-mr-amani-backend.vercel.app` | Request list of online users | 1 | ✅ Integrated |
| 5 | `check_user_online` | `wss://vercel-mr-amani-backend.vercel.app` | Check if a specific user is online | 2 | ✅ Integrated |

### Server → Client Events (Listened)

| # | Event Name | Full URL/Connection | Description | Usage Count | Status |
|---|------------|---------------------|-------------|------------|--------|
| 6 | `connect` | `wss://vercel-mr-amani-backend.vercel.app` | Socket connection established | 1 | ✅ Integrated |
| 7 | `disconnect` | `wss://vercel-mr-amani-backend.vercel.app` | Socket disconnected | 1 | ✅ Integrated |
| 8 | `connected` | `wss://vercel-mr-amani-backend.vercel.app` | Server confirms connection with user data | 1 | ✅ Integrated |
| 9 | `receive_message` | `wss://vercel-mr-amani-backend.vercel.app` | Receive a new message | 1 | ✅ Integrated |
| 10 | `message_sent` | `wss://vercel-mr-amani-backend.vercel.app` | Confirmation that message was sent | 1 | ✅ Integrated |
| 11 | `user_typing` | `wss://vercel-mr-amani-backend.vercel.app` | User typing indicator | 1 | ✅ Integrated |
| 12 | `chat_history` | `wss://vercel-mr-amani-backend.vercel.app` | Chat history response | 1 | ✅ Integrated |
| 13 | `online_users` | `wss://vercel-mr-amani-backend.vercel.app` | List of online users | 1 | ✅ Integrated |
| 14 | `user_online_status` | `wss://vercel-mr-amani-backend.vercel.app` | Specific user's online status | 1 | ✅ Integrated |
| 15 | `user_connected` | `wss://vercel-mr-amani-backend.vercel.app` | User came online | 1 | ✅ Integrated |
| 16 | `user_disconnected` | `wss://vercel-mr-amani-backend.vercel.app` | User went offline | 1 | ✅ Integrated |
| 17 | `error` | `wss://vercel-mr-amani-backend.vercel.app` | Server error occurred | 1 | ✅ Integrated |
| 18 | `connect_error` | `wss://vercel-mr-amani-backend.vercel.app` | Connection error | 1 | ✅ Integrated |

---

## Summary

### REST APIs
- **Total:** 38 endpoints
- **Total Usage Count:** 195+ references in codebase
- **By Category:**
  - Authentication: 5 endpoints (41 uses)
  - User Profile: 3 endpoints (33 uses)
  - File Upload: 1 endpoint (15 uses)
  - Home Services: 2 endpoints (1 use)
  - Food: 3 endpoints (1 use)
  - Shopping: 4 endpoints (1 use)
  - IT Services: 2 endpoints (1 use)
  - Social Features: 13 endpoints (82 uses)
  - Help & Support: 5 endpoints (58 uses)

### WebSocket Events
- **Total:** 18 events
- **Total Usage Count:** 18+ references in codebase
- **Client → Server:** 5 events (13 uses)
- **Server → Client:** 13 events (13 uses)

### Grand Total
- **REST APIs:** 38 endpoints
- **WebSocket Events:** 18 events
- **Total Integrations:** 56
- **Total Code References:** 213+

---

## Implementation Files

### Core Network
- `lib/core/network/api_endpoints.dart` - All endpoint definitions
- `lib/core/network/api_client.dart` - Dio HTTP client
- `lib/core/network/dio_client.dart` - Dio wrapper
- `lib/core/network/socket_service.dart` - Socket.IO service
- `lib/core/network/auth_interceptor.dart` - Authentication interceptor
- `lib/core/network/api_interceptors.dart` - Error handling interceptor

### Feature Data Sources
- `lib/features/auth/data/datasources/auth_remote_data_source_impl.dart`
- `lib/features/user_profile/data/datasources/user_profile_remote_data_source_impl.dart`
- `lib/features/file_upload/data/datasources/file_upload_remote_data_source_impl.dart`
- `lib/features/food/data/datasources/food_remote_data_source_impl.dart`
- `lib/features/shopping/data/datasources/shopping_remote_data_source_impl.dart`
- `lib/features/it_services/data/datasources/it_services_remote_data_source_impl.dart`
- `lib/features/social_reels/data/datasources/social_reel_remote_data_source_impl.dart`
- `lib/features/social_reel_comments/data/datasources/social_reel_comment_remote_data_source_impl.dart`
- `lib/features/social_rooms/data/datasources/room_remote_data_source_impl.dart`
- `lib/features/social_rooms/data/datasources/room_category_remote_data_source_impl.dart`
- `lib/features/social_profile/data/datasources/social_profile_remote_data_source_impl.dart`
- `lib/features/influencer/data/datasources/influencer_remote_data_source_impl.dart`
- `lib/features/privacy_policy/data/datasources/privacy_policy_remote_data_source_impl.dart`
- `lib/features/privacy_policy/data/datasources/faq_remote_data_source_impl.dart`
- `lib/features/privacy_policy/data/datasources/contact_us_remote_data_source_impl.dart`
- `lib/features/privacy_policy/data/datasources/about_app_remote_data_source_impl.dart`
- `lib/features/privacy_policy/data/datasources/report_issue_remote_data_source_impl.dart`
- `lib/features/chat/data/datasources/socket_data_source_impl.dart`

---

**Last Updated:** 2025-01-27
