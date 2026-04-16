# Mr. Amani Customer App - Project Overview

**Last Updated:** 2026-01-22
**Project:** Mr Amani Customer App Integration
**Architecture:** Clean Architecture with MVVM + Repository Pattern
**State Management:** Provider
**Networking:** Dio + Socket.IO

---

## Table of Contents

1. [Third-Party Credentials](#1-third-party-credentials)
2. [Code Flow & Architecture](#2-code-flow--architecture)
3. [API Routes & Features Status](#3-api-routes--features-status)
4. [Current Backlog & Status](#4-current-backlog--status)

---

## 1. Third-Party Credentials

### Agora.io (Live Streaming & Video Calls)

**Purpose:** Real-time video streaming, live broadcasts, video calls, and RTMP media push to external platforms.

| Credential | Value | Location |
|------------|-------|----------|
| App ID | `1c6504cd50c3409abd842038110c344c` | backend/agoraTokenController.js |
| App Certificate | `1097cd5c8caa43bb93a0ce3967cfa968` | backend/agoraTokenController.js |
| Customer ID | `936699faa480471b87d56962e3c5e61e` | backend/agoraTokenController.js |
| Customer Secret | `07e2a5a0610b4590bd92244b822d8bc1` | backend/agoraTokenController.js |

**Services Used:**
- RTC (Real-Time Communication) for live streaming
- Token generation for secure channel access
- RTMP Converter API for media push to external platforms (Restream, YouTube, etc.)

---

### Stripe (Payment Processing)

**Purpose:** Credit card payments, payment intents, and payment method management.

| Credential | Value | Location |
|------------|-------|----------|
| Publishable Key (TEST) | `pk_test_51SajwUJ0lKu9cHYBFoE6gaPDQc2fgEl2sIjG6rcfmNXUWTFJrWxYZfyBwAKqXjvkOSwPEXldBp1Vy9jVX7YTAQWq00K9KfLcdB` | lib/core/constants/app_constants.dart |

**Note:** This is a TEST key. Production key must be configured separately before release.

**Services Used:**
- Payment Intents API for order payments
- Payment confirmation and processing

---

### Google Maps (Location Services)

**Purpose:** Maps display, location services, geocoding, and address selection.

| Credential | Value | Location |
|------------|-------|----------|
| API Key | `AIzaSyC-bI0hcm2UXFvNpthe8UkZEhcaUbpRnmk` | lib/core/constants/app_constants.dart, android/app/src/main/AndroidManifest.xml, ios/Runner/Info.plist |

**Services Used:**
- Maps SDK for displaying maps
- Geocoding for address lookup
- Places API for location search

---

### AWS S3 (Cloud File Storage)

**Purpose:** Cloud storage for user-uploaded files including images, videos, and documents.

| Credential | Value | Location |
|------------|-------|----------|
| Region | `ap-south-1` | lib/core/services/aws_s3_service.dart |
| Bucket Name | `triaxxss` | lib/core/services/aws_s3_service.dart |
| Access Key ID | `AKIAQT46LI6Y37VKWJ5I` | lib/core/services/aws_s3_service.dart |
| Secret Access Key | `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` | lib/core/services/aws_s3_service.dart |

**Services Used:**
- S3 Upload for images (profile pictures, reel media)
- S3 Upload for videos (reels, stories)
- S3 Upload for documents

---

### DeepAR (AR Filters & Effects)

**Purpose:** Augmented reality filters and effects for social media camera.

| Platform | License Key | Location |
|----------|-------------|----------|
| Android | `a421e5451660214da1f26716aad69514545fb4ce892f98276c68f8421c06c59d861c871121177350` | android/app/src/main/AndroidManifest.xml |
| iOS | `d96ded4d94dde3f10fbe5ae153f9dfa00581f9abf463902feed53afeb24af86a7f33cda570c93e35` | ios/Runner/Info.plist |

**Assets Location:** `assets/deepar_effects/` (20+ effect files)

---

### Restream.io (Multi-Platform Streaming)

**Purpose:** OAuth-based integration to stream simultaneously to multiple platforms (YouTube, Facebook, Twitch, etc.).

| Credential | Value | Location |
|------------|-------|----------|
| Client ID | `2a87c24d-21e9-4145-a02f-064da485be8c` | lib/core/services/restream_oauth_service.dart |
| Client Secret | `fbf26bd8-43c1-4bf4-91e8-0109b23e9991` | lib/core/services/restream_oauth_service.dart |
| Redirect URI | `amani://oauth/callback` | lib/core/services/restream_oauth_service.dart |
| Default RTMP URL | `rtmp://live.restream.io/live` | lib/core/services/restream_service.dart |

**OAuth Scopes:** profile.default.read, channels.default.read, stream.default.read

---

### Backend API Configuration

| Configuration | Value | Location |
|---------------|-------|----------|
| Base URL | `https://amani-backend.vercel.app` | lib/core/constants/app_constants.dart |
| Socket.IO Server | Same as Base URL | lib/core/network/socket_service.dart |
| Connection Timeout | 60 seconds | lib/core/constants/app_constants.dart |
| Receive Timeout | 60 seconds | lib/core/constants/app_constants.dart |

**Note:** Base URL can be overridden via `BASE_URL` environment variable at build time.

---

### Local Storage Keys (SharedPreferences)

| Key | Purpose | Location |
|-----|---------|----------|
| `auth_token` | JWT authentication token | lib/core/constants/app_constants.dart |
| `refresh_token` | Token refresh capability | lib/core/constants/app_constants.dart |
| `user_id` | Cached user ID | lib/core/constants/app_constants.dart |
| `language` | App language preference | lib/core/constants/app_constants.dart |
| `theme` | App theme preference | lib/core/constants/app_constants.dart |
| `is_influencer` | Influencer status flag | lib/core/constants/app_constants.dart |
| `selected_profile_name` | Social profile name | lib/core/constants/app_constants.dart |
| `selected_profile_image_path` | Social profile image | lib/core/constants/app_constants.dart |
| `social_rooms_dialog_shown` | First-time dialog flag | lib/core/constants/app_constants.dart |

---

## 2. Code Flow & Architecture

### Overall Architecture Pattern

The application follows **Clean Architecture** with clear separation of concerns across four distinct layers:

**Presentation Layer**
- Contains UI components (Pages, Widgets)
- State management using Provider (ChangeNotifier)
- Handles user interactions and UI updates
- Location: `lib/core/presentation/` and `lib/features/*/presentation/`

**Domain Layer**
- Contains business logic and entities
- Defines repository interfaces (contracts)
- Contains use cases that orchestrate business operations
- Location: `lib/features/*/domain/`

**Data Layer**
- Implements repository interfaces
- Contains data models (JSON serializable)
- Manages data sources (remote and local)
- Location: `lib/features/*/data/`

**Network Layer**
- Handles HTTP communication via Dio
- Manages WebSocket connections via Socket.IO
- Contains interceptors for auth and error handling
- Location: `lib/core/network/`

---

### Request Flow (Example: Creating a Reel Post)

**Step 1: User Interaction**
- User taps "Post" button on the Social Create Page
- The page calls the corresponding method on the Provider

**Step 2: Provider Processing**
- Provider receives the request and updates loading state
- Calls the appropriate Use Case with required parameters
- Notifies listeners to show loading indicator in UI

**Step 3: Use Case Execution**
- Use Case validates input and executes business logic
- Calls the Repository interface method
- Returns Either type (success or failure)

**Step 4: Repository Implementation**
- Checks network connectivity
- Calls the Remote Data Source
- Handles any caching if applicable
- Converts Model to Entity for domain layer

**Step 5: Remote Data Source**
- Uses DioClient to make HTTP request
- Sends POST request to `/api/v2/Reel/create`
- Parses JSON response into Model

**Step 6: Network Layer (Dio)**
- AuthInterceptor adds Bearer token to request headers
- ApiInterceptors handles errors and converts to exceptions
- PrettyDioLogger logs request/response for debugging
- Makes actual HTTP call to backend

**Step 7: Response Flow (Reverse)**
- Data Source parses JSON response into Model
- Repository converts Model to Entity
- Use Case returns Either with success or failure
- Provider updates state and calls notifyListeners()
- UI rebuilds to show new data or error message

---

### Live Streaming Flow (Agora + Restream)

**Step 1: Initialization**
- User selects "Live with Video" mode on Social Create Page
- If Restream is selected, OAuth flow authenticates with Restream
- RestreamOAuthService fetches stream key and connected platforms
- RestreamService stores RTMP URL and stream key

**Step 2: Starting Live Stream**
- SocialLiveStreamingManager orchestrates the process
- Calls `SocialMedia_Live/create` API to create live entry and get Agora credentials
- LiveStreamingService initializes Agora RTC Engine
- Joins Agora channel with publisher role using returned token

**Step 3: Starting Restream (RTMP Push)**
- After channel join callback confirms success
- If Restream is enabled, calls backend `startMediaPush` endpoint
- Backend creates RTMP Converter via Agora REST API
- Converter includes broadcaster's UID in layout configuration
- Agora server-side pushes video stream to Restream RTMP URL
- Restream distributes to connected platforms (YouTube, Facebook, etc.)

**Step 4: During Live Stream**
- Local camera preview shows via Agora's RTC Engine
- Audio and video are published to Agora channel
- RTMP Converter captures and pushes to external platforms
- UI shows recording timer and Restream status indicator

**Step 5: Stopping Live Stream**
- Calls backend `stopMediaPush` to delete RTMP Converter
- Leaves Agora channel
- Calls `SocialMedia_Live/delete` API to end live session
- Releases Agora engine resources

---

### Real-Time Chat Flow (Socket.IO)

**Step 1: Connection**
- SocketService connects to server with auth token
- Server validates token and registers user
- Connection status events are emitted

**Step 2: Sending Messages**
- User types message and taps send
- App emits `send_message` event with message data
- Server processes and stores message
- Server emits `message_sent` confirmation

**Step 3: Receiving Messages**
- Server emits `receive_message` to recipient
- App receives event and updates chat state
- UI rebuilds to show new message

**Step 4: Typing Indicators**
- User starts typing, app emits `typing` event
- Server broadcasts `user_typing` to recipient
- Recipient's UI shows typing indicator

**Step 5: Online Status**
- App can request online users via `get_online_users`
- Server emits `online_users` with list
- `user_connected` and `user_disconnected` events track status changes

---

### Payment Flow (Stripe)

**Step 1: Cart Checkout**
- User reviews cart and taps checkout
- App calls `Cart/getByAuth` to get current cart

**Step 2: Payment Intent Creation**
- App calls backend `stripe/create-payment-intent`
- Backend creates Stripe PaymentIntent with amount
- Returns client secret to app

**Step 3: Payment Sheet**
- Stripe SDK presents payment sheet
- User enters card details
- Stripe handles 3D Secure if required

**Step 4: Payment Confirmation**
- App calls backend `stripe/confirm-payment-intent`
- Backend confirms payment with Stripe
- On success, creates order via `Order_Now/create`

**Step 5: Order Completion**
- Order is created with paid status
- Cart is cleared
- User sees order confirmation

---

### Error Handling Flow

**HTTP Error Occurs (4xx/5xx)**
- Dio throws DioException
- ApiInterceptors intercepts the error
- Converts to custom ServerException with user-friendly message
- Shows error snackbar via AppSnackbar utility

**Repository Level**
- Catches ServerException
- Maps to Failure object (ServerFailure, NetworkFailure, etc.)
- Returns Left(failure) in Either type

**Provider Level**
- Checks Either result
- If Left, extracts failure message
- Updates error state
- Notifies listeners

**UI Level**
- Consumer widget rebuilds
- Checks error state
- Displays error message to user

---

### Dependency Injection

**Pattern:** GetIt service locator

**Location:** `lib/core/di/injection_container.dart`

**Registration Order:**
1. Core services (Dio client, Logger, Connectivity checker)
2. Data sources (Remote data source implementations)
3. Repositories (Repository implementations)
4. Use cases (Business logic)
5. Providers (State management)

**Access Pattern:**
- Services are registered as lazy singletons
- Retrieved using `sl<Type>()` syntax
- Providers are provided via MultiProvider at app root

---

### Navigation

**Pattern:** GoRouter (declarative routing)

**Location:** `lib/core/navigation/app_router.dart`

**Navigation Methods:**
- `context.push('/path')` - Push new screen onto stack
- `context.go('/path')` - Replace entire navigation stack
- `context.pop()` - Go back to previous screen
- Named routes with parameters supported

---

## 3. API Routes & Features Status

### Authentication APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/authentication/userLogin` | Working | Check if user exists by phone number |
| POST | `/api/users/sendOTP` | Working | Send OTP to phone number |
| POST | `/api/v2/authentication/resendOtp` | Working | Resend OTP to phone number |
| POST | `/api/v2/authentication/verify_otp` | Working | Verify OTP and get auth token |
| POST | `/api/v2/user/create` | Working | Register new user account |

---

### User Profile APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/user/getbyAuthProfile` | Working | Get authenticated user profile |
| PUT | `/api/v2/user/update/{userId}` | Working | Update user profile |
| PUT | `/api/v2/user/updateProfile` | Working | Update profile (alternative) |
| PUT | `/api/v2/user/updateLocation` | Working | Update user location |
| GET | `/api/v2/user/qrcode/{userId}/image` | Working | Get user QR code image |
| GET | `/api/v2/user/getAllUsersOtherThanFriends` | Working | Get users for friend discovery |

---

### Food Services APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Restaurant_item_Category/getAll` | Working | Get all restaurant categories |
| GET | `/api/v2/Restaurant_Item_CAtegory/getById/{id}` | Working | Get category by ID |
| GET | `/api/v2/Restaurant_Items/getByRestaurantItemCategory/{id}` | Working | Get items by category |
| GET | `/api/v2/Restaurant_items/getAll` | Working | Get all restaurant items / search |
| GET | `/api/v2/Catering_Type/getAll` | Working | Get catering types |
| POST | `/api/v2/Catering_Event/create` | Working | Create catering event |
| GET | `/api/v2/Catering_Event/getByAuth` | Working | Get user's catering events |
| GET | `/api/v2/Catering_Event/getById/{id}` | Working | Get catering event by ID |
| GET | `/api/v2/Grocery_Categories/getAll` | Working | Get grocery categories |
| GET | `/api/v2/Grocery_Items/getByCategory/{id}` | Working | Get grocery items by category |

---

### Cart APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/Cart/create` | Working | Add item to cart |
| GET | `/api/v2/Cart/getByAuth` | Working | Get user's cart |
| PUT | `/api/v2/Cart/update/{cartId}` | Working | Update cart item |
| DELETE | `/api/v2/Cart/delete/{cartId}` | Working | Remove item from cart |

---

### Order APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/Order_Now/create` | Working | Create new order |
| GET | `/api/v2/Order_Now/getByAuth` | Working | Get user's orders |
| GET | `/api/v2/Order_Now/getById/{orderId}` | Working | Get order details |
| GET | `/api/v2/Order_History/Completed` | Working | Get completed orders |
| POST | `/api/v2/Order_Now/processPayment` | Working | Process order payment |

---

### Payment APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/payment_method/getByAuth` | Working | Get user's payment methods |
| POST | `/api/v2/stripe/create-payment-intent` | Working | Create Stripe payment intent |
| POST | `/api/v2/stripe/confirm-payment-intent` | Working | Confirm Stripe payment |

---

### Shopping APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/item_Category/getAll` | Working | Get item categories |
| GET | `/api/v2/Item/getAll` | Working | Get all items |
| GET | `/api/v2/Item/getAllTodayDealsItems` | Working | Get today's deals |
| GET | `/api/v2/Item/getAllHotDealsItems` | Working | Get hot deals |

---

### Social Reels APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/Reel/create` | Working | Create new reel/post |
| POST | `/api/v2/Reel/createReShareReel` | Working | Reshare a reel |
| GET | `/api/v2/Reel/getAll` | Working | Get all reels (paginated) |
| GET | `/api/v2/Reel/getByAuth` | Working | Get user's reels |
| GET | `/api/v2/Reel/getLocalByAuth` | Working | Get local feed reels |
| GET | `/api/v2/Reel/getGlobalByAuth` | Working | Get global feed reels |
| GET | `/api/v2/Reel/getSavedReelsByAuth` | Working | Get saved reels |
| GET | `/api/v2/Reel/getById/{id}` | Working | Get reel by ID |
| PUT | `/api/v2/Reel/update/{id}` | Working | Update reel |
| DELETE | `/api/v2/Reel/delete/{id}` | Working | Delete reel |
| PUT | `/api/v2/Reel/markNotInterestedPost/{id}` | Working | Mark not interested |
| PUT | `/api/v2/Reel/unSavedAndSavedUserPost/{id}` | Working | Save/unsave reel |
| POST | `/api/v2/Reel_Like/create` | Working | Like reel |
| DELETE | `/api/v2/Reel_Like/delete/{id}` | Working | Unlike reel |
| POST | `/api/v2/Reel_share/create` | Working | Share reel |
| POST | `/api/v2/Reel_Reports/create` | Working | Report reel |
| POST | `/api/v2/Reel_WhyPost/create` | Working | Why post feature |
| PUT | `/api/v2/Reel/giveReelDiamondCountLike/{id}` | Working | Diamond like |
| PUT | `/api/v2/Reel/giveReelRoseCountLike/{id}` | Working | Rose like |

---

### Social Stories APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/Story/create` | Working | Create story |
| GET | `/api/v2/Story/getByAuth` | Working | Get user's stories |
| GET | `/api/v2/Story/getAll` | Working | Get all stories |
| DELETE | `/api/v2/Story/delete/{id}` | Working | Delete story |

---

### Social Comments APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Reel_Comment/getAll` | Working | Get all comments |
| GET | `/api/v2/Reel_Comment/getByReelId/{reelId}` | Working | Get comments by reel |
| GET | `/api/v2/Reel_Comment/getById/{id}` | Working | Get comment by ID |
| GET | `/api/v2/Reel_Comment/getByCommentId/{id}` | Working | Get replies to comment |
| POST | `/api/v2/Reel_Comment/create` | Working | Create comment |
| PUT | `/api/v2/Reel_Comment/giveLikeOnComment/{id}` | Working | Like comment |
| PUT | `/api/v2/Reel_Comment/giveDisLikeOnComment/{id}` | Working | Dislike comment |

---

### Social Rooms APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Room_Categories/getAll` | Working | Get room categories |
| GET | `/api/v2/Room_Categories/getAllRoomSubCategories` | Working | Get room subcategories |
| GET | `/api/v2/Rooms/getByRoomCategoryId/{id}` | Working | Get rooms by category |
| GET | `/api/v2/Rooms/getByAuth` | Working | Get user's rooms |
| GET | `/api/v2/Rooms/getAll` | Working | Get all rooms |
| POST | `/api/v2/Rooms/create` | Working | Create room |
| POST | `/api/v2/Room_Join/create` | Working | Join room |

---

### Social Live Streaming APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/SocialMedia_Live/create` | Working | Create live stream (returns Agora token) |
| GET | `/api/v2/SocialMedia_Live/getAll` | Working | Get all live streams |
| DELETE | `/api/v2/SocialMedia_Live/delete/{liveId}` | Working | End/delete live stream |

---

### Agora APIs (Backend)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Agora/generateAccessToken` | Working | Generate Agora RTC token |
| POST | `/api/v2/Agora/generateBroadcastToken` | Working | Generate broadcast token |
| GET | `/api/v2/Agora/getToken` | Working | Get token (alternative) |
| POST | `/api/v2/Agora/startMediaPush` | Working | Start RTMP media push to external platforms |
| POST | `/api/v2/Agora/stopMediaPush` | Working | Stop RTMP media push |

---

### Reel Drafts APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/ReelDraft/create` | Working | Create reel draft |
| GET | `/api/v2/ReelDraft/getByAuth` | Working | Get user's drafts |
| PUT | `/api/v2/ReelDraft/update/{id}` | Working | Update draft |
| DELETE | `/api/v2/ReelDraft/delete/{id}` | Working | Delete draft |

---

### Friend Requests APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/friendRequest/getByAuth` | Working | Get friend requests |
| POST | `/api/v2/friendRequest/sendFriendRequest` | Working | Send friend request |
| PUT | `/api/v2/friendRequest/accept/{id}` | Working | Accept friend request |
| PUT | `/api/v2/friendRequest/reject/{id}` | Working | Reject friend request |
| GET | `/api/v2/user/getAllFriends` | Working | Get all friends |

---

### Favorites APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/MyFavorites/create` | Working | Add to favorites |
| GET | `/api/v2/myFavorites/getByAuth` | Working | Get user's favorites |
| DELETE | `/api/v2/myFavorites/delete/{id}` | Working | Remove from favorites |

---

### User Addresses APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/User_Address/getByAuth` | Working | Get user's addresses |
| POST | `/api/v2/User_Address/create` | Working | Create address |
| PUT | `/api/v2/User_Address/update/{id}` | Working | Update address |
| DELETE | `/api/v2/User_Address/delete/{id}` | Working | Delete address |

---

### Notifications APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Notification/getByAuth` | Working | Get user's notifications |
| PUT | `/api/v2/Notification/update/{id}` | Working | Mark notification as read |
| DELETE | `/api/v2/Notification/delete/{id}` | Working | Delete notification |

---

### Profile Settings APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Profile_setting/getByAuth` | Working | Get profile settings |
| POST | `/api/v2/Profile_setting/create` | Working | Create profile settings |
| PUT | `/api/v2/Profile_setting/update/{userId}` | Working | Update profile settings |

---

### Help & Support APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Privacy_Policy/getAll` | Working | Get privacy policies |
| GET | `/api/v2/FAQ/getAll` | Working | Get FAQs |
| GET | `/api/v2/ContactUs/getAll` | Working | Get contact info |
| GET | `/api/v2/Help_Support_AboutApp/getAll` | Working | Get about app info |
| POST | `/api/ReportAnIssue/create` | Working | Report issue |
| POST | `/api/v2/Help_Feedback/create` | Working | Submit help feedback |

---

### Other APIs

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/upload/loadfile` | Working | Upload file (images/videos/docs) |
| POST | `/api/v2/Influencer/create` | Working | Apply as influencer |
| POST | `/api/v2/ProfilePage/create` | Working | Create social profile |
| GET | `/api/v2/services/getAll` | Working | Get dashboard services |
| POST | `/api/users/addIdVerification` | Partial | Add ID verification (basic only) |
| POST | `/api/v2/twilio/send-sms` | Working | Send SMS via Twilio |

---

### WebSocket Events (Socket.IO)

**Client to Server Events:**

| Event | Status | Description |
|-------|--------|-------------|
| `send_message` | Working | Send chat message |
| `typing` | Working | Send typing indicator |
| `get_chat_history` | Working | Request chat history |
| `get_online_users` | Working | Request online users list |
| `check_user_online` | Working | Check specific user online status |

**Server to Client Events:**

| Event | Status | Description |
|-------|--------|-------------|
| `connect` | Working | Socket connected |
| `disconnect` | Working | Socket disconnected |
| `connected` | Working | Connection confirmed |
| `receive_message` | Working | New message received |
| `message_sent` | Working | Message sent confirmation |
| `user_typing` | Working | User typing indicator |
| `chat_history` | Working | Chat history response |
| `online_users` | Working | Online users list |
| `user_online_status` | Working | User online status |
| `user_connected` | Working | User came online |
| `user_disconnected` | Working | User went offline |
| `error` | Working | Error event |
| `connect_error` | Working | Connection error |

---

### NOT WORKING / NOT IMPLEMENTED APIs

#### Promotions & Offers (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Promotions/getAll` | Not Implemented | Get all active promotions |
| GET | `/api/v2/Promotions/getById/{id}` | Not Implemented | Get promotion details |
| GET | `/api/v2/Promotions/getByCategory/{categoryId}` | Not Implemented | Get promotions by category |
| GET | `/api/v2/Offers/getAll` | Not Implemented | Get all special offers |
| GET | `/api/v2/Offers/getByAuth` | Not Implemented | Get user-specific offers |
| GET | `/api/v2/Offers/getById/{id}` | Not Implemented | Get offer details |
| POST | `/api/v2/Offers/claim/{offerId}` | Not Implemented | Claim an offer |
| GET | `/api/v2/Coupons/getAll` | Not Implemented | Get all coupons |
| GET | `/api/v2/Coupons/getByAuth` | Not Implemented | Get user's coupons |
| POST | `/api/v2/Coupons/apply` | Not Implemented | Apply coupon to order |
| POST | `/api/v2/Coupons/validate` | Not Implemented | Validate coupon code |
| GET | `/api/v2/Deals/getFlashDeals` | Not Implemented | Get flash deals |
| GET | `/api/v2/Deals/getBundleDeals` | Not Implemented | Get bundle deals |

#### Home Services (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/HomeServices/getAll` | Not Implemented | Get all home services |
| GET | `/api/v2/HomeServices/getById/{id}` | Not Implemented | Get service details |
| GET | `/api/v2/HomeServices/getByCategory/{categoryId}` | Not Implemented | Get services by category |
| GET | `/api/v2/HomeServices/Categories/getAll` | Not Implemented | Get service categories |
| POST | `/api/v2/HomeServices/book` | Not Implemented | Book a home service |
| GET | `/api/v2/HomeServices/Bookings/getByAuth` | Not Implemented | Get user's bookings |
| GET | `/api/v2/HomeServices/Bookings/getById/{id}` | Not Implemented | Get booking details |
| PUT | `/api/v2/HomeServices/Bookings/cancel/{id}` | Not Implemented | Cancel booking |
| PUT | `/api/v2/HomeServices/Bookings/reschedule/{id}` | Not Implemented | Reschedule booking |
| GET | `/api/v2/HomeServices/Providers/getAll` | Not Implemented | Get service providers |
| GET | `/api/v2/HomeServices/Providers/getById/{id}` | Not Implemented | Get provider details |
| GET | `/api/v2/HomeServices/Providers/getAvailability/{id}` | Not Implemented | Get provider availability |

#### Food Truck (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/FoodTruck/getAll` | Not Implemented | Get all food trucks |
| GET | `/api/v2/FoodTruck/getById/{id}` | Not Implemented | Get food truck details |
| GET | `/api/v2/FoodTruck/getNearby` | Not Implemented | Get nearby food trucks |
| GET | `/api/v2/FoodTruck/getByLocation/{locationId}` | Not Implemented | Get trucks by location |
| GET | `/api/v2/FoodTruck/Menu/{truckId}` | Not Implemented | Get food truck menu |
| POST | `/api/v2/FoodTruck/book` | Not Implemented | Book food truck for event |
| GET | `/api/v2/FoodTruck/Bookings/getByAuth` | Not Implemented | Get user's truck bookings |
| PUT | `/api/v2/FoodTruck/Bookings/cancel/{id}` | Not Implemented | Cancel truck booking |
| GET | `/api/v2/FoodTruck/Schedule/{truckId}` | Not Implemented | Get truck schedule |
| POST | `/api/v2/FoodTruck/Order/create` | Not Implemented | Create order from truck |

#### Messaging REST APIs (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Messages/conversations` | Not Implemented | Get all conversations |
| GET | `/api/v2/Messages/conversations/{id}` | Not Implemented | Get conversation details |
| GET | `/api/v2/Messages/history/{conversationId}` | Not Implemented | Get message history |
| POST | `/api/v2/Messages/send` | Not Implemented | Send message (REST backup) |
| DELETE | `/api/v2/Messages/delete/{messageId}` | Not Implemented | Delete message |
| PUT | `/api/v2/Messages/markAsRead/{conversationId}` | Not Implemented | Mark messages as read |
| GET | `/api/v2/Messages/unreadCount` | Not Implemented | Get unread message count |
| POST | `/api/v2/Messages/archive/{conversationId}` | Not Implemented | Archive conversation |
| GET | `/api/v2/Messages/search` | Not Implemented | Search messages |
| POST | `/api/v2/Messages/Group/create` | Not Implemented | Create group chat |
| PUT | `/api/v2/Messages/Group/update/{id}` | Not Implemented | Update group details |
| POST | `/api/v2/Messages/Group/addMember/{id}` | Not Implemented | Add member to group |
| DELETE | `/api/v2/Messages/Group/removeMember/{id}` | Not Implemented | Remove member from group |

#### ID Verification / KYC (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/Verification/uploadId` | Not Implemented | Upload ID document |
| POST | `/api/v2/Verification/uploadSelfie` | Not Implemented | Upload selfie for verification |
| POST | `/api/v2/Verification/submit` | Not Implemented | Submit verification request |
| GET | `/api/v2/Verification/status` | Not Implemented | Get verification status |
| GET | `/api/v2/Verification/getByAuth` | Not Implemented | Get user's verification details |
| PUT | `/api/v2/Verification/resubmit` | Not Implemented | Resubmit failed verification |
| GET | `/api/v2/Verification/requirements` | Not Implemented | Get verification requirements |

#### Jobs & Careers (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Jobs/getAll` | Not Implemented | Get all job listings |
| GET | `/api/v2/Jobs/getById/{id}` | Not Implemented | Get job details |
| GET | `/api/v2/Jobs/getByCategory/{categoryId}` | Not Implemented | Get jobs by category |
| GET | `/api/v2/Jobs/Categories/getAll` | Not Implemented | Get job categories |
| POST | `/api/v2/Jobs/apply/{jobId}` | Not Implemented | Apply for job |
| GET | `/api/v2/Jobs/Applications/getByAuth` | Not Implemented | Get user's applications |
| GET | `/api/v2/Jobs/Applications/getById/{id}` | Not Implemented | Get application details |
| PUT | `/api/v2/Jobs/Applications/withdraw/{id}` | Not Implemented | Withdraw application |
| POST | `/api/v2/Jobs/Resume/upload` | Not Implemented | Upload resume |
| GET | `/api/v2/Jobs/Resume/getByAuth` | Not Implemented | Get user's resume |
| GET | `/api/v2/Jobs/search` | Not Implemented | Search jobs |
| GET | `/api/v2/Jobs/recommended` | Not Implemented | Get recommended jobs |

#### Wallet & Balance (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Wallet/getByAuth` | Not Implemented | Get user's wallet |
| GET | `/api/v2/Wallet/balance` | Not Implemented | Get wallet balance |
| GET | `/api/v2/Wallet/transactions` | Not Implemented | Get transaction history |
| POST | `/api/v2/Wallet/topup` | Not Implemented | Add funds to wallet |
| POST | `/api/v2/Wallet/withdraw` | Not Implemented | Withdraw from wallet |
| POST | `/api/v2/Wallet/transfer` | Not Implemented | Transfer to another user |
| GET | `/api/v2/Wallet/transactions/{id}` | Not Implemented | Get transaction details |

#### Referral System (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Referral/getCode` | Not Implemented | Get user's referral code |
| POST | `/api/v2/Referral/apply` | Not Implemented | Apply referral code |
| GET | `/api/v2/Referral/history` | Not Implemented | Get referral history |
| GET | `/api/v2/Referral/rewards` | Not Implemented | Get referral rewards |
| GET | `/api/v2/Referral/stats` | Not Implemented | Get referral statistics |

#### Reviews & Ratings (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| POST | `/api/v2/Reviews/create` | Not Implemented | Create review |
| GET | `/api/v2/Reviews/getByItem/{itemId}` | Not Implemented | Get reviews for item |
| GET | `/api/v2/Reviews/getByAuth` | Not Implemented | Get user's reviews |
| PUT | `/api/v2/Reviews/update/{id}` | Not Implemented | Update review |
| DELETE | `/api/v2/Reviews/delete/{id}` | Not Implemented | Delete review |
| POST | `/api/v2/Reviews/helpful/{id}` | Not Implemented | Mark review as helpful |
| POST | `/api/v2/Reviews/report/{id}` | Not Implemented | Report review |
| GET | `/api/v2/Ratings/getByRestaurant/{id}` | Not Implemented | Get restaurant ratings |
| GET | `/api/v2/Ratings/getByDriver/{id}` | Not Implemented | Get driver ratings |

#### Subscription & Membership (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/Subscription/plans` | Not Implemented | Get subscription plans |
| GET | `/api/v2/Subscription/getByAuth` | Not Implemented | Get user's subscription |
| POST | `/api/v2/Subscription/subscribe` | Not Implemented | Subscribe to plan |
| PUT | `/api/v2/Subscription/upgrade` | Not Implemented | Upgrade subscription |
| PUT | `/api/v2/Subscription/cancel` | Not Implemented | Cancel subscription |
| GET | `/api/v2/Subscription/benefits` | Not Implemented | Get subscription benefits |
| GET | `/api/v2/Membership/tiers` | Not Implemented | Get membership tiers |
| GET | `/api/v2/Membership/points` | Not Implemented | Get loyalty points |

#### Push Notification Settings (Not Implemented)

| Method | Endpoint | Status | Description |
|--------|----------|--------|-------------|
| GET | `/api/v2/PushNotification/settings` | Not Implemented | Get notification settings |
| PUT | `/api/v2/PushNotification/settings` | Not Implemented | Update notification settings |
| POST | `/api/v2/PushNotification/register` | Not Implemented | Register device token |
| DELETE | `/api/v2/PushNotification/unregister` | Not Implemented | Unregister device token |
| GET | `/api/v2/PushNotification/history` | Not Implemented | Get push notification history |

---

### API Statistics Summary

| Category | Working | Not Working | Total |
|----------|---------|-------------|-------|
| Authentication | 5 | 0 | 5 |
| User Profile | 6 | 0 | 6 |
| Food Services | 10 | 0 | 10 |
| Cart | 4 | 0 | 4 |
| Orders | 5 | 0 | 5 |
| Payments | 3 | 0 | 3 |
| Shopping | 4 | 0 | 4 |
| Social Reels | 19 | 0 | 19 |
| Social Stories | 4 | 0 | 4 |
| Social Comments | 7 | 0 | 7 |
| Social Rooms | 7 | 0 | 7 |
| Live Streaming | 3 | 0 | 3 |
| Agora Backend | 5 | 0 | 5 |
| Reel Drafts | 4 | 0 | 4 |
| Friend Requests | 5 | 0 | 5 |
| Favorites | 3 | 0 | 3 |
| User Addresses | 4 | 0 | 4 |
| Notifications | 3 | 0 | 3 |
| Profile Settings | 3 | 0 | 3 |
| Help & Support | 6 | 0 | 6 |
| Other | 6 | 0 | 6 |
| WebSocket Events | 18 | 0 | 18 |
| Promotions & Offers | 0 | 13 | 13 |
| Home Services | 0 | 12 | 12 |
| Food Truck | 0 | 10 | 10 |
| Messaging REST | 0 | 13 | 13 |
| KYC Verification | 0 | 7 | 7 |
| Jobs & Careers | 0 | 12 | 12 |
| Wallet & Balance | 0 | 7 | 7 |
| Referral System | 0 | 5 | 5 |
| Reviews & Ratings | 0 | 9 | 9 |
| Subscription | 0 | 8 | 8 |
| Push Notifications | 0 | 5 | 5 |
| **TOTAL WORKING** | **134** | - | **134** |
| **TOTAL NOT IMPLEMENTED** | - | **101** | **101** |
| **GRAND TOTAL** | **134** | **101** | **235** |

---

## 4. Current Backlog & Status

### Recently Completed (2026-01-22)

**Live Streaming Restream Fix**
- Fixed RTMP media push not showing video feed on restream platforms
- Issue: Backend `startMediaPush` had empty `layout` array in RTMP converter configuration
- Solution: Added broadcaster's UID to layout so Agora captures their video stream
- Location: backend/agoraTokenController.js, `startMediaPush` function
- Status: **FIXED**

---

### Fully Integrated Features

| Feature | Status | Notes |
|---------|--------|-------|
| Authentication (OTP) | Complete | Phone-based login, registration, biometric support |
| User Profile | Complete | View, edit, QR code generation |
| Social Reels | Complete | Create, view, like, share, save, drafts |
| Social Stories | Complete | Create and view stories |
| Social Rooms | Complete | Browse, create, join rooms |
| Social Live Streaming | Complete | Agora-based with Restream integration |
| Real-Time Chat | Complete | Socket.IO messaging, typing indicators |
| Food Services | Complete | Restaurant browsing, categories, items |
| Shopping | Complete | Product browsing, categories, search |
| Cart Management | Complete | Add, update, delete cart items |
| Order Management | Complete | Create orders, view history, track status |
| Payment Processing | Complete | Stripe integration working |
| Friend Requests | Complete | Send, accept, reject, view friends |
| Favorites | Complete | Add, view, remove favorites |
| User Addresses | Complete | Full CRUD operations |
| Notifications | Complete | Get, mark read, delete |
| Profile Settings | Complete | Get, create, update settings |
| Catering Events | Complete | Create and view catering events |
| Grocery Services | Complete | Browse categories and items |
| Help & Support | Complete | FAQ, privacy policy, contact, feedback |
| File Upload | Complete | Images, videos, documents via AWS S3 |
| AR Filters | Complete | DeepAR integration for camera effects |

---

### Partially Integrated Features

| Feature | Status | Issue |
|---------|--------|-------|
| Messaging History | Partial | Real-time chat works via Socket.IO. Missing REST API for persisting and retrieving message history and conversation list. |

---

### Not Implemented Features

| Feature | Priority | Endpoints | Notes |
|---------|----------|-----------|-------|
| Promotions & Offers | High | 13 | Currently using hardcoded data. Needs API integration for dynamic promotions, offers, coupons, and deals. |
| Home Services | High | 12 | API endpoints defined but feature UI and logic not implemented. Includes booking, providers, and scheduling. |
| Messaging REST API | High | 13 | Real-time chat works via Socket.IO. Missing REST API for message history, conversations, and group chat management. |
| Food Truck Bookings | Medium | 10 | UI exists but no backend API integration. Needs menu, booking, and order functionality. |
| Reviews & Ratings | Medium | 9 | No review system implemented. Needs item reviews, restaurant ratings, and driver ratings. |
| Jobs/Careers | Medium | 12 | Only placeholder "Coming Soon" page exists. Needs job listings, applications, and resume upload. |
| Wallet & Balance | Medium | 7 | No wallet system. Needs balance management, top-up, withdrawal, and transfer features. |
| Subscription & Membership | Low | 8 | No subscription plans or loyalty program. Needs plan management and membership tiers. |
| ID Verification (KYC) | Low | 7 | Basic endpoint exists. Full verification flow with document upload and selfie verification incomplete. |
| Referral System | Low | 5 | No referral system. Needs referral codes, tracking, and rewards. |
| Push Notifications Settings | Low | 5 | No push notification settings management. Needs device registration and preference settings. |

---

### Known Issues

1. **Messaging History Persistence**
   - Real-time messaging works via Socket.IO
   - Message history is not persisted when app restarts
   - Need REST API endpoints for conversation list and message history

2. **Promotions Hardcoded**
   - Promotional banners and offers use static data
   - No dynamic fetching from backend

3. **Home Services Not Implemented**
   - API endpoints exist in backend
   - Feature screens and logic need to be built

4. **Food Truck Missing API**
   - UI screens exist for food truck booking
   - No backend API connection implemented

---

### Technical Debt

1. **Promotion Data** - Replace hardcoded promotions with API calls when backend provides endpoints

2. **Home Services Feature** - Build complete feature following existing architecture patterns

3. **Food Truck Integration** - Connect existing UI to backend when API is available

4. **Message Persistence** - Add REST API layer for chat history while keeping Socket.IO for real-time

---

### Current Statistics

| Metric | Count |
|--------|-------|
| Total Features | 25+ |
| Fully Integrated | 22 features |
| Partially Integrated | 1 feature |
| Not Implemented | 11 features |
| REST API Endpoints (Working) | 134 |
| REST API Endpoints (Not Implemented) | 101 |
| Total API Endpoints | 235 |
| WebSocket Events (Working) | 18 |
| Third-Party Services | 7 |

---

### Suggested Next Steps

1. **Messaging History API** - Add REST endpoints for message persistence to complement Socket.IO

2. **Promotions Integration** - Integrate with backend promotions API when available

3. **Home Services Feature** - Implement full feature using existing endpoint definitions

4. **Food Truck API** - Connect UI to backend API

5. **Production Credentials** - Replace test Stripe key with production key before release

---

**Document Version:** 4.0
**Maintained By:** Development Team
