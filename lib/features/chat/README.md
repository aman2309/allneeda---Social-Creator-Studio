# Socket.IO Chat System Documentation

## Overview

This chat system implements real-time messaging using Socket.IO following Clean Architecture principles. It provides one-to-one messaging, typing indicators, online status tracking, and chat history with pagination.

## Architecture

The implementation follows Clean Architecture with three main layers:

```
lib/features/chat/
├── domain/              # Business logic layer
│   ├── entities/        # Domain entities (ChatMessage, ChatConversation, OnlineUser)
│   ├── repositories/    # Repository interfaces
│   └── usecases/       # Business use cases
├── data/                # Data layer
│   ├── datasources/    # Socket data source (interface & implementation)
│   ├── models/         # Data models extending entities
│   └── repositories/   # Repository implementations
└── presentation/        # UI layer
    └── providers/      # ChatProvider for state management
```

## Core Components

### 1. SocketService (`lib/core/network/socket_service.dart`)

Singleton service managing Socket.IO connections.

**Features:**
- JWT token authentication
- Automatic reconnection
- Event stream management
- Connection status tracking

**Connection:**
- Uses `AppConstants.baseUrl` for server URL
- Supports three authentication methods:
  1. Auth object (preferred): `auth: { token: 'JWT_TOKEN' }`
  2. Authorization header: `extraHeaders: { 'Authorization': 'Bearer TOKEN' }`
  3. Query parameter: `?token=JWT_TOKEN`

**Events Handled:**
- `connected` - Connection established
- `receive_message` - New message received
- `message_sent` - Message sent confirmation
- `user_typing` - Typing indicator
- `chat_history` - Chat history response
- `online_users` - Online users list
- `user_online_status` - User online status
- `user_connected` - User connected event
- `user_disconnected` - User disconnected event
- `error` - Error events

### 2. Domain Entities

#### ChatMessage
```dart
class ChatMessage {
  final int chatId;
  final String userName;
  final int userId;
  final String? textMessage;
  final String? fileImage;
  final String? emozi;
  final int? receiverId;
  final DateTime createdAt;
  final DateTime? timestamp;
}
```

#### ChatConversation
```dart
class ChatConversation {
  final int otherUserId;
  final String otherUserName;
  final String? otherUserAvatar;
  final ChatMessage? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final bool isOnline;
  final bool isLocked;
  final bool isArchived;
  final bool isGroup;
  final bool muted;
}
```

#### OnlineUser
```dart
class OnlineUser {
  final int userId;
  final String? firstName;
  final String? lastName;
  final String? businessName;
}
```

### 3. Use Cases

- **SendMessage**: Send text/image/emoji messages
- **GetChatHistory**: Retrieve paginated chat history
- **GetOnlineUsers**: Get list of currently online users
- **CheckUserOnline**: Check if a specific user is online
- **SendTypingIndicator**: Send typing status to receiver

### 4. ChatProvider

State management provider for chat functionality.

**State Properties:**
- `isConnected`: Connection status
- `isLoading`: Loading state
- `isConnecting`: Connecting state
- `error`: Error state
- `conversations`: List of conversations
- `onlineUsers`: List of online users
- `typingUsers`: Map of typing users
- `userOnlineStatus`: Map of user online status

**Methods:**
- `connect()`: Connect to chat server
- `disconnect()`: Disconnect from server
- `sendMessage()`: Send a message
- `loadChatHistory()`: Load chat history for a user
- `loadOnlineUsers()`: Load online users list
- `checkUserOnlineStatus()`: Check if user is online
- `sendTypingIndicator()`: Send typing indicator
- `getMessagesForUser()`: Get messages for a specific user
- `isUserTyping()`: Check if user is typing
- `isUserOnline()`: Check if user is online

## Usage

### 1. Setup

The chat system is automatically registered in the dependency injection container. The `ChatProvider` is available in the app's `MultiProvider`.

### 2. Using ChatProvider in a Widget

```dart
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/providers/chat_provider.dart';

class MyChatWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, provider, _) {
        // Access provider state
        if (provider.isLoading) {
          return LoadingIndicator();
        }
        
        if (provider.error != null) {
          return AppErrorWidget(
            failure: provider.error!,
            onRetry: () => provider.connect(),
          );
        }
        
        return ListView.builder(
          itemCount: provider.conversations.length,
          itemBuilder: (context, index) {
            final conversation = provider.conversations[index];
            return ConversationTile(conversation: conversation);
          },
        );
      },
    );
  }
}
```

### 3. Connecting to Chat Server

The connection is automatically established when `SocialMessagesPage` is opened. To manually connect:

```dart
final provider = context.read<ChatProvider>();
await provider.connect();
```

