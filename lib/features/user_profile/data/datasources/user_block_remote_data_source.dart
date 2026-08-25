/// Remote data source for user block/unblock operations
abstract class UserBlockRemoteDataSource {
  Future<void> blockUser(String userId);
  Future<void> unblockUser(String userId);
  Future<void> hideUser(String userId);
  Future<void> unhideUser(String userId);
  Future<List<String>> getBlockedUsers();
}
