import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/profile_setting.dart';
import '../repositories/profile_setting_repository.dart';

/// Use case for updating profile settings
class UpdateProfileSetting {
  const UpdateProfileSetting(this.repository);

  final ProfileSettingRepository repository;

  Future<Either<Failure, ProfileSetting>> call(
    int userId,
    ProfileSetting profileSetting,
  ) async {
    return await repository.updateProfileSetting(userId, profileSetting);
  }
}

