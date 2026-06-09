/// Remote data source for user block/unblock operations
abstract class UserBlockRemoteDataSource {
  /// Block a user by userId
  Future<void> blockUser(String userId);

  /// Unblock a user by userId
  Future<void> unblockUser(String userId);

  /// Get list of blocked user IDs
  Future<List<String>> getBlockedUsers();
}