### 4. Sending a Message

```dart
final provider = context.read<ChatProvider>();

// Send text message
await provider.sendMessage(
  receiverId: 123,
  message: 'Hello!',
);

// Send image message
await provider.sendMessage(
  receiverId: 123,
  message: 'Check this out',
  fileImage: 'https://example.com/image.jpg',
);

// Send emoji message
await provider.sendMessage(
  receiverId: 123,
  emozi: '😀',
);
```

### 5. Loading Chat History

```dart
final provider = context.read<ChatProvider>();

await provider.loadChatHistory(
  otherUserId: 123,
  page: 1,
  limit: 50,
);

// Get messages
final messages = provider.getMessagesForUser(123);
```

### 6. Typing Indicator

```dart
final provider = context.read<ChatProvider>();

// Start typing
await provider.sendTypingIndicator(
  receiverId: 123,
  isTyping: true,
);

// Stop typing (after 3 seconds of inactivity)
await provider.sendTypingIndicator(
  receiverId: 123,
  isTyping: false,
);
```

### 7. Checking Online Status

```dart
final provider = context.read<ChatProvider>();

// Check if user is online
final isOnline = provider.isUserOnline(123);

// Load all online users
await provider.loadOnlineUsers();

// Check online status for specific user
await provider.checkUserOnlineStatus(123);
```

### 8. Listening to Real-time Updates

The provider automatically updates when:
- New messages are received
- Users start/stop typing
- Users come online/go offline
- Connection status changes

Use `Consumer<ChatProvider>` or `context.watch<ChatProvider>()` to react to changes.

## Socket Events Reference

### Client → Server Events

#### `send_message`
Send a chat message.

**Payload:**
```dart
{
  'receiverId': 123,        // Required: int
  'message': 'Hello!',      // Optional: String (max 5000 chars)
  'fileImage': null,        // Optional: String (max 500 chars)
  'emozi': null            // Optional: String (max 10 chars)
}
```

#### `typing`
Send typing indicator.

**Payload:**
```dart
{
  'receiverId': 123,        // Required: int
  'isTyping': true          // Required: bool
}
```

#### `get_chat_history`
Get chat history.

**Payload:**
```dart
{
  'otherUserId': 123,       // Required: int
  'page': 1,               // Optional: int (default: 1)
  'limit': 50              // Optional: int (default: 50, max: 100)
}
```

#### `get_online_users`
Get list of online users.

**Payload:** None

#### `check_user_online`
Check if user is online.

**Payload:**
```dart
{
  'userId': 123            // Required: int
}
```

### Server → Client Events

#### `connected`
Emitted when connection is established.

**Payload:**
```dart
{
  'success': true,
  'message': 'Connected to chat server',
  'userId': 55,
  'userName': 'John Doe',
  'socketId': 'abc123',
  'timestamp': '2025-01-20T12:00:00.000Z'
}
```

#### `receive_message`
Emitted when receiving a new message.

**Payload:**
```dart
{
  'Chat_id': 1,
  'UserName': 'John Doe',
  'User_id': 55,
  'TextMessage': 'Hello!',
  'fileImage': null,
  'emozi': null,
  'receiverId': 123,
  'created_at': '2025-01-20T12:00:00.000Z',
  'timestamp': '2025-01-20T12:00:00.000Z'
}
```

#### `message_sent`
Emitted when message is successfully sent.

**Payload:**
```dart
{
  'success': true,
  'message': 'Message sent successfully',
  'data': {
    'Chat_id': 1,
    'UserName': 'John Doe',
    'User_id': 55,
    'TextMessage': 'Hello!',
    // ... message data
  }
}
```

#### `user_typing`
Emitted when user is typing.

**Payload:**
```dart
{
  'userId': 123,
  'userName': 'Jane Doe',
  'isTyping': true,
  'timestamp': '2025-01-20T12:00:00.000Z'
}
```

#### `chat_history`
Emitted in response to `get_chat_history`.

**Payload:**
```dart
{
  'success': true,
  'data': [
    {
      'Chat_id': 1,
      'UserName': 'John Doe',
      // ... message data
    }
  ],
  'page': 1,
  'limit': 50,
  'total': 1
}
```

#### `online_users`
Emitted in response to `get_online_users`.

**Payload:**
```dart
{
  'success': true,
  'data': [
    {
      'user_id': 55,
      'firstName': 'John',
      'lastName': 'Doe',
      'BusinessName': 'John\'s Business'
    }
  ],
  'count': 1
}
```

#### `user_online_status`
Emitted in response to `check_user_online`.

**Payload:**
```dart
{
  'userId': 123,
  'isOnline': true,
  'socketId': 'abc123'  // null if offline
}
```

