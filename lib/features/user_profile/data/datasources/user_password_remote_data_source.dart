/// Remote data source for user password operations
abstract class UserPasswordRemoteDataSource {
  /// Change user password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
