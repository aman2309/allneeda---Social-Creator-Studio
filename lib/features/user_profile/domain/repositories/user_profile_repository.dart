// import 'dart:nativewrappers/_internal/vm/lib/typed_data_patch.dart';

import 'dart:typed_data';
import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_profile.dart';
import '../usecases/update_user_profile.dart';

/// User profile repository interface
abstract class UserProfileRepository {
  Future<Either<Failure, UserProfileResponse>> getUserProfileByAuth();
  Future<Either<Failure, UserProfileResponse>> getUserProfileById(
    String userId,
  );
  Future<Either<Failure, UserProfileResponse>> updateUserProfile(
    UpdateUserProfileParams params,
  );

  /// Get QR code image (Base64-encoded PNG) for the given authenticated user
  // Future<Either<Failure, String>> getUserQrCodeImage(int userId);
  Future<Either<Failure, Uint8List>> getUserQrCodeImage(int userId);

  /// Get all users other than friends (for suggestions)
  Future<Either<Failure, UsersResponse>> getAllUsersOtherThanFriends({
    int page = 1,
    int limit = 10,
  });
}
