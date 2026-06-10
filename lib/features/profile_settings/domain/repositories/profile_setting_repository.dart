import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/profile_setting.dart';

/// Repository interface for profile settings
abstract class ProfileSettingRepository {
  Future<Either<Failure, ProfileSetting>> getProfileSettingByAuth();
  Future<Either<Failure, ProfileSetting>> createProfileSetting(
    ProfileSetting profileSetting,
  );
  Future<Either<Failure, ProfileSetting>> updateProfileSetting(
    int userId,
    ProfileSetting profileSetting,
  );
}

