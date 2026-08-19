import '../models/user_profile_model.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/update_user_profile.dart';

/// Remote data source interface for user profile
abstract class UserProfileRemoteDataSource {
  Future<UserProfileResponse> getUserProfileByAuth();
  Future<UserProfileResponse> getUserProfileById(String userId);
  Future<UserProfileResponse> updateUserProfile(UpdateUserProfileParams params);

  /// Get QR code image (Base64-encoded PNG) for the given authenticated user
  Future<dynamic> getUserQrCodeImage(int userId);
  Future<Map<String, dynamic>> scanUserQrCode(String code);

  /// Get all users other than friends (for suggestions)
  Future<UsersResponseModel> getAllUsersOtherThanFriends({
    int page = 1,
    int limit = 10,
  });

  /// Get people you may know (friends of a specific user)
  Future<UsersResponseModel> getPeopleYouMayKnow(String userId);

  /// Deactivate user (set status to false)
  Future<void> deactivateUser(int userId);

  /// Delete user permanently
  Future<void> deleteUser(String userId);
}
