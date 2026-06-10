import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/profile_setting.dart';
import '../repositories/profile_setting_repository.dart';

/// Use case for creating profile settings
class CreateProfileSetting {
  const CreateProfileSetting(this.repository);

  final ProfileSettingRepository repository;

  Future<Either<Failure, ProfileSetting>> call(
    ProfileSetting profileSetting,
  ) async {
    return await repository.createProfileSetting(profileSetting);
  }
}