#### `user_connected`
Emitted when another user connects.

**Payload:**
```dart
{
  'userId': 123,
  'userName': 'Jane Doe',
  'socketId': 'abc123',
  'timestamp': '2025-01-20T12:00:00.000Z'
}
```

#### `user_disconnected`
Emitted when another user disconnects.

**Payload:**
```dart
{
  'userId': 123,
  'userName': 'Jane Doe',
  'timestamp': '2025-01-20T12:00:00.000Z'
}
```

#### `error`
Emitted when an error occurs.

**Payload:**
```dart
{
  'message': 'Error message here'
}
```

## Error Handling

The system uses `Either<Failure, T>` pattern for error handling:

- **NetworkFailure**: Network connectivity issues
- **ServerFailure**: Server errors with status codes
- **AuthFailure**: Authentication errors
- **ValidationFailure**: Validation errors
- **UnknownFailure**: Unexpected errors

Errors are exposed through `ChatProvider.error` and can be displayed using `AppErrorWidget`.

## Connection Lifecycle

1. **Initialization**: Connection is established when `SocialMessagesPage` is opened
2. **Authentication**: JWT token is automatically retrieved from `TokenStorage`
3. **Event Listeners**: All socket events are set up automatically
4. **Reconnection**: Automatic reconnection on connection loss (up to 5 attempts)
5. **Cleanup**: Connection is closed when provider is disposed

## Best Practices

1. **Always check connection status** before sending messages:
   ```dart
   if (provider.isConnected) {
     await provider.sendMessage(...);
   }
   ```

2. **Handle loading states**:
   ```dart
   if (provider.isLoading) {
     return LoadingIndicator();
   }
   ```

3. **Display errors appropriately**:
   ```dart
   if (provider.error != null) {
     return AppErrorWidget(
       failure: provider.error!,
       onRetry: () => provider.connect(),
     );
   }
   ```

4. **Use Consumer for reactive updates**:
   ```dart
   Consumer<ChatProvider>(
     builder: (context, provider, _) {
       // UI updates automatically when provider state changes
     },
   )
   ```

5. **Clean up on dispose**: The provider automatically handles cleanup, but ensure widgets properly dispose if needed.

## Troubleshooting

### Connection Issues

**Problem**: Cannot connect to server
- **Solution**: Check `AppConstants.baseUrl` is correct
- **Solution**: Verify JWT token is valid and not expired
- **Solution**: Check network connectivity

**Problem**: "Authentication token required" error
- **Solution**: Ensure user is logged in and token exists in `TokenStorage`
- **Solution**: Verify token format is correct

**Problem**: Connection drops frequently
- **Solution**: Check network stability
- **Solution**: Verify server is running and accessible
- **Solution**: Check firewall/proxy settings

### Message Issues

**Problem**: Messages not received
- **Solution**: Verify receiver is online
- **Solution**: Check receiver ID is correct
- **Solution**: Ensure connection is established

**Problem**: Messages not sent
- **Solution**: Check connection status
- **Solution**: Verify at least one of message/fileImage/emozi is provided
- **Solution**: Check receiver ID is valid

### Typing Indicator Issues

**Problem**: Typing indicator not showing
- **Solution**: Ensure receiver is online
- **Solution**: Verify typing events are being sent
- **Solution**: Check connection status

## Configuration

### Server URL

The socket connection uses `AppConstants.baseUrl`. To change the server URL, update:

```dart
// lib/core/constants/app_constants.dart
static const String baseUrl = 'https://your-server-url.com';
```

### Timeout Settings

Default timeout for stream operations is 10 seconds. To change:

```dart
// lib/features/chat/data/repositories/chat_repository_impl.dart
.timeout(const Duration(seconds: 10))  // Change this value
```

### Reconnection Settings

Reconnection is handled by SocketService with:
- Max attempts: 5
- Initial delay: 1000ms
- Max delay: 5000ms

## Testing

### Unit Tests

Test use cases and repository implementations:

```dart
// Example test structure
test('should send message successfully', () async {
  // Arrange
  // Act
  // Assert
});
```

### Integration Tests

Test socket connection and real-time events:

```dart
// Test connection
// Test message sending/receiving
// Test typing indicators
// Test online status
```

## Future Enhancements

- [ ] Message read receipts
- [ ] Message delivery status
- [ ] File upload support
- [ ] Voice messages
- [ ] Group chat support
- [ ] Message search
- [ ] Message reactions
- [ ] Offline message queue
- [ ] Message encryption

## Support

For issues or questions, refer to:
- Socket.IO documentation: https://socket.io/docs/
- Project architecture: `API_INTEGRATION_STRUCTURE.md`
- Chat system specification: `chat_system.md`

